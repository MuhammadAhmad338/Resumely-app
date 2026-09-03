import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/cv_data.dart';

class ChatService {
  ChatService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );

  Future<String> ask(String prompt, CvData cv) async {
    final response = await _client
        .post(
          Uri.parse('${baseUrl.replaceAll(RegExp(r'/$'), '')}/api/chat'),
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
}
