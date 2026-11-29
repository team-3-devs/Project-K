import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kora_app/main.dart';

void main() {
  testWidgets('KoraApp fits mobile viewports cleanly across all screens',
      (WidgetTester tester) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    for (final size in const [Size(360, 640), Size(412, 915)]) {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(KeyedSubtree(
        key: ValueKey(size),
        child: const KoraApp(),
      ));
      await tester.pump();

      expect(find.text('Just say it'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Assistant'), findsOneWidget);
      expect(find.text('Type instead...'), findsOneWidget);

      await tester.tap(find.text('History'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Add milk to my to-do list'), findsOneWidget);

      await tester.tap(find.text('Empty state'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Nothing here yet'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Pause assistant'), findsOneWidget);

      await tester.ensureVisible(find.text('Connectors'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Connectors'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Google Calendar'), findsOneWidget);
    }
  });
}
