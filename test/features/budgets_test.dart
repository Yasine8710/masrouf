import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:masrouf/app.dart';
import 'package:masrouf/core/theme/app_colors.dart';
import 'package:masrouf/features/budgets/budgets_store.dart';
import 'package:masrouf/features/transactions/transaction.dart';
import 'package:masrouf/features/transactions/transactions_store.dart';

Future<ProviderContainer> openBudgets(WidgetTester tester) async {
  await tester.pumpWidget(
    const ProviderScope(child: MasroufApp(locale: Locale('en'))),
  );
  await tester.pumpAndSettle();
  GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/budgets');
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
}

DateTime get thisMonth => DateTime(DateTime.now().year, DateTime.now().month);

Transaction expense(String id, int millimes, String category, DateTime d) =>
    Transaction(
      id: id,
      isIncome: false,
      millimes: millimes,
      category: category,
      date: d,
    );

Color? barColor(WidgetTester tester) => tester
    .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
    .color;

void main() {
  group('pure', () {
    test('budgetLevel: warning from 80%, over above 100%', () {
      expect(budgetLevel(79, 100), BudgetLevel.ok);
      expect(budgetLevel(80, 100), BudgetLevel.warning);
      expect(budgetLevel(100, 100), BudgetLevel.warning);
      expect(budgetLevel(101, 100), BudgetLevel.over);
    });

    test('monthBudgetTotal sums only that month', () {
      final budgets = {
        DateTime(2026, 3): {'food': 200000, 'transport': 50500},
        DateTime(2026, 2): {'food': 999000},
      };
      expect(monthBudgetTotal(budgets, DateTime(2026, 3, 17)), 250500);
      expect(monthBudgetTotal(budgets, DateTime(2026, 4)), 0);
    });

    test('spentByCategory skips income and other months', () {
      final all = [
        expense('a', 3000, 'food', DateTime(2026, 3, 2)),
        expense('b', 4500, 'food', DateTime(2026, 3, 30)),
        expense('c', 9000, 'food', DateTime(2026, 2, 28)),
        Transaction(
          id: 'd',
          isIncome: true,
          millimes: 1000000,
          category: 'other_expense',
          date: DateTime(2026, 3, 5),
        ),
      ];
      expect(spentByCategory(all, DateTime(2026, 3)), {'food': 7500});
    });
  });

  group('store', () {
    test('setLimit sets, and 0 removes', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final store = c.read(budgetsProvider.notifier);
      await c.read(budgetsProvider.future);
      await store.setLimit(DateTime(2026, 3, 9), 'food', 120000);
      expect(c.read(budgetsProvider).value![DateTime(2026, 3)], {
        'food': 120000,
      });
      await store.setLimit(DateTime(2026, 3), 'food', 0);
      expect(c.read(budgetsProvider).value![DateTime(2026, 3)], isEmpty);
    });

    test('copyPreviousMonth crosses the year, keeps set limits', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final store = c.read(budgetsProvider.notifier);
      await c.read(budgetsProvider.future);
      expect(await store.copyPreviousMonth(DateTime(2027, 1)), isFalse);
      await store.setLimit(DateTime(2026, 12), 'food', 100000);
      await store.setLimit(DateTime(2026, 12), 'bills', 60000);
      await store.setLimit(DateTime(2027, 1), 'food', 80000);
      expect(await store.copyPreviousMonth(DateTime(2027, 1, 20)), isTrue);
      expect(c.read(budgetsProvider).value![DateTime(2027, 1)], {
        'food': 80000,
        'bills': 60000,
      });
    });
  });

  testWidgets('sets a limit, bar turns amber at 80% and red over', (
    tester,
  ) async {
    final c = await openBudgets(tester);
    expect(find.text('No limit'), findsWidgets); // last rows lazy, offscreen

    await tester.tap(find.text('Food'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '100');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('0 TND of 100 TND'), findsOneWidget);
    expect(barColor(tester), isNull); // theme ink

    final tx = c.read(transactionsProvider.notifier);
    await tx.save(expense('a', 80000, 'food', thisMonth));
    await tester.pumpAndSettle();
    expect(find.text('80 TND of 100 TND'), findsOneWidget);
    expect(barColor(tester), AppColors.darkWarning); // the app is dark

    await tx.save(expense('b', 20500, 'food', thisMonth));
    await tester.pumpAndSettle();
    expect(find.text('100.5 TND of 100 TND'), findsOneWidget);
    expect(barColor(tester), AppColors.darkError);
  });

  testWidgets('rejects a bad limit, empty removes it', (tester) async {
    final c = await openBudgets(tester);
    await c
        .read(budgetsProvider.notifier)
        .setLimit(thisMonth, 'transport', 40000);
    await tester.pumpAndSettle();
    expect(find.text('0 TND of 40 TND'), findsOneWidget);

    await tester.tap(find.text('Transport'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'abc');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter an amount above 0 (3 decimals max)'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField), '');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('0 TND of 40 TND'), findsNothing);
    expect(c.read(budgetsProvider).value![thisMonth], isEmpty);
  });

  testWidgets('copies last month in one tap', (tester) async {
    final c = await openBudgets(tester);
    await tester.tap(find.byTooltip('Copy last month'));
    await tester.pumpAndSettle();
    expect(find.text('No budgets last month'), findsOneWidget);

    await c
        .read(budgetsProvider.notifier)
        .setLimit(
          DateTime(thisMonth.year, thisMonth.month - 1),
          'bills',
          70000,
        );
    await tester.tap(find.byTooltip('Copy last month'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('0 TND of 70 TND'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('0 TND of 70 TND'), findsOneWidget);
  });
}
