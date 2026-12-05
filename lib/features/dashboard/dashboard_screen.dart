import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/money.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/amount_text.dart';
import '../../l10n/generated/app_localizations.dart';
import '../budgets/budgets_store.dart';
import '../envelopes/envelopes_store.dart';
import '../recurring/recurring_store.dart';
import '../seasons/seasons.dart';
import '../sync/sync_button.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sheet.dart';
import '../receipt/receipt_scan.dart';
import '../transactions/transaction_row.dart';
import '../transactions/transactions_store.dart';
import 'safe_to_spend.dart';

/// Home: plum header with safe to spend today and four quick actions; on
/// the sheet, the month's budget card, cash envelopes, the season or recap
/// banner and the latest entries.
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
    final daysLeft =
        DateUtils.getDaysInMonth(today.year, today.month) - today.day + 1;
    final cs = Theme.of(context).colorScheme;
    final dark = cs.brightness == Brightness.dark;
    final season = upcomingSeason(today);
    final seasonExtra = season == null ? 0 : lastSeasonExtra(all, season);

    final level = budget == 0 ? null : budgetLevel(spent, budget);
    final cash = envelopes.fold(0, (sum, e) => sum + envelopeLeft(e, all));

    Widget section(String title, {VoidCallback? onMore}) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg + 4,
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(child: Text(title, style: text.titleMedium)),
          if (onMore != null)
            TextButton.icon(
              onPressed: onMore,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.chevron_right_rounded, size: 18),
              label: Text(l.seeAll),
            ),
        ],
      ),
    );

    final onPlumMuted = AppColors.onPlumMuted;
    final header = Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg + 4,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _Logo(),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l.appTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleLarge?.copyWith(color: AppColors.onPlum),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 150),
                child: _Pill(l.daysLeft(daysLeft)),
              ),
              const SizedBox(width: AppSpacing.xs),
              const _Round(child: SyncButton()),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l.safeToSpendToday,
            style: text.bodyMedium?.copyWith(color: onPlumMuted),
          ),
          const SizedBox(height: AppSpacing.xs),
          BigAmount(
            safe,
            color: AppColors.onPlum,
            softColor: onPlumMuted,
            negativeColor: AppColors.darkError,
          ),
          if (bills > 0)
            Text(
              l.billsDue(formatAmount(bills, lang)),
              style: text.bodySmall?.copyWith(color: onPlumMuted),
            ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Action(
                icon: Icons.add_rounded,
                tint: AppColors.magenta,
                label: l.qaAdd,
                tooltip: l.addTransaction,
                onTap: () => context.push('/transactions/new'),
              ),
              _Action(
                icon: Icons.document_scanner_rounded,
                tint: const Color(0xFFB8A1FF),
                label: l.qaScan,
                tooltip: l.scanReceipt,
                onTap: () => scanReceipt(context),
              ),
              _Action(
                icon: Icons.shopping_bag_rounded,
                tint: const Color(0xFFFFB38A),
                label: l.qaAfford,
                tooltip: l.canIAfford,
                onTap: () => context.push('/afford'),
              ),
              _Action(
                icon: Icons.payments_rounded,
                tint: const Color(0xFFA8E68A),
                label: l.envelopes,
                tooltip: l.envelopes,
                onTap: () => context.push('/envelopes'),
              ),
            ],
          ),
        ],
      ),
    );

    final budgetCard = _GradientCard(
      onTap: () => context.go('/budgets'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.spentThisMonth,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.labelMedium?.copyWith(color: Colors.white70),
          ),
          const Spacer(),
          BigAmount(
            spent,
            size: 30,
            color: Colors.white,
            softColor: Colors.white70,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            budget == 0
                ? l.noBudgetShort
                : '${l.budgetLimit}: ${formatAmount(budget, lang)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(color: Colors.white),
          ),
          if (budget > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: (spent / budget).clamp(0, 1).toDouble(),
                minHeight: 4,
                backgroundColor: Colors.white24,
                color: switch (level) {
                  BudgetLevel.over => const Color(0xFFFFD0D0),
                  BudgetLevel.warning => const Color(0xFFFFE2A8),
                  _ => Colors.white,
                },
              ),
            ),
          ],
        ],
      ),
    );

    final mint = dark ? AppColors.darkMint : AppColors.mint;
    final onMint = dark ? AppColors.darkOnMint : AppColors.onMint;
    final cashTile = Material(
      color: mint,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/envelopes'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md + 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.savings_rounded, color: onMint),
              const Spacer(),
              Text(
                l.envelopes,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelLarge?.copyWith(color: onMint),
              ),
              Text(
                formatAmount(cash, lang),
                textDirection: TextDirection.ltr,
                style: AppTypography.figure(20, onMint),
              ),
              Text(
                l.yourCash,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(
                  color: onMint.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final banner = Material(
      color: dark ? AppColors.darkSunken : AppColors.plum,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: season == null ? () => context.push('/wrapped') : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md + 2,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.plumTile,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  season == null
                      ? Icons.auto_awesome_rounded
                      : Icons.event_note_rounded,
                  color: AppColors.magenta,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      season == null
                          ? l.wrapped
                          : '${seasonLabel(l, season.season)} · '
                                '${l.seasonIn(daysBetween(today, season.start))}',
                      style: text.titleSmall?.copyWith(color: AppColors.onPlum),
                    ),
                    if (season != null && seasonExtra > 0)
                      Text(
                        l.seasonSaveHint(
                          formatAmount(seasonExtra, lang),
                          formatAmount(
                            monthlySaving(seasonExtra, today, season.start),
                            lang,
                          ),
                        ),
                        style: text.bodySmall?.copyWith(color: onPlumMuted),
                      )
                    else if (season == null)
                      Text(
                        '${l.spentThisMonth}: ${formatAmount(spent, lang)}',
                        style: text.bodySmall?.copyWith(color: onPlumMuted),
                      ),
                  ],
                ),
              ),
              if (season == null)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.onPlumMuted,
                ),
            ],
          ),
        ),
      ),
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            header,
            Expanded(
              child: Sheet(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                  children: [
                    section(
                      l.monthSection,
                      onMore: () => context.go('/budgets'),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: SizedBox(
                        height: 156,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(flex: 3, child: budgetCard),
                            const SizedBox(width: AppSpacing.sm + 2),
                            Expanded(flex: 2, child: cashTile),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: banner,
                    ),
                    section(
                      l.latestTransactions,
                      onMore: all.isEmpty
                          ? null
                          : () => context.go('/transactions'),
                    ),
                    if (all.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg + 4,
                          vertical: AppSpacing.sm,
                        ),
                        child: Text(
                          l.noTransactions,
                          style: text.bodyMedium?.copyWith(color: muted),
                        ),
                      ),
                    for (final t in all.take(5)) TransactionRow(t),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) => Container(
    width: 30,
    height: 30,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      color: AppColors.onPlum,
      shape: BoxShape.circle,
    ),
    child: const Text(
      'M',
      style: TextStyle(
        fontFamily: 'Archivo',
        fontWeight: FontWeight.w600,
        fontSize: 16,
        height: 1,
        color: AppColors.plum,
      ),
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: AppColors.violet,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: AppColors.onPlum, fontSize: 12),
    ),
  );
}

/// A soft round well for a header icon button.
class _Round extends StatelessWidget {
  const _Round({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.onPlum.withValues(alpha: 0.1),
      shape: BoxShape.circle,
    ),
    child: IconTheme.merge(
      data: const IconThemeData(color: AppColors.onPlum, size: 20),
      child: child,
    ),
  );
}

/// A quick action: a dark rounded tile with a tinted icon, label below.
class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.tint,
    required this.label,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final Color tint;
  final String label;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: SizedBox(
          width: 76,
          child: Column(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.plumTile,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(
                    color: AppColors.onPlum.withValues(alpha: 0.06),
                  ),
                ),
                child: Icon(icon, color: tint, size: 28),
              ),
              const SizedBox(height: AppSpacing.xs + 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AppColors.onPlum, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The magenta card: the month's main figure, like a debit card.
class _GradientCard extends StatelessWidget {
  const _GradientCard({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF06AB0), AppColors.magenta, AppColors.magentaDeep],
        stops: [0, 0.45, 1],
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.magentaDeep.withValues(alpha: 0.3),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md + 2),
          child: child,
        ),
      ),
    ),
  );
}
