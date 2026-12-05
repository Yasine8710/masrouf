import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:masrouf/app.dart';
import 'package:masrouf/features/dashboard/afford.dart';
import 'package:masrouf/features/transactions/transaction.dart';
import 'package:masrouf/features/transactions/transactions_store.dart';

void main() {
  group('canIAfford', () {
    // 11 days left in March counting today; 300 TND left after bills,
    // so 27.272 TND safe to spend today.
    Affordability ask(
      int amount, {
      int income = 1000000,
      int budget = 0,
      Map<String, int> envelopes = const {},
    }) => canIAfford(
      amount: amount,
      today: DateTime(2026, 3, 21),
      income: income,
      spent: 400000,
      upcomingBills: 300000,
      budget: budget,
      envelopes: envelopes,
    );

    void expectAnswer(Affordability a, Verdict v, AffordReason r, int m) {
      expect((a.verdict, a.reason, a.millimes), (v, r, m));
    }

    test('no when it costs more than what is left after bills', () {
      expectAnswer(ask(400000), Verdict.no, AffordReason.short, 300000);
      expectAnswer(
        ask(1000, income: 100000),
        Verdict.no,
        AffordReason.short,
        0,
      );
    });

    test('careful when it breaks the month budget', () {
      expectAnswer(
        ask(150000, budget: 500000, envelopes: {'Shoes': 200000}),
        Verdict.careful,
        AffordReason.overBudget,
        50000,
      );
    });

    test('yes when an envelope covers it', () {
      final a = ask(150000, envelopes: {'Food': 100000, 'Shoes': 200000});
      expectAnswer(a, Verdict.yes, AffordReason.envelope, 200000);
      expect(a.envelope, 'Shoes');
    });

    test('careful above today safe to spend, yes within it', () {
      expectAnswer(
        ask(100000, envelopes: {'Food': 50000}),
        Verdict.careful,
        AffordReason.overToday,
        18181,
      );
      expectAnswer(ask(20000), Verdict.yes, AffordReason.fits, 25454);
      expectAnswer(ask(27272), Verdict.yes, AffordReason.fits, 24793);
      expect(ask(27273).verdict, Verdict.careful);
    });
  });

  testWidgets('dashboard opens the check and it answers as you type', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MasroufApp(locale: Locale('en'))),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Can I afford it?'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '10');
    await tester.pump();
    expect(find.text('No'), findsOneWidget);
    expect(
      find.text('Only 0 TND left this month after bills.'),
      findsOneWidget,
    );

    final c = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    final now = DateTime.now();
    await c
        .read(transactionsProvider.notifier)
        .save(
          Transaction(
            id: 'pay',
            isIncome: true,
            millimes: 1000000,
            category: 'salary',
            date: DateTime(now.year, now.month, now.day),
          ),
        );
    await tester.pump();
    expect(find.text('Yes'), findsOneWidget);
    expect(find.textContaining("Fits today's safe to spend"), findsOneWidget);
  });
}
