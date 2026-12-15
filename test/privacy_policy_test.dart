import 'package:cv_builder_mobile/screens/builder_screen.dart';
import 'package:cv_builder_mobile/state/cv_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('About sheet opens the bundled privacy policy', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: BuilderScreen(controller: CvController())),
    );
    await tester.pump();

    await tester.tap(find.byTooltip('About'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privacy policy'));
    await tester.pumpAndSettle();

    expect(find.text('Privacy policy'), findsOneWidget); // app bar title
    expect(
      find.textContaining('Google Gemini', findRichText: true),
      findsWidgets,
    );
    expect(
      find.textContaining('Effective date', findRichText: true),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
