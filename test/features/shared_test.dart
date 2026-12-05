import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:masrouf/app.dart';
import 'package:masrouf/features/shared/shared.dart';

SharedExpense paid(String by, Map<String, int> shares) =>
    SharedExpense(id: by, note: '', paidBy: by, shares: shares);

void main() {
  group('pure', () {
    test('splitEqually gives leftover millimes to the first members', () {
      expect(splitEqually(10000, ['a', 'b', 'c']), {
        'a': 3334,
        'b': 3333,
        'c': 3333,
      });
    });

    test('balances: payer is owed, sharers owe', () {
      const b = SharedBudget(id: '1', name: 'Flat', members: ['a', 'b', 'c']);
      final withExpenses = SharedBudget(
        id: b.id,
        name: b.name,
        members: b.members,
        expenses: [
          paid('a', {'a': 10000, 'b': 10000, 'c': 10000}),
          paid('b', {'a': 3000, 'b': 3000}),
        ],
      );
      expect(balances(withExpenses), {'a': 17000, 'b': -7000, 'c': -10000});
    });

    test('settleUp needs at most n-1 transfers and clears every balance', () {
      final t = settleUp({'a': 17000, 'b': -7000, 'c': -10000, 'd': 0});
      expect(t, [
        (from: 'c', to: 'a', millimes: 10000),
        (from: 'b', to: 'a', millimes: 7000),
      ]);
      expect(settleUp({'a': 0, 'b': 0}), isEmpty);
    });

    test('settleUp pairs debtors with creditors', () {
      final t = settleUp({'a': 5000, 'b': 5000, 'c': -6000, 'd': -4000});
      expect(t.length, 3);
      final left = {'a': 5000, 'b': 5000, 'c': -6000, 'd': -4000};
      for (final x in t) {
        left[x.from] = left[x.from]! + x.millimes;
        left[x.to] = left[x.to]! - x.millimes;
      }
      expect(left.values.every((v) => v == 0), isTrue);
    });
  });

  group('store', () {
    test('save adds then replaces in place; delete removes', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final store = c.read(sharedProvider.notifier);
      await c.read(sharedProvider.future);
      await store.save(const SharedBudget(id: '1', name: 'A', members: []));
      await store.save(const SharedBudget(id: '2', name: 'B', members: []));
      await store.save(const SharedBudget(id: '1', name: 'C', members: []));
      expect(c.read(sharedProvider).value!.map((b) => '${b.id}:${b.name}'), [
        '1:C',
        '2:B',
      ]);
      await store.delete('1');
      expect(c.read(sharedProvider).value!.map((b) => b.id), ['2']);
    });

    test('a budget survives a JSON round trip', () {
      final b = SharedBudget(
        id: '1',
        name: 'Flat',
        members: const ['a', 'b'],
        expenses: [
          paid('a', {'a': 1, 'b': 2}),
        ],
      );
      final back = SharedBudget.fromJson(b.toJson());
      expect(back.toJson(), b.toJson());
      expect(back.expenses.single.millimes, 3);
    });
  });

  testWidgets('make a shared budget, split an expense, see who owes whom', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MasroufApp(locale: Locale('en'))),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shared budgets'));
    await tester.pumpAndSettle();
    expect(find.textContaining('roommates'), findsOneWidget);

    await tester.tap(find.byTooltip('New shared budget'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Flat');
    await tester.enterText(find.byType(TextFormField).last, 'Sami, Ines');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flat'));
    await tester.pumpAndSettle();
    expect(find.text('All settled up'), findsOneWidget);

    await tester.tap(find.byTooltip('New shared expense'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Groceries');
    await tester.enterText(find.byType(TextFormField).at(1), '30');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Ines owes Sami 15 TND'), findsOneWidget);
    expect(find.text('Paid by: Sami'), findsOneWidget);
  });
}
