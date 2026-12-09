import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:masrouf/app.dart';

import 'form_helpers.dart';

/// Opens the new transaction form on a [width] x [height] (logical pixels)
/// phone.
Future<void> openForm(WidgetTester tester, double width, double height) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = Size(width * 3, height * 3);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    const ProviderScope(child: MasroufApp(locale: Locale('en'))),
  );
  await tester.pumpAndSettle();
  GoRouter.of(tester.element(find.byType(Scaffold).first))
      .push('/transactions/new');
  await tester.pumpAndSettle();
}

/// Pretends the phone keyboard is up, [height] logical pixels tall.
Future<void> showKeyboard(WidgetTester tester, double height) async {
  tester.view.viewInsets = FakeViewPadding(bottom: height * 3);
  await tester.pumpAndSettle();
}

bool noteFocused() =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<EditableText>() !=
    null;

void main() {
  for (final (w, h, kb) in [
    (360.0, 640.0, 300.0), // small phone, like the bug report
    (393.0, 851.0, 330.0), // common phone
    (640.0, 360.0, 200.0), // small phone on its side
  ]) {
    testWidgets('typing the note on a ${w.toInt()}x${h.toInt()} screen does '
        'not overflow', (tester) async {
      await openForm(tester, w, h);
      expect(tester.takeException(), isNull); // fits before the keyboard too
      // On a short screen the keypad scrolls with the form.
      await tester.ensureVisible(find.byKey(const Key('key-1')));
      await tester.pumpAndSettle();
      await typeAmount(tester, '18');
      await tester.ensureVisible(find.byType(TextField));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField));
      await showKeyboard(tester, kb);

      // No "BOTTOM OVERFLOWED" (a layout overflow fails the test), the keypad
      // steps aside and the note and Save are still reachable.
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('key-7')), findsNothing);
      await tester.enterText(find.byType(TextField), 'lablabi');
      await tester.pumpAndSettle(); // the field scrolls to its caret first
      await tester.ensureVisible(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Save').hitTestable(), findsOneWidget);
      expect(find.text('18'), findsOneWidget); // the amount is kept

      // Keyboard down: the keypad is back.
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('key-7')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tapping the amount closes the keyboard', (tester) async {
    await openForm(tester, 360, 640);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(noteFocused(), isTrue);
    await tester.tap(find.text(' TND'));
    await tester.pump();
    expect(noteFocused(), isFalse);
  });

  for (final (w, h, kb) in [(430.0, 1400.0, 100.0), (360.0, 640.0, 300.0)]) {
    testWidgets('the note keeps focus when the keyboard comes up on a '
        '${w.toInt()}x${h.toInt()} screen', (tester) async {
      await openForm(tester, w, h);
      await tester.ensureVisible(find.byType(TextField));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(noteFocused(), isTrue);
      await showKeyboard(tester, kb);
      expect(noteFocused(), isTrue); // the layout swap must not drop focus
    });
  }
}
