import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/money.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/amount_text.dart';
import '../../core/widgets/icon_well.dart';
import '../../core/widgets/sheet.dart';
import '../../l10n/generated/app_localizations.dart';
import '../budgets/budgets_store.dart';
import '../envelopes/envelopes_store.dart';
import '../receipt/receipt_scan.dart';
import '../recurring/recurring_store.dart';
import '../seasons/seasons.dart';
import '../sync/sync_button.dart';
import '../transactions/categories.dart';
import '../transactions/transaction.dart';
import '../transactions/transaction_row.dart';
import '../transactions/transactions_store.dart';
import 'safe_to_spend.dart';

/// Home, most useful first. On the canvas: the purple hero card with safe to
/// spend today and the month's income and expenses. On the sheet: how much
/// of the budget is left (with today's pace), quick actions, spending by
/// category, the last six months, cash and the recap, the latest entries.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
    final limits = budgets[DateTime(today.year, today.month)] ?? const {};
    final budget = monthBudgetTotal(budgets, today);
    final daysInMonth = DateUtils.getDaysInMonth(today.year, today.month);
    final daysLeft = daysInMonth - today.day + 1;
    final season = upcomingSeason(today);
    final seasonExtra = season == null ? 0 : lastSeasonExtra(all, season);
    final cash = envelopes.fold(0, (sum, e) => sum + envelopeLeft(e, all));

    Widget section(String title, {VoidCallback? onMore}) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg + 4,
        AppSpacing.xl,
        AppSpacing.xs,
        AppSpacing.sm,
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
    Widget padded(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: child,
    );

    final header = Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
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
              Flexible(child: _Chip(l.daysLeft(daysLeft))),
              const SizedBox(width: AppSpacing.xs),
              const _Round(child: SyncButton()),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _HeroCard(
            safe: safe,
            income: income,
            spent: spent,
            footnote: bills > 0 ? l.billsDue(formatAmount(bills, lang)) : null,
          ),
        ],
      ),
    );

    final actions = Row(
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
    );

    final byCategory = spentByCategory(all, today).entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final extras = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 2,
            child: _CashTile(
              millimes: cash,
              onTap: () => context.push('/envelopes'),
            ),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            flex: 3,
            child: _RecapTile(
              title: season == null
                  ? l.wrapped
                  : '${seasonLabel(l, season.season)} · '
                        '${l.seasonIn(daysBetween(today, season.start))}',
              subtitle: season == null
                  ? '${l.spentThisMonth}: ${formatAmount(spent, lang)}'
                  : seasonExtra > 0
                  ? l.seasonSaveHint(
                      formatAmount(seasonExtra, lang),
                      formatAmount(
                        monthlySaving(seasonExtra, today, season.start),
                        lang,
                      ),
                    )
                  : null,
              icon: season == null
                  ? Icons.auto_awesome_rounded
                  : Icons.event_note_rounded,
              onTap: season == null ? () => context.push('/wrapped') : null,
            ),
          ),
        ],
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
                  padding: const EdgeInsets.only(
                    top: AppSpacing.lg,
                    bottom: 96, // clear of the add button
                  ),
                  children: [
                    padded(
                      _LeftToSpendCard(
                        spent: spent,
                        budget: budget,
                        pace: today.day / daysInMonth,
                        onTap: () => context.go('/budgets'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    padded(actions),
                    section(
                      l.spendingByCategory,
                      onMore: () => context.go('/budgets'),
                    ),
                    if (byCategory.isEmpty)
                      _Empty(l.noTransactions)
                    else
                      for (final e in byCategory.take(4))
                        padded(
                          _CategoryBar(
                            category: e.key,
                            spent: e.value,
                            limit: limits[e.key],
                            largest: byCategory.first.value,
                          ),
                        ),
                    section(l.lastSixMonths),
                    padded(_MonthBars(all: all, month: today)),
                    const SizedBox(height: AppSpacing.lg),
                    padded(extras),
                    section(
                      l.latestTransactions,
                      onMore: all.isEmpty
                          ? null
                          : () => context.go('/transactions'),
                    ),
                    if (all.isEmpty) _Empty(l.noTransactions),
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

class _Empty extends StatelessWidget {
  const _Empty(this.message);
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg + 4,
      vertical: AppSpacing.sm,
    ),
    child: Text(
      message,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}

/// The app mark: a white "M" on a accent rounded square.
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cs.primary,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        'M',
        style: TextStyle(
          fontFamily: 'Archivo',
          fontWeight: FontWeight.w600,
          fontSize: 18,
          height: 1,
          color: cs.onPrimary,
        ),
      ),
    );
  }
}

/// A small accentSoft pill (days left in the month).
class _Chip extends StatelessWidget {
  const _Chip(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: cs.onPrimaryContainer),
      ),
    );
  }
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

/// The purple hero card: safe to spend today, big; the month's income and
/// expenses side by side underneath.
class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.safe,
    required this.income,
    required this.spent,
    this.footnote,
  });

  final int safe;
  final int income;
  final int spent;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    const muted = AppColors.onHeroMuted;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg + 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: dark
              ? const [AppColors.darkHero, AppColors.darkHeroDeep]
              : const [AppColors.hero, AppColors.heroDeep],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.5 : 0.2),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.safeToSpendToday,
            style: text.bodyMedium?.copyWith(color: muted),
          ),
          const SizedBox(height: AppSpacing.xs + 2),
          BigAmount(
            safe,
            size: 44,
            color: AppColors.onHero,
            softColor: muted,
            negativeColor: const Color(0xFFFFC2CD),
          ),
          if (footnote != null) ...[
            const SizedBox(height: AppSpacing.xs + 2),
            Text(footnote!, style: text.bodySmall?.copyWith(color: muted)),
          ],
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  icon: Icons.south_west_rounded,
                  fill: AppColors.leaf,
                  on: AppColors.leafDeep,
                  label: l.income,
                  millimes: income,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _Stat(
                  icon: Icons.north_east_rounded,
                  fill: AppColors.pinkSoft,
                  on: AppColors.pinkDeep,
                  label: l.expense,
                  millimes: spent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One figure on the hero card: a small light icon tile, a label, the sum.
class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.fill,
    required this.on,
    required this.label,
    required this.millimes,
  });

  final IconData icon;
  final Color fill;
  final Color on;
  final String label;
  final int millimes;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(AppRadius.sm - 2),
          ),
          child: Icon(icon, size: 18, color: on),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelSmall?.copyWith(color: AppColors.onHeroMuted),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  formatAmount(millimes, lang),
                  textDirection: TextDirection.ltr,
                  style: AppTypography.figure(17, AppColors.onHero),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// What is left of the monthly budget, with a bar and a tick where today
/// falls in the month: spending left of the tick is on pace.
class _LeftToSpendCard extends StatelessWidget {
  const _LeftToSpendCard({
    required this.spent,
    required this.budget,
    required this.pace,
    required this.onTap,
  });

  final int spent;
  final int budget;

  /// Share of the month gone by today, 0 to 1.
  final double pace;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final dark = cs.brightness == Brightness.dark;
    final fill = dark ? AppColors.darkLeaf : AppColors.leaf;
    final bar = dark ? AppColors.darkLeafBar : AppColors.leafBar;
    final left = budget - spent;
    final level = budget == 0 ? null : budgetLevel(spent, budget);
    return Material(
      color: fill,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: budget == 0
              ? Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.leftToSpend, style: text.titleSmall),
                          const SizedBox(height: AppSpacing.xs),
                          Text(l.noBudgetSet, style: text.bodySmall),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Text(l.leftToSpend, style: text.titleSmall),
                        ),
                        AmountText(
                          left,
                          style: AppTypography.figure(22, cs.onSurface),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PaceBar(
                      value: (spent / budget).clamp(0, 1).toDouble(),
                      pace: pace,
                      color: switch (level) {
                        BudgetLevel.over => cs.error,
                        BudgetLevel.warning => MoneyColors.of(context).warning,
                        _ => bar,
                      },
                      track: dark
                          ? Colors.white.withValues(alpha: 0.16)
                          : cs.surface.withValues(alpha: 0.8),
                      tick: cs.onSurface,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '${l.budgetLimit}: ${formatAmount(budget, lang)}',
                      style: text.bodySmall,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// A thick rounded bar with a thin tick at [pace].
class _PaceBar extends StatelessWidget {
  const _PaceBar({
    required this.value,
    required this.pace,
    required this.color,
    required this.track,
    required this.tick,
  });

  final double value;
  final double pace;
  final Color color;
  final Color track;
  final Color tick;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 18,
    child: LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        return Stack(
          children: [
            Positioned.fill(
              top: 3,
              bottom: 3,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: track,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
            PositionedDirectional(
              start: 0,
              top: 3,
              bottom: 3,
              width: w * value,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
            PositionedDirectional(
              start: (w * pace - 1.5).clamp(0, w - 3).toDouble(),
              top: 0,
              bottom: 0,
              width: 3,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: tick,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

/// A quick action: a soft tile with a round accent badge and a label.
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
                vertical: AppSpacing.md,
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

/// One category this month: icon, name, a bar (against its limit if it has
/// one, else against the biggest category), the amount and what is left.
class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.category,
    required this.spent,
    required this.limit,
    required this.largest,
  });

  final String category;
  final int spent;
  final int? limit;
  final int largest;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final tint = AppTints.forKey(context, category);
    final cap = limit;
    final over = cap != null && spent > cap;
    final value = cap == null || cap == 0
        ? spent / math.max(largest, 1)
        : spent / cap;
    return InkWell(
      onTap: () => context.go('/budgets'),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            IconWell(categoryIcon(category), tint: tint),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          categoryLabel(l, category),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodyLarge,
                        ),
                      ),
                      Text(
                        formatAmount(spent, lang),
                        textDirection: TextDirection.ltr,
                        style: text.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs + 2),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: value.clamp(0, 1).toDouble(),
                      minHeight: 6,
                      color: over ? cs.error : tint.on,
                      backgroundColor: cs.surfaceContainerHighest,
                    ),
                  ),
                  if (cap != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l.envelopeLeftOf(
                        formatAmount(cap - spent, lang),
                        formatAmount(cap, lang),
                      ),
                      style: text.bodySmall?.copyWith(
                        color: over ? cs.error : cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Income (green) and expenses (pink) for the last six months, side by
/// side, with a legend. Screen readers get the figures as one label.
class _MonthBars extends StatelessWidget {
  const _MonthBars({required this.all, required this.month});

  final List<Transaction> all;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final lang = locale.languageCode;
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final dark = cs.brightness == Brightness.dark;
    final green = dark ? AppColors.darkLeafBar : AppColors.leafBar;
    final pink = dark ? AppColors.darkPink : AppColors.pink;
    final months = [
      for (var i = 5; i >= 0; i--) DateTime(month.year, month.month - i),
    ];
    final sums = [
      for (final m in months)
        inMonth(all, m).fold((0, 0), (s, t) {
          return t.isIncome
              ? (s.$1 + t.millimes, s.$2)
              : (s.$1, s.$2 + t.millimes);
        }),
    ];
    final top = sums.fold(1, (m, s) => math.max(m, math.max(s.$1, s.$2)));
    final names = [
      for (final m in months) DateFormat.MMM(locale.toString()).format(m),
    ];
    const chart = 120.0;

    Widget bar(int v, Color c) => Container(
      width: 10,
      height: math.max(chart * v / top, v > 0 ? 4 : 2),
      decoration: BoxDecoration(
        color: v > 0 ? c : cs.outlineVariant,
        borderRadius: BorderRadius.circular(5),
      ),
    );
    Widget dot(Color c, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs + 2),
        Text(label, style: text.bodySmall),
      ],
    );

    return Semantics(
      label: [
        for (var i = 0; i < months.length; i++)
          '${names[i]}: ${l.income} ${formatAmount(sums[i].$1, lang)}, '
              '${l.expense} ${formatAmount(sums[i].$2, lang)}',
      ].join('; '),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.md,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Column(
          children: [
            SizedBox(
              height: chart,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final s in sums)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        bar(s.$1, green),
                        const SizedBox(width: 4),
                        bar(s.$2, pink),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (var i = 0; i < names.length; i++)
                  SizedBox(
                    width: 40,
                    child: Text(
                      names[i],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: text.labelSmall?.copyWith(
                        color: i == names.length - 1
                            ? cs.onSurface
                            : cs.onSurfaceVariant,
                        fontWeight: i == names.length - 1
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.lg,
              children: [dot(green, l.income), dot(pink, l.expense)],
            ),
          ],
        ),
      ),
    );
  }
}

/// Cash in envelopes: a mint tile that opens the envelopes.
class _CashTile extends StatelessWidget {
  const _CashTile({required this.millimes, required this.onTap});

  final int millimes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final text = Theme.of(context).textTheme;
    final tint = AppTints.of(context)[0];
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: tint.fill,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md + 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.savings_rounded, color: tint.on),
              const SizedBox(height: AppSpacing.md),
              Text(
                l.yourCash,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall,
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  formatAmount(millimes, lang),
                  textDirection: TextDirection.ltr,
                  style: AppTypography.figure(20, cs.onSurface),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The month recap, or the coming season with what to put aside.
class _RecapTile extends StatelessWidget {
  const _RecapTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.primaryContainer,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md + 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: cs.onPrimaryContainer),
              const SizedBox(height: AppSpacing.md),
              Text(title, style: text.titleSmall),
              if (subtitle != null)
                Text(
                  subtitle!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
