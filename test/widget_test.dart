import 'dart:convert';

import 'package:cv_builder_mobile/models/cv_data.dart';
import 'package:cv_builder_mobile/models/cv_template.dart';
import 'package:cv_builder_mobile/services/chat_service.dart';
import 'package:cv_builder_mobile/services/pdf_service.dart';
import 'package:cv_builder_mobile/screens/builder_screen.dart';
import 'package:cv_builder_mobile/screens/splash_screen.dart';
import 'package:cv_builder_mobile/state/cv_controller.dart';
import 'package:cv_builder_mobile/widgets/cv_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('all 21 CV templates have unique ids', () {
    expect(cvTemplates, hasLength(21));
    expect(cvTemplates.map((e) => e.id).toSet(), hasLength(21));
  });

  test('PDF generation produces a document', () async {
    final bytes = await PdfService.build(CvData.sample(), cvTemplates.first);
    expect(bytes.length, greaterThan(1000));
  });

  test('coach context includes all CV fields needed for review', () {
    final cv = CvData.sample();
    final context = cv.toCoachContext();

    expect(context, contains('Phone: +1 555 0142'));
    expect(context, contains('Email: alex@example.com'));
    expect(context, contains('Location: San Francisco, CA'));
    expect(context, contains('Website: alexmorgan.design'));
    expect(context, contains('(2022 - Present)'));
    expect(context, contains('BFA, Interaction Design at California College of the Arts'));
  });

  test('coach sends CV context to Gemini and parses its response', () async {
    const testKey = 'test-api-key';
    final client = MockClient((request) async {
      expect(request.url.host, 'generativelanguage.googleapis.com');
      expect(request.url.path, contains('test-model:streamGenerateContent'));
      expect(request.url.queryParameters['alt'], 'sse');
      expect(request.headers['x-goog-api-key'], testKey);
      expect(request.url.toString(), isNot(contains(testKey)));
      expect(request.body, isNot(contains(testKey)));

      final payload = jsonDecode(request.body) as Map<String, dynamic>;
      expect(payload['system_instruction'], isA<Map>());
      expect(request.body, contains('Alex Morgan'));
      expect(request.body, contains('+1 555 0142'));
      return http.Response(
        'data: ${jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': 'Lead with '},
                ],
              },
            },
          ],
        })}\n\n'
        'data: ${jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': '**measurable outcomes**.'},
                ],
              },
            },
          ],
        })}\n\n',
        200,
        headers: {'content-type': 'text/event-stream'},
      );
    });

    final chunks = await ChatService(
      client: client,
      apiKey: testKey,
      model: 'test-model',
    ).askStream('How can I improve it?', CvData.sample()).toList();

    expect(chunks, ['Lead with ', '**measurable outcomes**.']);
  });

  test('coach falls back when the selected Gemini model is busy', () async {
    final requestedModels = <String>[];
    final client = MockClient((request) async {
      final model = request.url.pathSegments
          .firstWhere((segment) => segment.endsWith(':streamGenerateContent'))
          .replaceAll(':streamGenerateContent', '');
      requestedModels.add(model);
      if (model == 'busy-model') {
        return http.Response(
          jsonEncode({
            'error': {'message': 'The model is experiencing high demand.'},
          }),
          503,
        );
      }
      return http.Response(
        'data: ${jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': 'Response from the backup model.'},
                ],
              },
            },
          ],
        })}\n\n',
        200,
        headers: {'content-type': 'text/event-stream'},
      );
    });

    final result = await ChatService(
      client: client,
      apiKey: 'test-api-key',
      model: 'busy-model',
    ).ask('Review this CV.', CvData.sample());

    expect(requestedModels, ['busy-model', 'gemini-3.7-flash']);
    expect(result, 'Response from the backup model.');
  });

  testWidgets('splash screen transitions into the app', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SplashScreen(destination: Text('Builder ready'))),
    );
    expect(find.text('Resumely'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();
    expect(find.text('Builder ready'), findsOneWidget);
  });

  testWidgets('preview renders CV identity', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CvPreview(data: CvData.sample(), template: cvTemplates.first),
        ),
      ),
    );
    expect(find.text('Alex Morgan'), findsOneWidget);
    expect(find.text('Product Designer'), findsOneWidget);
  });

  testWidgets('all preview layouts fit a phone without render errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final template in [cvTemplates[0], cvTemplates[7], cvTemplates[14]]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CvPreview(data: CvData.sample(), template: template),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: template.name);
    }
  });

  testWidgets('redesigned builder fits a compact phone', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = CvController()
      ..coachMessages.add((user: false, text: '**Saved coach reply**'));
    await tester.pumpWidget(
      MaterialApp(home: BuilderScreen(controller: controller)),
    );
    await tester.pump();

    expect(find.text('Personal'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Coach'));
    await tester.pump();
    expect(find.text('Saved coach reply'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byType(TextField), 'My draft question');
    await tester.tap(find.text('Edit'));
    await tester.pump();
    await tester.tap(find.text('Coach'));
    await tester.pump();
    expect(find.text('My draft question'), findsOneWidget);
    expect(find.text('Saved coach reply'), findsOneWidget);

    tester.view.physicalSize = const Size(1200, 900);
    await tester.pump();
    tester.view.physicalSize = const Size(320, 568);
    await tester.pump();
    await tester.tap(find.text('Coach'));
    await tester.pump();
    expect(find.text('My draft question'), findsOneWidget);
    expect(find.text('Saved coach reply'), findsOneWidget);
  });
}
