import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:cv_builder_mobile/services/resume_import_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Uint8List _docx(String bodyXml) {
  final xml = utf8.encode(
    '<?xml version="1.0" encoding="UTF-8"?>'
    '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
    '<w:body>$bodyXml</w:body></w:document>',
  );
  final archive = Archive()
    ..addFile(ArchiveFile('word/document.xml', xml.length, xml));
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

http.Response _gemini(Map<String, dynamic> extracted) => http.Response.bytes(
  utf8.encode(
    jsonEncode({
      'candidates': [
        {
          'content': {
            'parts': [
              {'text': jsonEncode(extracted)},
            ],
          },
        },
      ],
    }),
  ),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  test('docxToText keeps paragraphs, tabs and entities', () {
    final text = ResumeImportService.docxToText(
      _docx(
        '<w:p><w:r><w:t>Jane Doe</w:t></w:r></w:p>'
        '<w:p><w:r><w:t>Engineer</w:t><w:tab/><w:t>R&amp;D</w:t></w:r></w:p>'
        '<w:p><w:r><w:t>Line one</w:t><w:br/><w:t>Line two</w:t></w:r></w:p>',
      ),
    );
    expect(text, 'Jane Doe\nEngineer\tR&D\nLine one\nLine two');
  });

  test('docxToText rejects files that are not Word documents', () {
    expect(
      () => ResumeImportService.docxToText(Uint8List.fromList([1, 2, 3])),
      throwsA(isA<ResumeImportException>()),
    );
  });

  test('cvDataFromExtraction trims values and drops empty entries', () {
    final data = ResumeImportService.cvDataFromExtraction({
      'fullName': '  Jane Doe ',
      'skills': ['Dart', '', '  Flutter '],
      'experience': [
        {'role': 'Engineer', 'company': 'Acme', 'start': '2020', 'end': ''},
        {'role': '', 'company': '', 'start': '', 'end': ''},
      ],
      'languages': null,
    });
    expect(data.fullName, 'Jane Doe');
    expect(data.skills, ['Dart', 'Flutter']);
    expect(data.experience, hasLength(1));
    expect(data.experience.single.company, 'Acme');
    expect(data.languages, isEmpty);
  });

  test('parse sends a PDF to Gemini and maps the result', () async {
    late Map<String, dynamic> sent;
    final service = ResumeImportService(
      apiKey: 'test-key',
      model: 'test-model',
      client: MockClient((request) async {
        expect(request.url.path, contains('test-model:generateContent'));
        expect(request.headers['x-goog-api-key'], 'test-key');
        sent = jsonDecode(request.body) as Map<String, dynamic>;
        return _gemini({
          'fullName': 'Jane Doe',
          'headline': 'Mobile Engineer',
          'email': 'jane@example.com',
          'experience': [
            {
              'role': 'Engineer',
              'company': 'Acme',
              'start': 'Jan 2021',
              'end': 'Present',
              'description': '• Built apps',
            },
          ],
          'skills': ['Flutter'],
        });
      }),
    );

    final data = await service.parse(
      Uint8List.fromList(utf8.encode('%PDF-1.4 fake')),
      'Jane CV.PDF',
    );

    final parts = (sent['contents'] as List).first['parts'] as List;
    expect(parts.first['inline_data']['mime_type'], 'application/pdf');
    expect(sent['generationConfig']['responseMimeType'], 'application/json');
    expect(data.fullName, 'Jane Doe');
    expect(data.headline, 'Mobile Engineer');
    expect(data.experience.single.end, 'Present');
    expect(data.skills, ['Flutter']);
  });

  test('parse sends Word documents as extracted text', () async {
    late Map<String, dynamic> sent;
    final service = ResumeImportService(
      apiKey: 'k',
      client: MockClient((request) async {
        sent = jsonDecode(request.body) as Map<String, dynamic>;
        return _gemini({'fullName': 'Jane Doe'});
      }),
    );
    await service.parse(
      _docx('<w:p><w:r><w:t>Jane Doe</w:t></w:r></w:p>'),
      'cv.docx',
    );
    final parts = (sent['contents'] as List).first['parts'] as List;
    expect(parts.first['text'], 'Jane Doe');
  });

  test('parse explains when nothing could be extracted', () async {
    final service = ResumeImportService(
      apiKey: 'k',
      client: MockClient((_) async => _gemini({'fullName': ''})),
    );
    expect(
      () => service.parse(Uint8List.fromList([1]), 'photo.png'),
      throwsA(
        isA<ResumeImportException>().having(
          (e) => e.message,
          'message',
          contains("couldn't find any CV details"),
        ),
      ),
    );
  });

  test('parse rejects unsupported and oversized files', () async {
    final service = ResumeImportService(
      apiKey: 'k',
      client: MockClient((_) async => fail('should not call Gemini')),
    );
    expect(
      () => service.parse(Uint8List.fromList([1]), 'cv.pages'),
      throwsA(isA<ResumeImportException>()),
    );
    expect(
      () => service.parse(
        Uint8List(ResumeImportService.maxFileBytes + 1),
        'cv.pdf',
      ),
      throwsA(isA<ResumeImportException>()),
    );
  });

  test('parse falls back to the next model when Gemini is busy', () async {
    final models = <String>[];
    final service = ResumeImportService(
      apiKey: 'k',
      model: 'busy-model',
      client: MockClient((request) async {
        models.add(request.url.pathSegments.last);
        if (request.url.path.contains('busy-model')) {
          return http.Response('{"error":{"message":"overloaded"}}', 503);
        }
        return _gemini({'fullName': 'Jane Doe'});
      }),
    );
    final data = await service.parse(
      Uint8List.fromList(utf8.encode('Jane Doe')),
      'cv.txt',
    );
    expect(data.fullName, 'Jane Doe');
    expect(models.first, 'busy-model:generateContent');
    expect(models, hasLength(2));
  });
}
