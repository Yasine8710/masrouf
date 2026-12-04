import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:masrouf/features/budgets/budgets_store.dart';
import 'package:masrouf/features/transactions/categories.dart';
import 'package:masrouf/features/onboarding/onboarding_data.dart';
import 'package:masrouf/features/onboarding/onboarding_gate.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('starter budget keeps at least 20% of income', () {
    // Every suggested category exists in the form, or its share is lost.
    expect(expenseCategories, containsAll(starterBudget(1000000).keys));
    final limits = starterBudget(1000000);
    expect(limits['food'], 280000);
    expect(limits.values.fold(0, (a, b) => a + b), 800000);
    expect(
      starterBudget(1234567).values.fold(0, (a, b) => a + b),
      lessThanOrEqualTo(987653),
    );
  });

  test('answers survive a save and load', () async {
    expect(await loadOnboarding(), isNull);
    await saveOnboarding(
      const OnboardingData(
        language: 'ar',
        currency: 'TND',
        incomeMillimes: 1500000,
        payday: 27,
        limits: {'food': 400000},
      ),
    );
    final loaded = (await loadOnboarding())!;
    expect(loaded.language, 'ar');
    expect(loaded.payday, 27);
    expect(loaded.limits, {'food': 400000});
  });

  testWidgets('income is required, then budget is applied', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: OnboardingGate(container: container),
      ),
    );
    await tester.pumpAndSettle();
    final start = find.byType(FilledButton);
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(await loadOnboarding(), isNull);

    await tester.enterText(find.byKey(const Key('income')), '1000');
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect((await loadOnboarding())!.incomeMillimes, 1000000);
    final now = DateTime.now();
    expect(
      monthBudgetTotal(await container.read(budgetsProvider.future), now),
      800000,
    );
  });
}
