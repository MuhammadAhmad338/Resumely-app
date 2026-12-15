import 'dart:convert';
import '../models/cv_data.dart';
import 'package:http/http.dart' as http;

class ChatService {
  ChatService({
    http.Client? client,
    String? apiKey,
    String? proxyBaseUrl,
    String? model,
  }) : _client = client ?? http.Client(),
       _apiKey = apiKey ?? defaultApiKey,
       _proxyBaseUrl = proxyBaseUrl ?? defaultProxyBaseUrl,
       _model = model ?? defaultModel;

  /// Shared Gemini settings (also used by ResumeImportService).
  static const defaultApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: 'AQ.Ab8RN6K2Wq5CivwfvEQZv5E71Y0qs6UIlw_WU2T02Go5k0pklw',
  );
  static const defaultProxyBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );
  static const defaultModel = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-3.7-flash',
  );
  static const fallbackModels = ['gemini-3.7-flash', 'gemini-3.5-flash-lite'];

  final http.Client _client;
  final String _apiKey;
  final String _proxyBaseUrl;
  final String _model;

  bool get isConfigured =>
      _apiKey.trim().isNotEmpty || _proxyBaseUrl.trim().isNotEmpty;

  Future<String> ask(String prompt, CvData cv) async {
    final buffer = StringBuffer();
    await for (final chunk in askStream(prompt, cv)) {
      buffer.write(chunk);
    }
    return buffer.toString();
  }

  Stream<String> askStream(String prompt, CvData cv) async* {
    if (_apiKey.trim().isNotEmpty) {
      yield* _askGeminiStream(prompt, cv);
      return;
    }
    if (_proxyBaseUrl.trim().isNotEmpty) {
      yield await _askProxy(prompt, cv);
      return;
    }
    throw const CoachConfigurationException(
      'The Coach is not configured in this build. Fully stop the app and '
      'run it again with GEMINI_API_KEY or API_BASE_URL.',
    );
  }

  Stream<String> _askGeminiStream(String prompt, CvData cv) async* {
    final models = <String>{_model, ...fallbackModels};
    GeminiApiException? lastBusyError;

    for (final model in models) {
      var emitted = false;
      try {
        await for (final chunk in _requestGeminiStream(prompt, cv, model)) {
          emitted = true;
          yield chunk;
        }
        return;
      } on GeminiApiException catch (error) {
        if (!error.isTemporary || emitted) rethrow;
        lastBusyError = error;
      }
    }

    await Future<void>.delayed(const Duration(milliseconds: 700));
    try {
      yield* _requestGeminiStream(prompt, cv, _model);
    } on GeminiApiException catch (error) {
      if (!error.isTemporary) rethrow;
      throw GeminiBusyException(lastBusyError?.message ?? error.message);
    }
  }

  Stream<String> _requestGeminiStream(
    String prompt,
    CvData cv,
    String model,
  ) async* {
    final request =
        http.Request(
            'POST',
            Uri.https(
              'generativelanguage.googleapis.com',
              '/v1beta/models/$model:streamGenerateContent',
              {'alt': 'sse'},
            ),
          )
          ..headers.addAll({
            'Content-Type': 'application/json',
            'x-goog-api-key': _apiKey,
          })
          ..body = jsonEncode({
            'system_instruction': {
              'parts': [
                {
                  'text':
                      'You are the CV coach in the CV Builder Tool app: concise and practical. '
                      'Review every section of the supplied CV context, including '
                      'personal/contact details such as phone, email, location, and website. '
                      'Use only the supplied CV details, never invent experience, '
                      'and explicitly mention missing or weak fields when relevant. '
                      'Respond in clean Markdown with short sections, lists, and '
                      'bold emphasis where useful. Never escape Markdown asterisks.',
                },
              ],
            },
            'contents': [
              {
                'role': 'user',
                'parts': [
                  {
                    'text':
                        'CV CONTEXT:\n${cv.toCoachContext()}\n\nQUESTION:\n$prompt',
                  },
                ],
              },
            ],
            'generationConfig': {'maxOutputTokens': 1200},
          });
    final response = await _client
        .send(request)
        .timeout(const Duration(seconds: 45));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = await response.stream.toBytes();
      final decoded = _jsonObject(body);
      final message = (decoded['error'] as Map?)?['message']?.toString();
      throw GeminiApiException(
        response.statusCode,
        message ?? 'Gemini request failed (${response.statusCode}).',
      );
    }

    var emitted = false;
    await for (final rawLine
        in response.stream
            .transform(utf8.decoder)
            .transform(const LineSplitter())) {
      final line = rawLine.trim();
      if (!line.startsWith('data:')) continue;
      final data = line.substring(5).trim();
      if (data.isEmpty || data == '[DONE]') continue;
      final decoded = _jsonText(data);
      final candidates = decoded?['candidates'];
      if (candidates is! List || candidates.isEmpty) continue;
      final content = (candidates.first as Map?)?['content'];
      final parts = (content as Map?)?['parts'];
      if (parts is! List) continue;
      final text = parts
          .whereType<Map>()
          .map((part) => part['text']?.toString() ?? '')
          .where((value) => value.isNotEmpty)
          .join();
      if (text.isNotEmpty) {
        emitted = true;
        yield text;
      }
    }
    if (!emitted) throw Exception('Gemini returned an empty response.');
  }

  Future<String> _askProxy(String prompt, CvData cv) async {
    final response = await _client
        .post(
          Uri.parse('${_proxyBaseUrl.replaceAll(RegExp(r'/$'), '')}/api/chat'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'messages': [
              {
                'role': 'system',
                'content':
                    'You are a concise, practical CV coach. Use the supplied CV context and never invent experience.',
              },
              {
                'role': 'user',
                'content':
                    'CV CONTEXT:\n${cv.toCoachContext()}\n\nQUESTION:\n$prompt',
              },
            ],
            'cv': cv.toJson(),
          }),
        )
        .timeout(const Duration(seconds: 45));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Coach request failed (${response.statusCode}).');
    }
    final body = utf8.decode(response.bodyBytes).trim();
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return (decoded['text'] ??
                decoded['response'] ??
                decoded['message']?['content'] ??
                body)
            .toString();
      }
    } on FormatException {
      // AI SDK routes may return a plain text stream.
    }
    final streamed = <String>[];
    for (final rawLine in const LineSplitter().convert(body)) {
      var line = rawLine.trim();
      if (line.startsWith('data:')) line = line.substring(5).trim();
      if (line == '[DONE]' || line.isEmpty) continue;
      if (RegExp(r'^\d+:').hasMatch(line)) {
        line = line.substring(line.indexOf(':') + 1);
      }
      try {
        final part = jsonDecode(line);
        if (part is String) streamed.add(part);
      } on FormatException {
        streamed.add(line);
      }
    }
    return streamed.isEmpty ? body : streamed.join();
  }

  static Map<String, dynamic> _jsonObject(List<int> bodyBytes) {
    try {
      final decoded = jsonDecode(utf8.decode(bodyBytes));
      return decoded is Map
          ? Map<String, dynamic>.from(decoded)
          : <String, dynamic>{};
    } on FormatException {
      return <String, dynamic>{};
    }
  }

  static Map<String, dynamic>? _jsonText(String value) {
    try {
      final decoded = jsonDecode(value);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
    } on FormatException {
      return null;
    }
  }
}

class CoachConfigurationException implements Exception {
  const CoachConfigurationException(this.message);
  final String message;

  @override
  String toString() => message;
}

class GeminiApiException implements Exception {
  const GeminiApiException(this.statusCode, this.message);
  final int statusCode;
  final String message;

  bool get isTemporary =>
      statusCode == 500 || statusCode == 503 || statusCode == 504;

  @override
  String toString() => message;
}

class GeminiBusyException implements Exception {
  const GeminiBusyException(this.details);
  final String details;

  @override
  String toString() =>
      'Gemini is temporarily busy. The Coach tried backup models, but they '
      'are also at capacity. Please try again in a moment.';
}
