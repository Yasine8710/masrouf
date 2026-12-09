import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/money.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/amount_text.dart';
import '../../core/widgets/icon_well.dart';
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

/// Home: on the canvas, the dark hero card with safe to spend today; on the
/// sheet, three quick actions, the month's budget card, cash envelopes, the
/// season or recap card and the latest entries.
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
    final spentToday = month
        .where((t) => !t.isIncome && DateUtils.isSameDay(t.date, today))
        .fold(0, (s, t) => s + t.millimes);
    final bills = upcomingBillsMillimes(recurring, today);
    final safe = safeToSpendToday(
      today: today,
      income: income,
      spent: spent,
      spentToday: spentToday,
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
    final tints = AppTints.of(context);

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

    final header = Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _Logo(),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: Text(
                  l.appTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleLarge,
                ),
              ),
              const _Round(child: SyncButton()),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _HeroCard(
            label: l.safeToSpendToday,
            pill: l.daysLeft(daysLeft),
            millimes: safe,
            footnote: bills > 0 ? l.billsDue(formatAmount(bills, lang)) : null,
          ),
        ],
      ),
    );

    final actions = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: _Action(
              icon: Icons.document_scanner_rounded,
              label: l.qaScan,
              tooltip: l.scanReceipt,
              onTap: () => scanReceipt(context),
            ),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: _Action(
              icon: Icons.shopping_bag_rounded,
              label: l.qaAfford,
              tooltip: l.canIAfford,
              onTap: () => context.push('/afford'),
            ),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: _Action(
              icon: Icons.payments_rounded,
              label: l.envelopes,
              tooltip: l.envelopes,
              onTap: () => context.push('/envelopes'),
            ),
          ),
        ],
      ),
    );

    // The month card: soft sky, spent against the monthly limit.
    final sky = dark ? AppColors.darkSky : AppColors.sky;
    final onSky = dark ? AppColors.darkOnSky : AppColors.ink;
    final budgetCard = _Tile(
      color: sky,
      onTap: () => context.go('/budgets'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.spentThisMonth,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.labelMedium?.copyWith(color: onSky),
          ),
          const Spacer(),
          BigAmount(
            spent,
            size: 30,
            color: onSky,
            softColor: onSky.withValues(alpha: 0.7),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            budget == 0
                ? l.noBudgetShort
                : '${l.budgetLimit}: ${formatAmount(budget, lang)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(color: onSky),
          ),
          if (budget > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: (spent / budget).clamp(0, 1).toDouble(),
                minHeight: 6,
                backgroundColor: cs.surface.withValues(alpha: 0.6),
                color: switch (level) {
                  BudgetLevel.over => cs.error,
                  BudgetLevel.warning => MoneyColors.of(context).warning,
                  _ => onSky,
                },
              ),
            ),
          ],
        ],
      ),
    );

    // Cash in envelopes: a sage tile with a round badge.
    final sage = tints[0];
    final onSage = dark ? sage.on : AppColors.ink;
    final cashTile = _Tile(
      color: sage.fill,
      onTap: () => context.push('/envelopes'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(
            Icons.savings_rounded,
            color: sage.on,
            onColor: dark ? sage.fill : AppColors.paper,
            size: 36,
          ),
          const Spacer(),
          Text(
            l.envelopes,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.labelLarge?.copyWith(color: onSage),
          ),
          Text(
            formatAmount(cash, lang),
            textDirection: TextDirection.ltr,
            style: AppTypography.figure(20, onSage),
          ),
          Text(
            l.yourCash,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(
              color: onSage.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );

    // The season or recap card: white, outlined, a round badge at the end.
    final badge = tints[1];
    final banner = Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: cs.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: season == null ? () => context.push('/wrapped') : null,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg,
            AppSpacing.md + 2,
            AppSpacing.md + 2,
            AppSpacing.md + 2,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      season == null
                          ? l.wrapped
                          : '${seasonLabel(l, season.season)} · '
                                '${l.seasonIn(daysBetween(today, season.start))}',
                      style: text.titleSmall,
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
                        style: text.bodySmall?.copyWith(color: muted),
                      )
                    else if (season == null)
                      Text(
                        '${l.spentThisMonth}: ${formatAmount(spent, lang)}',
                        style: text.bodySmall?.copyWith(color: muted),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              IconBadge(
                season == null
                    ? Icons.auto_awesome_rounded
                    : Icons.event_note_rounded,
                color: badge.on,
                onColor: dark ? badge.fill : AppColors.paper,
                size: 44,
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
                    actions,
                    section(
                      l.monthSection,
                      onMore: () => context.go('/budgets'),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: SizedBox(
                        height: 164,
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

/// The app mark: a gold "M" on a slate circle.
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      color: AppColors.slate,
      shape: BoxShape.circle,
    ),
    child: const Text(
      'M',
      style: TextStyle(
        fontFamily: 'Archivo',
        fontWeight: FontWeight.w600,
        fontSize: 18,
        height: 1,
        color: AppColors.gold,
      ),
    ),
  );
}

/// A soft round well for a header icon button, on the canvas.
class _Round extends StatelessWidget {
  const _Round({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        shape: BoxShape.circle,
        border: Border.all(color: cs.outlineVariant),
      ),
      child: IconTheme.merge(
        data: IconThemeData(color: cs.onSurface, size: 20),
        child: child,
      ),
    );
  }
}

/// The dark slate card with today's safe-to-spend figure, the days left in
/// a gold pill, and a soft gold light in the far corner.
class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.label,
    required this.pill,
    required this.millimes,
    this.footnote,
  });

  final String label;
  final String pill;
  final int millimes;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            dark ? AppColors.darkSlate : AppColors.slate,
            AppColors.slateDeep,
          ],
        ),
        border: dark ? Border.all(color: AppColors.darkRule) : null,
        boxShadow: [
          BoxShadow(
            color: AppColors.slateDeep.withValues(alpha: dark ? 0.4 : 0.12),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decoration only: a gold ring and dot in the bottom end corner.
          PositionedDirectional(
            end: -44,
            bottom: -64,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.9),
                  width: 10,
                ),
              ),
            ),
          ),
          const PositionedDirectional(
            end: 86,
            bottom: 22,
            child: SizedBox.square(
              dimension: 12,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.gold,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg + 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: text.bodyMedium?.copyWith(
                          color: AppColors.onSlateMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(child: _Pill(pill)),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                BigAmount(
                  millimes,
                  color: AppColors.onSlate,
                  softColor: AppColors.onSlateMuted,
                  negativeColor: AppColors.darkError,
                ),
                if (footnote != null) ...[
                  const SizedBox(height: AppSpacing.xs + 2),
                  Text(
                    footnote!,
                    style: text.bodySmall?.copyWith(
                      color: AppColors.onSlateMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.gold,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: text.labelSmall?.copyWith(
          color: AppColors.onGold,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// A quick action: a soft tile with a round ink badge and a label.
class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        child: Material(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.md + 2,
              ),
              child: Column(
                children: [
                  IconBadge(icon, color: cs.primary, onColor: cs.onPrimary),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A soft coloured tile (month card, cash) that opens its screen.
class _Tile extends StatelessWidget {
  const _Tile({required this.color, required this.onTap, required this.child});

  final Color color;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadius.circular(AppRadius.lg),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md + 4),
        child: child,
      ),
    ),
  );
}
