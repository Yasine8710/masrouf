import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:masrouf/app.dart';
import 'package:masrouf/core/money.dart';
import 'package:masrouf/features/budgets/budgets_store.dart';
import 'package:masrouf/features/dashboard/safe_to_spend.dart';
import 'package:masrouf/features/recurring/recurring.dart';
import 'package:masrouf/features/recurring/recurring_store.dart';
import 'package:masrouf/features/transactions/transaction.dart';
import 'package:masrouf/features/transactions/transactions_store.dart';

void main() {
  testWidgets('shows safe to spend, budget, last 5', (tester) async {
    // Tall screen so the lazy list builds every row.
    tester.view.physicalSize = const Size(1200, 6000);
    addTearDown(tester.view.reset);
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
    await tx.save(
      Transaction(
        id: 'pay',
        isIncome: true,
        millimes: 1000000,
        category: 'salary',
        date: today,
      ),
    );
    await tx.save(
      Transaction(
        id: 'bus',
        isIncome: false,
        millimes: 50000,
        category: 'transport',
        date: today,
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tx.save(
        Transaction(
          id: 'f$i',
          isIncome: false,
          millimes: 20000,
          category: 'food',
          date: today,
          note: 'meal $i',
        ),
      );
    }
    await c.read(budgetsProvider.notifier).setLimit(today, 'food', 200000);
    await c
        .read(recurringProvider.notifier)
        .save(
          const Recurring(
            id: 'rent',
            isIncome: false,
            millimes: 300000,
            category: 'rent',
            day: 28,
          ),
        );
    await tester.pumpAndSettle();

    final safe = safeToSpendToday(
      today: today,
      income: 1000000,
      spent: 150000,
      spentToday: 150000, // every expense above is dated today
      upcomingBills: 300000,
    );
    expect(find.text(formatAmount(safe, 'en')), findsOneWidget);
    expect(find.text('Bills still due: 300 TND'), findsOneWidget);
    // The sky month card: spent this month against the monthly limit.
    expect(find.text('150 TND'), findsOneWidget);
    expect(find.text('Monthly limit: 200 TND'), findsOneWidget);

    // 7 transactions this month, only the latest 5 listed.
    expect(find.byType(ListTile), findsNWidgets(5));
  });
}
