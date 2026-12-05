import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/money.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/amount_text.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth.dart';
import '../budgets/budgets_store.dart';
import '../envelopes/envelopes_store.dart';
import '../recurring/recurring_store.dart';
import '../seasons/seasons.dart';
import '../sync/sync_button.dart';
import '../sync/sync.dart';
import '../transactions/categories.dart';
import '../transactions/transactions_store.dart';
import 'safe_to_spend.dart';

/// Home: safe to spend today, the month against its budget, spending by
/// category and the latest transactions.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final all = ref.watch(transactionsProvider).value ?? const [];
    final budgets = ref.watch(budgetsProvider).value ?? const {};
    final recurring = ref.watch(recurringProvider).value ?? const [];
    final envelopes = ref.watch(envelopesProvider).value ?? const [];

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final month = inMonth(all, today);
    final income = month
        .where((t) => t.isIncome)
        .fold(0, (s, t) => s + t.millimes);
    final spent = month
        .where((t) => !t.isIncome)
        .fold(0, (s, t) => s + t.millimes);
    final bills = upcomingBillsMillimes(recurring, today);
    final safe = safeToSpendToday(
      today: today,
      income: income,
      spent: spent,
      upcomingBills: bills,
      // shortcut: no savings goals yet; pass the goal amount once they exist.
    );
    final budget = monthBudgetTotal(budgets, today);
    final byCategory = spentByCategory(all, today).entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final season = upcomingSeason(today);
    final seasonExtra = season == null ? 0 : lastSeasonExtra(all, season);

    Widget card(List<Widget> children, {VoidCallback? onTap}) => Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    );
    Widget label(String s) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(s, style: text.labelMedium?.copyWith(color: muted)),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l.appTitle),
        actions: [
          IconButton(
            tooltip: l.canIAfford,
            icon: const Icon(Icons.shopping_bag_outlined),
            onPressed: () => context.push('/afford'),
          ),
          IconButton(
            tooltip: l.wrapped,
            icon: const Icon(Icons.auto_awesome_outlined),
            onPressed: () => context.push('/wrapped'),
          ),
          IconButton(
            tooltip: l.studentMode,
            icon: const Icon(Icons.school_outlined),
            onPressed: () => context.push('/student'),
          ),
          IconButton(
            tooltip: l.sharedBudgets,
            icon: const Icon(Icons.group_outlined),
            onPressed: () => context.push('/shared'),
          ),
          IconButton(
            tooltip: l.pet,
            icon: const Icon(Icons.pets_outlined),
            onPressed: () => context.push('/pet'),
          ),
          const SyncButton(),
          if (ref.watch(authApiProvider).enabled)
            IconButton(
              tooltip: l.signOut,
              icon: const Icon(Icons.logout),
              // The router sends the user to /login once signed out.
              onPressed: () =>
                  signOutAndClear(ref, ref.read(authApiProvider).signOut),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: l.addTransaction,
        onPressed: () => context.push('/transactions/new'),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          88, // clear of the FAB
        ),
        children: [
          card(onTap: () => context.push('/recurring'), [
            label(l.safeToSpendToday),
            AmountText(safe, style: text.displayMedium),
            if (bills > 0) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${l.upcomingBills}: ${formatAmount(bills, lang)}',
                style: text.bodySmall?.copyWith(color: muted),
              ),
            ],
          ]),
          if (season != null) ...[
            const SizedBox(height: AppSpacing.md),
            card([
              label(seasonLabel(l, season.season)),
              Text(
                l.seasonIn(daysBetween(today, season.start)),
                style: text.titleLarge,
              ),
              if (seasonExtra > 0) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l.seasonSaveHint(
                    formatAmount(seasonExtra, lang),
                    formatAmount(
                      monthlySaving(seasonExtra, today, season.start),
                      lang,
                    ),
                  ),
                  style: text.bodySmall,
                ),
              ],
            ]),
          ],
          const SizedBox(height: AppSpacing.md),
          card(onTap: () => context.push('/budgets'), [
            label(l.spentThisMonth),
            if (budget == 0) ...[
              AmountText(spent, style: text.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(l.noBudgetSet, style: text.bodySmall),
            ] else ...[
              Text(
                l.budgetSpentOf(
                  formatAmount(spent, lang),
                  formatAmount(budget, lang),
                ),
                style: text.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              LinearProgressIndicator(
                value: (spent / budget).clamp(0, 1).toDouble(),
                color: switch (budgetLevel(spent, budget)) {
                  BudgetLevel.ok => null,
                  BudgetLevel.warning => MoneyColors.of(context).warning,
                  BudgetLevel.over => Theme.of(context).colorScheme.error,
                },
              ),
            ],
          ]),
          const SizedBox(height: AppSpacing.md),
          card(onTap: () => context.push('/envelopes'), [
            label(l.envelopes),
            if (envelopes.isEmpty)
              Text(l.noEnvelopes, style: text.bodySmall)
            else
              AmountText(
                envelopes.fold(0, (sum, e) => sum + envelopeLeft(e, all)),
                style: text.titleLarge,
              ),
          ]),
          if (byCategory.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            card([
              label(l.spendingByCategory),
              for (final e in byCategory)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(categoryLabel(l, e.key))),
                          AmountText(e.value),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      // Bars relative to the biggest category.
                      LinearProgressIndicator(
                        value: e.value / byCategory.first.value,
                      ),
                    ],
                  ),
                ),
            ]),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(l.latestTransactions, style: text.titleMedium),
              ),
              TextButton(
                onPressed: () => context.push('/transactions'),
                child: Text(l.seeAll),
              ),
            ],
          ),
          if (all.isEmpty) Text(l.noTransactions, style: text.bodyMedium),
          for (final t in all.take(5))
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(categoryLabel(l, t.category)),
              subtitle: t.note.isEmpty ? null : Text(t.note),
              trailing: AmountText(
                t.millimes,
                kind: t.isIncome ? AmountKind.income : AmountKind.expense,
              ),
              onTap: () => context.push('/transactions/${t.id}'),
            ),
        ],
      ),
    );
  }
}
