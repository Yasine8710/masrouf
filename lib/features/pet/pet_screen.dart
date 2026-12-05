import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/sheet.dart';

import '../../core/theme/app_spacing.dart';
import '../../l10n/generated/app_localizations.dart';
import '../budgets/budgets_store.dart';
import '../transactions/transactions_store.dart';
import 'pet.dart';

class PetScreen extends ConsumerWidget {
  const PetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final all = ref.watch(transactionsProvider).value ?? const [];
    final budgets = ref.watch(budgetsProvider).value ?? const {};
    final today = DateTime.now();
    final limits = budgets[DateTime(today.year, today.month)] ?? const {};
    // Only categories that have a limit count against the budget.
    final spent = spentByCategory(all, today).entries
        .where((e) => limits.containsKey(e.key))
        .fold(0, (s, e) => s + e.value);
    final mood = petMood(
      spent: spent,
      budget: monthBudgetTotal(budgets, today),
      today: today,
    );
    final streak = loggingStreak(all, today);
    // shortcut: emoji until there is pet artwork.
    final face = switch (mood) {
      PetMood.healthy => '🐱',
      PetMood.worried => '😿',
      PetMood.sick => '🤒',
    };
    return Scaffold(
      appBar: AppBar(title: Text(l.pet)),
      body: Sheet(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                face,
                style: TextStyle(fontSize: 64 + 24.0 * petStage(streak, mood)),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(switch (mood) {
                PetMood.healthy => l.petHealthy,
                PetMood.worried => l.petWorried,
                PetMood.sick => l.petSick,
              }),
              const SizedBox(height: AppSpacing.sm),
              Text(l.petStreak(streak)),
            ],
          ),
        ),
      ),
    );
  }
}
