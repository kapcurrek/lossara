// Widget test for the Lossara app shell.
//
// Verifies that the root app renders the placeholder home screen with the
// Lossara wordmark and its subtitle.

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
}
