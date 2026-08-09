// Widget test for the Lossara app shell.
//
// Verifies that the root app renders the placeholder home screen with the
// Lossara wordmark and its subtitle, and that it loads with the dark theme
// and the configured Elms Sans font family.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/app.dart';

void main() {
  testWidgets('LossaraApp renders the placeholder home screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LossaraApp());

    expect(find.byType(LossaraApp), findsOneWidget);
    expect(find.text('Lossara'), findsOneWidget);
    expect(find.text('Your music, without compromise.'), findsOneWidget);
  });

  testWidgets('LossaraApp loads with dark mode and the Elms Sans font', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LossaraApp());

    final MaterialApp app = tester.widget(find.byType(MaterialApp));
    final ThemeData theme = app.theme!;

    expect(theme.brightness, Brightness.dark);
    expect(theme.textTheme.bodyLarge?.fontFamily, 'ElmsSans');
  });
}
