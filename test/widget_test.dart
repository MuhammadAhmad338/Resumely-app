import 'package:cv_builder_mobile/models/cv_data.dart';
import 'package:cv_builder_mobile/models/cv_template.dart';
import 'package:cv_builder_mobile/services/pdf_service.dart';
import 'package:cv_builder_mobile/screens/splash_screen.dart';
import 'package:cv_builder_mobile/widgets/cv_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('all 21 CV templates have unique ids', () {
    expect(cvTemplates, hasLength(21));
    expect(cvTemplates.map((e) => e.id).toSet(), hasLength(21));
  });

  test('PDF generation produces a document', () async {
    final bytes = await PdfService.build(CvData.sample(), cvTemplates.first);
    expect(bytes.length, greaterThan(1000));
  });

  testWidgets('splash screen transitions into the app', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SplashScreen(destination: Text('Builder ready'))),
    );
    expect(find.text('CV Builder'), findsOneWidget);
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
}
