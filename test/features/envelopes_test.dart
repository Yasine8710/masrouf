import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:masrouf/app.dart';
import 'package:masrouf/features/envelopes/envelopes_store.dart';
import 'package:masrouf/features/transactions/transaction.dart';
import 'package:masrouf/features/transactions/transactions_store.dart';

import 'form_helpers.dart';

Transaction spend(
  String id,
  int millimes, {
  String? envelope,
  bool income = false,
}) => Transaction(
  id: id,
  isIncome: income,
  millimes: millimes,
  category: income ? 'family_support' : 'food',
  date: DateTime(2026, 3, 1),
  envelope: envelope,
);

void main() {
  group('pure', () {
    const food = Envelope(id: 'f', name: 'Food', millimes: 100000);

    test('envelopeLeft subtracts only expenses paid from it', () {
      final all = [
        spend('a', 30000, envelope: 'f'),
        spend('b', 5500, envelope: 'f'),
        spend('c', 9000), // card
        spend('d', 7000, envelope: 'other'),
        spend('e', 50000, envelope: 'f', income: true), // income never counts
      ];
      expect(envelopeLeft(food, all), 64500);
    });

    test('envelopeLeft goes negative when overspent', () {
      expect(envelopeLeft(food, [spend('a', 120000, envelope: 'f')]), -20000);
    });
  });

  group('store', () {
    test('save adds then replaces in place; delete removes', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final store = c.read(envelopesProvider.notifier);
      await c.read(envelopesProvider.future);
      await store.save(const Envelope(id: '1', name: 'Food', millimes: 1000));
      await store.save(const Envelope(id: '2', name: 'Bus', millimes: 2000));
      await store.save(const Envelope(id: '1', name: 'Food', millimes: 5000));
      expect(
        c.read(envelopesProvider).value!.map((e) => '${e.id}:${e.millimes}'),
        ['1:5000', '2:2000'],
      );
      await store.delete('1');
      expect(c.read(envelopesProvider).value!.map((e) => e.id), ['2']);
    });
  });

  testWidgets('make an envelope, pay cash from it, see what is left', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MasroufApp(locale: Locale('en'))),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Envelopes'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Split your cash'), findsOneWidget);

    await tester.tap(find.byTooltip('New envelope'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Going out');
    await tester.enterText(find.byType(TextFormField).last, '60');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('60 TND left of 60 TND'), findsOneWidget);

    // Pay 12.5 from the envelope through the normal transaction form.
    final c = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    final id = c.read(envelopesProvider).value!.single.id;
    c.read(routerProvider).push('/transactions/new');
    await tester.pumpAndSettle();
    await typeAmount(tester, '12.5');
    await pickCategory(tester, 'Food');
    await tester.ensureVisible(find.byTooltip('Paid from'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Paid from'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Going out').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(c.read(transactionsProvider).value!.single.envelope, id);
    expect(find.text('47.5 TND left of 60 TND'), findsOneWidget);
  });

  testWidgets('income has no envelope picker', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MasroufApp(locale: Locale('en'))),
    );
    await tester.pumpAndSettle();
    final c = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    await c
        .read(envelopesProvider.notifier)
        .save(const Envelope(id: '1', name: 'Food', millimes: 1000));
    c.read(routerProvider).push('/transactions/new');
    await tester.pumpAndSettle();
    expect(find.byTooltip('Paid from'), findsOneWidget);
    await tester.tap(find.text('Income'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Paid from'), findsNothing);
  });
}
