import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:masrouf/app.dart';
import 'package:masrouf/features/transactions/transaction.dart';
import 'package:masrouf/features/transactions/transactions_store.dart';

Future<ProviderContainer> openList(WidgetTester tester) async {
  await tester.pumpWidget(
    const ProviderScope(child: MasroufApp(locale: Locale('en'))),
  );
  await tester.pumpAndSettle();
  GoRouter.of(tester.element(find.byType(Scaffold))).go('/transactions');
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(Scaffold)));
}

Future<void> pickCategory(WidgetTester tester, String label) async {
  await tester.tap(find.text('Category'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

DateTime get today {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

void main() {
  testWidgets('adds an expense, shown under Today', (tester) async {
    await openList(tester);
    expect(find.text('No transactions this month'), findsOneWidget);

    await tester.tap(find.byTooltip('New transaction'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '12,5');
    await pickCategory(tester, 'Food');
    await tester.enterText(find.byType(TextFormField).last, 'lablabi');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('lablabi'), findsOneWidget);
    expect(find.text('-12.5 TND'), findsOneWidget);
  });

  testWidgets('rejects zero amount and missing category', (tester) async {
    await openList(tester);
    await tester.tap(find.byTooltip('New transaction'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '0');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter an amount above 0 (3 decimals max)'),
      findsOneWidget,
    );
    expect(find.text('Choose a category'), findsOneWidget);
    expect(find.text('New transaction'), findsOneWidget); // still on the form
  });

  testWidgets('income uses income categories and shows +', (tester) async {
    await openList(tester);
    await tester.tap(find.byTooltip('New transaction'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Income'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '1500');
    await pickCategory(tester, 'Salary');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('+1,500 TND'), findsOneWidget);
  });

  testWidgets('edits, deletes, and undo brings it back', (tester) async {
    final c = await openList(tester);
    await c
        .read(transactionsProvider.notifier)
        .save(
          Transaction(
            id: 'a',
            isIncome: false,
            millimes: 3000,
            category: 'transport',
            date: today,
          ),
        );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Transport'));
    await tester.pumpAndSettle();
    expect(find.text('Edit'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, '4.25');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('-4.25 TND'), findsOneWidget);

    await tester.tap(find.text('Transport'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Transport'), findsNothing);
    expect(find.text('Transaction deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('-4.25 TND'), findsOneWidget);
  });

  testWidgets('month filter shows only that month', (tester) async {
    final c = await openList(tester);
    final lastMonth = DateTime(today.year, today.month - 1, 15);
    await c
        .read(transactionsProvider.notifier)
        .save(
          Transaction(
            id: 'old',
            isIncome: false,
            millimes: 7000,
            category: 'bills',
            date: lastMonth,
          ),
        );
    await tester.pumpAndSettle();
    expect(find.text('Bills (STEG, SONEDE)'), findsNothing);

    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('Bills (STEG, SONEDE)'), findsOneWidget);
  });
}
