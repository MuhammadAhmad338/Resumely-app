import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:http/http.dart' as http;

import '../models/cv_data.dart';
import 'chat_service.dart';
import 'resume_text_parser.dart';

/// Reads text from a PDF on the device (see pdf_text_extractor.dart).
typedef PdfTextReader = Future<String> Function(Uint8List bytes);

/// How an import was read.
enum ImportMethod {
  /// Gemini sorted the resume into fields.
  ai,

  /// AI was unavailable; the on-device rule-based reader was used.
  basic,
}

class ImportResult {
  const ImportResult(this.data, this.method);
  final CvData data;
  final ImportMethod method;
}

/// Turns an existing resume file (PDF, Word, image or text) into [CvData].
///
/// Hybrid: the text is read on the device first. Gemini then sorts it into
/// fields; if Gemini is busy, offline or failing, [ResumeTextParser] fills
/// the fields instead so the import still works.
class ResumeImportService {
  ResumeImportService({
    http.Client? client,
    String? apiKey,
    String? model,
    this.pdfText,
    this.aiTimeLimit = const Duration(seconds: 40),
  }) : _client = client ?? http.Client(),
       _apiKey = apiKey ?? ChatService.defaultApiKey,
       _model = model ?? importModels.first;

  final http.Client _client;
  final String _apiKey;
  final String _model;

  /// Reads PDF text on the device; without it PDFs rely on the AI only.
  final PdfTextReader? pdfText;

  /// Longest wait for the AI when an on-device fallback is available.
  final Duration aiTimeLimit;

  /// Pause before the second round of attempts (shortened in tests).
  static Duration retryDelay = const Duration(seconds: 3);

  /// File types the picker offers.
  static const supportedExtensions = [
    'pdf',
    'docx',
    'txt',
    'jpg',
    'jpeg',
    'png',
    'webp',
  ];

  static const maxFileBytes = 10 * 1024 * 1024;
  static const _maxTextChars = 60000;

  static const _imageMimeTypes = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
  };

  /// Models tried in order. Extraction is a simple task, so the fast
  /// "lite" models go first: in practice they stay available when the
  /// full flash models are overloaded.
  static const importModels = [
    'gemini-3.5-flash-lite',
    'gemini-flash-lite-latest',
    'gemini-3.1-flash-lite',
    'gemini-3.7-flash',
  ];

  bool get isConfigured => _apiKey.trim().isNotEmpty;

  Future<ImportResult> parse(Uint8List bytes, String fileName) async {
    if (bytes.isEmpty) {
      throw const ResumeImportException('That file is empty.');
    }
    if (bytes.length > maxFileBytes) {
      throw const ResumeImportException(
        'That file is too large. Please choose a file under 10 MB.',
      );
    }

    final ext = _extension(fileName);
    final isImage = _imageMimeTypes.containsKey(ext);
    if (!isImage && !const ['pdf', 'docx', 'txt'].contains(ext)) {
      throw const ResumeImportException(
        'Unsupported file. Please choose a PDF, Word (.docx), image or text file.',
      );
    }

    // 1. Read the text on the device.
    var localText = '';
    if (ext == 'docx') {
      localText = _limit(docxToText(bytes));
    } else if (ext == 'txt') {
      localText = _limit(utf8.decode(bytes, allowMalformed: true));
    } else if (ext == 'pdf' && pdfText != null) {
      try {
        localText = (await pdfText!(bytes)).trim();
        if (localText.length > _maxTextChars) {
          localText = localText.substring(0, _maxTextChars);
        }
      } catch (_) {
        localText = ''; // Damaged or protected PDF: the AI may still read it.
      }
    }
    final hasFallback = localText.isNotEmpty;

    // 2. Ask the AI to sort it into fields.
    CvData? aiData;
    var aiBusy = false;
    if (isConfigured) {
      final filePart = ext == 'pdf'
          ? _inline('application/pdf', bytes)
          : isImage
          ? _inline(_imageMimeTypes[ext]!, bytes)
          : {'text': localText};
      try {
        var request = _extract(filePart);
        if (hasFallback) request = request.timeout(aiTimeLimit);
        aiData = cvDataFromExtraction(await request);
      } on ResumeImportException catch (e) {
        aiBusy = e.busy;
      } on TimeoutException {
        aiBusy = true;
      } catch (_) {
        // Offline or unexpected error: fall back below.
      }
    }

    if (aiData != null) {
      if (_isEmpty(aiData)) throw _notAResume;
      // Fill contact details the AI may have missed.
      if (hasFallback) {
        final contact = ResumeTextParser.contactOnly(localText);
        if (aiData.email.isEmpty) aiData.email = contact.email;
        if (aiData.phone.isEmpty) aiData.phone = contact.phone;
        if (aiData.website.isEmpty) aiData.website = contact.website;
      }
      return ImportResult(aiData, ImportMethod.ai);
    }

    // 3. Fallback: rule-based reading on the device.
    if (hasFallback) {
      final data = ResumeTextParser.parse(localText);
      if (_isEmpty(data)) throw _notAResume;
      return ImportResult(data, ImportMethod.basic);
    }

    // 4. Nothing could read it (photo or scanned PDF without the AI).
    if (aiBusy) {
      throw const ResumeImportException(
        'The CV reader is busy right now. Please try again in a moment.',
        busy: true,
      );
    }
    throw ResumeImportException(
      isImage
          ? 'Reading a photo of a CV needs an internet connection. '
                'Please try again when you are online, or import a PDF or Word file.'
          : 'This PDF looks like a scanned image, which needs an internet '
                'connection to read. Please try again when you are online, '
                'or import a Word file.',
    );
  }

  static const _notAResume = ResumeImportException(
    "We couldn't find any CV details in that file. "
    'Please check it is your resume and try again.',
  );

  /// Extracts plain text from a .docx (a zip containing word/document.xml).
  static String docxToText(Uint8List bytes) {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw const ResumeImportException(
        "That Word file couldn't be opened. Try saving it as PDF and importing that.",
      );
    }
    final document = archive.findFile('word/document.xml');
    if (document == null) {
      throw const ResumeImportException(
        "That Word file couldn't be read. Try saving it as PDF and importing that.",
      );
    }
    final xml = utf8.decode(document.content, allowMalformed: true);
    final text = xml
        .replaceAll(RegExp(r'<w:tab\s*/>'), '\t')
        .replaceAll(RegExp(r'<w:(br|cr)\s*/>'), '\n')
        .replaceAll(RegExp(r'</w:p>'), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), '');
    return _unescapeXml(text)
        .split('\n')
        .map((line) => line.trimRight())
        .join('\n')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  /// Converts Gemini's JSON into [CvData], trimming values and dropping
  /// empty entries.
  static CvData cvDataFromExtraction(Map<String, dynamic> json) {
    String str(dynamic v) => v is String ? v.trim() : (v?.toString() ?? '');
    List<String> strings(dynamic v) =>
        v is List ? v.map(str).where((e) => e.isNotEmpty).toList() : <String>[];
    List<Map<String, dynamic>> maps(dynamic v) => v is List
        ? v
              .whereType<Map>()
              .map((m) => m.map((k, val) => MapEntry(k.toString(), str(val))))
              .where((m) => m.values.any((val) => val.isNotEmpty))
              .toList()
        : <Map<String, dynamic>>[];

    return CvData.fromJson({
      'fullName': str(json['fullName']),
      'headline': str(json['headline']),
      'email': str(json['email']),
      'phone': str(json['phone']),
      'location': str(json['location']),
      'website': str(json['website']),
      'summary': str(json['summary']),
      'experience': maps(json['experience']),
      'education': maps(json['education']),
      'skills': strings(json['skills']),
      'projects': maps(json['projects']),
      'certifications': strings(json['certifications']),
      'languages': strings(json['languages']),
    });
  }

  Future<Map<String, dynamic>> _extract(Map<String, dynamic> filePart) async {
    final models = <String>{_model, ...importModels};
    // Two rounds: if every model is busy, wait briefly and try again.
    for (var round = 0; round < 2; round++) {
      if (round > 0) await Future<void>.delayed(retryDelay);
      for (final model in models) {
        try {
          return await _request(filePart, model);
        } on TimeoutException {
          // Model too slow (usually overloaded): try the next one.
        } on GeminiApiException catch (error) {
          final tryNext =
              error.isTemporary ||
              error.statusCode == 404 ||
              error.statusCode == 429;
          if (!tryNext) {
            throw ResumeImportException(
              "Couldn't read your CV right now (${error.message}).",
            );
          }
          // Busy, rate-limited or retired model: try the next one.
        }
      }
    }
    throw const ResumeImportException(
      'The CV reader is busy right now. Please try again in a moment.',
      busy: true,
    );
  }

  Future<Map<String, dynamic>> _request(
    Map<String, dynamic> filePart,
    String model,
  ) async {
    final response = await _client
        .post(
          Uri.https(
            'generativelanguage.googleapis.com',
            '/v1beta/models/$model:generateContent',
          ),
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': _apiKey,
          },
          body: jsonEncode({
            'system_instruction': {
              'parts': [
                {'text': _instructions},
              ],
            },
            'contents': [
              {
                'role': 'user',
                'parts': [
                  filePart,
                  {'text': 'Extract this resume into the JSON structure.'},
                ],
              },
            ],
            'generationConfig': {
              'temperature': 0,
              'responseMimeType': 'application/json',
              'responseSchema': _schema,
            },
          }),
        )
        .timeout(const Duration(seconds: 45));

    final decoded = _decodeMap(response.bodyBytes);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = (decoded['error'] as Map?)?['message']?.toString();
      throw GeminiApiException(
        response.statusCode,
        message ?? 'request failed (${response.statusCode})',
      );
    }

    var text = '';
    final candidates = decoded['candidates'];
    if (candidates is List && candidates.isNotEmpty) {
      final first = candidates.first;
      final content = first is Map ? first['content'] : null;
      final parts = content is Map ? content['parts'] : null;
      if (parts is List) {
        text = parts
            .whereType<Map>()
            .map((part) => part['text']?.toString() ?? '')
            .join();
      }
    }
    try {
      final result = jsonDecode(text);
      if (result is Map) return Map<String, dynamic>.from(result);
    } on FormatException {
      // handled below
    }
    throw const ResumeImportException(
      "We couldn't understand that file. Please try a PDF or Word version of your CV.",
    );
  }

  static const _instructions =
      'You extract resumes into structured data for a CV builder app. '
      'Copy the content faithfully from the document: do not invent, '
      'improve, summarise or translate anything, and leave a field as an '
      'empty string when the resume does not contain it. '
      'headline is the job title or professional title shown under the '
      'name (or the most recent role if none is shown). '
      'Keep dates exactly as written (for example "Jan 2021" or "2019"); '
      'use "Present" for a current role. '
      'For descriptions and details, keep each bullet point on its own line '
      'starting with "• ". '
      'skills, certifications and languages are lists of short items; for '
      'languages include the level if given, e.g. "Spanish — Fluent". '
      'Put awards, volunteering and other extra items into certifications '
      'when there is no better field. If the file is not a resume, return '
      'every field empty.';

  static const _schema = {
    'type': 'OBJECT',
    'properties': {
      'fullName': {'type': 'STRING'},
      'headline': {'type': 'STRING'},
      'email': {'type': 'STRING'},
      'phone': {'type': 'STRING'},
      'location': {'type': 'STRING'},
      'website': {'type': 'STRING'},
      'summary': {'type': 'STRING'},
      'experience': {
        'type': 'ARRAY',
        'items': {
          'type': 'OBJECT',
          'properties': {
            'role': {'type': 'STRING'},
            'company': {'type': 'STRING'},
            'start': {'type': 'STRING'},
            'end': {'type': 'STRING'},
            'description': {'type': 'STRING'},
          },
        },
      },
      'education': {
        'type': 'ARRAY',
        'items': {
          'type': 'OBJECT',
          'properties': {
            'degree': {'type': 'STRING'},
            'school': {'type': 'STRING'},
            'start': {'type': 'STRING'},
            'end': {'type': 'STRING'},
            'details': {'type': 'STRING'},
          },
        },
      },
      'skills': {
        'type': 'ARRAY',
        'items': {'type': 'STRING'},
      },
      'projects': {
        'type': 'ARRAY',
        'items': {
          'type': 'OBJECT',
          'properties': {
            'name': {'type': 'STRING'},
            'link': {'type': 'STRING'},
            'description': {'type': 'STRING'},
          },
        },
      },
      'certifications': {
        'type': 'ARRAY',
        'items': {'type': 'STRING'},
      },
      'languages': {
        'type': 'ARRAY',
        'items': {'type': 'STRING'},
      },
    },
  };

  static Map<String, dynamic> _inline(String mimeType, Uint8List bytes) => {
    'inline_data': {'mime_type': mimeType, 'data': base64Encode(bytes)},
  };

  static String _limit(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      throw const ResumeImportException('That file has no readable text.');
    }
    return trimmed.length > _maxTextChars
        ? trimmed.substring(0, _maxTextChars)
        : trimmed;
  }

  static String _extension(String fileName) {
    final dot = fileName.lastIndexOf('.');
    return dot == -1 ? '' : fileName.substring(dot + 1).toLowerCase();
  }

  static bool _isEmpty(CvData d) =>
      d.fullName.isEmpty &&
      d.headline.isEmpty &&
      d.email.isEmpty &&
      d.phone.isEmpty &&
      d.summary.isEmpty &&
      d.experience.isEmpty &&
      d.education.isEmpty &&
      d.skills.isEmpty &&
      d.projects.isEmpty;

  static String _unescapeXml(String s) => s
      .replaceAllMapped(
        RegExp(r'&#x([0-9a-fA-F]+);'),
        (m) => String.fromCharCode(int.parse(m[1]!, radix: 16)),
      )
      .replaceAllMapped(
        RegExp(r'&#(\d+);'),
        (m) => String.fromCharCode(int.parse(m[1]!)),
      )
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&apos;', "'")
      .replaceAll('&amp;', '&');

  static Map<String, dynamic> _decodeMap(List<int> bytes) {
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      return decoded is Map
          ? Map<String, dynamic>.from(decoded)
          : <String, dynamic>{};
    } on FormatException {
      return <String, dynamic>{};
    }
  }
}

class ResumeImportException implements Exception {
  const ResumeImportException(this.message, {this.busy = false});
  final String message;

  /// True when the AI was temporarily unavailable (worth retrying later).
  final bool busy;

  @override
  String toString() => message;
}
