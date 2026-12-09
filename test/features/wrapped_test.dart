import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:masrouf/app.dart';
import 'package:masrouf/features/transactions/transaction.dart';
import 'package:masrouf/features/transactions/transactions_store.dart';
import 'package:masrouf/features/wrapped/wrapped.dart';

Transaction t(int millimes, String category, DateTime d, {bool i = false}) =>
    Transaction(
      id: '$millimes-${d.day}',
      isIncome: i,
      millimes: millimes,
      category: category,
      date: d,
    );

void main() {
  test('recap covers only this month', () {
    final w = wrap([
      t(900000, 'salary', DateTime(2026, 12, 1), i: true),
      t(50000, 'food', DateTime(2026, 12, 2)),
      t(60000, 'food', DateTime(2026, 12, 2)),
      t(80000, 'rent', DateTime(2026, 12, 3)),
      t(999000, 'rent', DateTime(2026, 11, 3)),
    ], DateTime(2026, 12, 5));
    expect(w.income, 900000);
    expect(w.spent, 190000);
    expect(w.topCategory, 'food');
    expect(w.topCategoryMillimes, 110000);
    expect(w.biggest!.millimes, 80000);
    expect(w.saved, 710000);
    expect(w.daysWithoutSpending, 3); // 1st, 4th and 5th
    expect(w.entries, 4);
  });

  test('spending more than came in gives a negative saved', () {
    final w = wrap([
      t(18000, 'food', DateTime(2026, 12, 8)),
      t(25500, 'transport', DateTime(2026, 12, 9)),
    ], DateTime(2026, 12, 9));
    expect(w.income, 0);
    expect(w.spent, 43500);
    expect(w.saved, -43500);
  });

  test('quiet days start at the first entry, not the 1st', () {
    // Started logging on the 8th: days 1 to 7 are not "without spending".
    final w = wrap([
      t(18000, 'food', DateTime(2026, 12, 8)),
      t(5000, 'food', DateTime(2026, 12, 10)),
    ], DateTime(2026, 12, 12));
    expect(w.daysWithoutSpending, 3); // 9th, 11th and 12th
    expect(wrap(const [], DateTime(2026, 12, 12)).daysWithoutSpending, 0);
  });

  testWidgets('screen shows overspent with the month totals', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MasroufApp(locale: Locale('en'))),
    );
    await tester.pumpAndSettle();
    final c = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tx = c.read(transactionsProvider.notifier);
    await tx.save(t(100000, 'salary', today, i: true));
    await tx.save(t(118000, 'food', today));
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Month recap'));
    await tester.pumpAndSettle();
    expect(find.text('Overspent this month'), findsOneWidget);
    expect(find.text('18 TND'), findsOneWidget);
    expect(find.text('Income: 100 TND\nExpense: 118 TND'), findsOneWidget);
  });
}
