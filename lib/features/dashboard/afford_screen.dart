import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/sheet.dart';

import '../../core/money.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../l10n/generated/app_localizations.dart';
import '../budgets/budgets_store.dart';
import '../envelopes/envelopes_store.dart';
import '../recurring/recurring_store.dart';
import '../transactions/transactions_store.dart';
import 'afford.dart';

/// Type a price, get yes / careful / no and one line why, from this month's
/// income, spending, bills, budget and envelopes.
class AffordScreen extends ConsumerStatefulWidget {
  const AffordScreen({super.key});

  @override
  ConsumerState<AffordScreen> createState() => _AffordScreenState();
}

class _AffordScreenState extends ConsumerState<AffordScreen> {
  int? _amount;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final text = Theme.of(context).textTheme;
    final all = ref.watch(transactionsProvider).value ?? const [];
    final budgets = ref.watch(budgetsProvider).value ?? const {};
    final recurring = ref.watch(recurringProvider).value ?? const [];
    final envelopes = ref.watch(envelopesProvider).value ?? const [];

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final month = inMonth(all, today);
    final amount = _amount;
    final answer = amount == null || amount <= 0
        ? null
        : canIAfford(
            amount: amount,
            today: today,
            income: month
                .where((t) => t.isIncome)
                .fold(0, (s, t) => s + t.millimes),
            spent: month
                .where((t) => !t.isIncome)
                .fold(0, (s, t) => s + t.millimes),
            spentToday: month
                .where((t) => !t.isIncome && DateUtils.isSameDay(t.date, today))
                .fold(0, (s, t) => s + t.millimes),
            upcomingBills: upcomingBillsMillimes(recurring, today),
            budget: monthBudgetTotal(budgets, today),
            envelopes: {
              for (final e in envelopes) e.name: envelopeLeft(e, all),
            },
          );

    return Scaffold(
      appBar: AppBar(title: Text(l.canIAfford)),
      body: Sheet(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            TextField(
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l.price),
              onChanged: (v) => setState(() => _amount = parseMillimes(v)),
            ),
            if (answer != null) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(
                switch (answer.verdict) {
                  Verdict.yes => l.affordYes,
                  Verdict.careful => l.affordCareful,
                  Verdict.no => l.affordNo,
                },
                style: text.headlineMedium?.copyWith(
                  color: switch (answer.verdict) {
                    Verdict.yes => MoneyColors.of(context).income,
                    Verdict.careful => MoneyColors.of(context).warning,
                    Verdict.no => Theme.of(context).colorScheme.error,
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(switch (answer.reason) {
                AffordReason.short => l.affordShort(
                  formatAmount(answer.millimes, lang),
                ),
                AffordReason.overBudget => l.affordOverBudget(
                  formatAmount(answer.millimes, lang),
                ),
                AffordReason.envelope => l.affordEnvelope(
                  answer.envelope!,
                  formatAmount(answer.millimes, lang),
                ),
                AffordReason.overToday => l.affordOverToday(
                  formatAmount(answer.millimes, lang),
                ),
                AffordReason.fits => l.affordFits(
                  formatAmount(answer.millimes, lang),
                ),
              }, style: text.bodyLarge),
            ],
          ],
        ),
      ),
    );
  }
}
