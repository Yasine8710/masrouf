import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Types [amount] on the transaction form's keypad, after clearing it.
Future<void> typeAmount(WidgetTester tester, String amount) async {
  for (var i = 0; i < 12; i++) {
    await tester.tap(find.byKey(const Key('key-<')));
  }
  for (final k in amount.replaceAll('.', ',').split('')) {
    await tester.tap(find.byKey(Key('key-$k')));
  }
  await tester.pump();
}

/// Taps a category in the form's grid.
Future<void> pickCategory(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}
