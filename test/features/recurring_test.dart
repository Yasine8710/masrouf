import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:masrouf/app.dart';
import 'package:masrouf/features/recurring/recurring.dart';
import 'package:masrouf/features/recurring/recurring_store.dart';
import 'package:masrouf/features/transactions/transactions_store.dart';

const rent = Recurring(
  id: 'rent',
  isIncome: false,
  millimes: 450000,
  category: 'rent',
  day: 31,
);
const internet = Recurring(
  id: 'net',
  isIncome: false,
  millimes: 35500,
  category: 'bills',
  day: 5,
);
const salary = Recurring(
  id: 'pay',
  isIncome: true,
  millimes: 1500000,
  category: 'salary',
  day: 1,
);

void main() {
  final feb = DateTime(2026, 2);

  test('day 31 falls on the last day of short months', () {
    expect(rent.dueIn(feb), DateTime(2026, 2, 28));
    expect(rent.dueIn(DateTime(2028, 2)), DateTime(2028, 2, 29));
    expect(rent.dueIn(DateTime(2026, 3)), DateTime(2026, 3, 31));
    expect(internet.dueIn(feb), DateTime(2026, 2, 5));
  });

  test('upcoming bills total skips incomes and confirmed months', () {
    expect(upcomingBillsMillimes([rent, internet, salary], feb), 485500);
    final paid = rent.markDone(feb);
    expect(upcomingBillsMillimes([paid, internet, salary], feb), 35500);
    // Done in February only: March still counts it.
    expect(upcomingBillsMillimes([paid, internet], DateTime(2026, 3)), 485500);
    expect(upcomingBillsMillimes(const [], feb), 0);
  });

  test('confirm adds one transaction on the due day, once', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await c.read(recurringProvider.future);
    await c.read(transactionsProvider.future);
    final store = c.read(recurringProvider.notifier);
    await store.save(rent);
    await store.confirm('rent', feb);
    await store.confirm('rent', feb); // second tap: no duplicate

    final txs = c.read(transactionsProvider).value!;
    expect(txs, hasLength(1));
    expect(txs.single.isIncome, isFalse);
    expect(txs.single.millimes, 450000);
    expect(txs.single.category, 'rent');
    expect(txs.single.date, DateTime(2026, 2, 28));
    expect(c.read(recurringProvider).value!.single.isDoneIn(feb), isTrue);
  });

  testWidgets('adds a bill, one tap confirms it this month', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MasroufApp(locale: Locale('en'))),
    );
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/recurring');
    await tester.pumpAndSettle();
    expect(find.text('No recurring income or bills'), findsOneWidget);

    await tester.tap(find.byTooltip('New recurring'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '450');
    await tester.tap(find.text('Category'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rent').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final now = DateTime.now();
    expect(find.text('Rent'), findsOneWidget);
    expect(find.text('Day ${now.day}'), findsOneWidget);
    expect(find.text('-450 TND'), findsNWidgets(2)); // row + still due total

    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm'), findsNothing);
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.text('0 TND'), findsOneWidget); // nothing left due

    final c = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    final tx = c.read(transactionsProvider).value!.single;
    expect(tx.millimes, 450000);
    expect(tx.date, DateTime(now.year, now.month, now.day));
  });
}
