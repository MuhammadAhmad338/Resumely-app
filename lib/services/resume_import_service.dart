import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:http/http.dart' as http;

import '../models/cv_data.dart';
import 'chat_service.dart';

/// Turns an existing resume file (PDF, Word, image or text) into [CvData]
/// by asking Gemini to extract its contents into the app's CV structure.
class ResumeImportService {
  ResumeImportService({http.Client? client, String? apiKey, String? model})
    : _client = client ?? http.Client(),
      _apiKey = apiKey ?? ChatService.defaultApiKey,
      _model = model ?? ChatService.defaultModel;

  final http.Client _client;
  final String _apiKey;
  final String _model;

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

  bool get isConfigured => _apiKey.trim().isNotEmpty;

  Future<CvData> parse(Uint8List bytes, String fileName) async {
    if (!isConfigured) {
      throw const ResumeImportException(
        'CV import is not available in this build.',
      );
    }
    if (bytes.isEmpty) {
      throw const ResumeImportException('That file is empty.');
    }
    if (bytes.length > maxFileBytes) {
      throw const ResumeImportException(
        'That file is too large. Please choose a file under 10 MB.',
      );
    }

    final ext = _extension(fileName);
    final Map<String, dynamic> filePart;
    if (ext == 'pdf') {
      filePart = _inline('application/pdf', bytes);
    } else if (_imageMimeTypes.containsKey(ext)) {
      filePart = _inline(_imageMimeTypes[ext]!, bytes);
    } else if (ext == 'docx') {
      filePart = {'text': _limit(docxToText(bytes))};
    } else if (ext == 'txt') {
      filePart = {'text': _limit(utf8.decode(bytes, allowMalformed: true))};
    } else {
      throw const ResumeImportException(
        'Unsupported file. Please choose a PDF, Word (.docx), image or text file.',
      );
    }

    final json = await _extract(filePart);
    final data = cvDataFromExtraction(json);
    if (_isEmpty(data)) {
      throw const ResumeImportException(
        "We couldn't find any CV details in that file. "
        'Please check it is your resume and try again.',
      );
    }
    return data;
  }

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
    final models = <String>{
      _model,
      ...ChatService.fallbackModels,
      'gemini-2.5-flash',
    };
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
        // Temporary (busy) error: try the next model.
      }
    }
    throw const ResumeImportException(
      'The CV reader is busy right now. Please try again in a moment.',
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
        .timeout(const Duration(seconds: 60));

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
  const ResumeImportException(this.message);
  final String message;

  @override
  String toString() => message;
}
