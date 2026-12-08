import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// The app's four tabs in one floating pill, two on each side of a raised
/// violet add button. The bar sits on the sheet colour, so it reads as part
/// of every tab's white sheet.
class PillNavShell extends StatelessWidget {
  const PillNavShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  /// How far the add button rises above the pill.
  static const _raise = 20.0;
  static const _pillHeight = 68.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final dark = cs.brightness == Brightness.dark;
    final tabs = [
      (
        Icons.account_balance_wallet_outlined,
        Icons.account_balance_wallet_rounded,
        l.navHome,
      ),
      (Icons.receipt_long_outlined, Icons.receipt_long_rounded, l.transactions),
      (Icons.donut_large_outlined, Icons.donut_large_rounded, l.budgets),
      (Icons.grid_view_outlined, Icons.grid_view_rounded, l.navMore),
    ];
    Widget tab(int i) => Expanded(
      child: _Tab(
        icon: tabs[i].$1,
        selectedIcon: tabs[i].$2,
        label: tabs[i].$3,
        selected: shell.currentIndex == i,
        onTap: () => shell.goBranch(
          i,
          // Tapping the open tab goes back to its root.
          initialLocation: i == shell.currentIndex,
        ),
      ),
    );
    return Scaffold(
      body: shell,
      bottomNavigationBar: ColoredBox(
        color: cs.surface,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            // Tall enough to hold the raised button, so all of it is tappable.
            child: SizedBox(
              height: _pillHeight + _raise,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Container(
                    height: _pillHeight,
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    decoration: BoxDecoration(
                      color: dark ? AppColors.darkSunken : cs.surface,
                      borderRadius: BorderRadius.circular(_pillHeight / 2),
                      border: Border.all(color: cs.outlineVariant),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.violetDeep.withValues(
                            alpha: dark ? 0.3 : 0.08,
                          ),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        tab(0),
                        tab(1),
                        const SizedBox(width: _AddButton.size + AppSpacing.sm),
                        tab(2),
                        tab(3),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 0,
                    child: _AddButton(
                      tooltip: l.addTransaction,
                      onTap: () => context.push('/transactions/new'),
                    ),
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

/// The raised violet square in the middle of the nav: add a transaction.
class _AddButton extends StatelessWidget {
  const _AddButton({required this.tooltip, required this.onTap});

  static const size = 60.0;
  static const _radius = 18.0;

  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_radius + 4),
          // A ring of sheet colour lifts the button off the pill.
          border: Border.all(color: cs.surface, width: 4),
          boxShadow: [
            BoxShadow(
              color: AppColors.violetDeep.withValues(alpha: 0.25),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: cs.primary,
          borderRadius: BorderRadius.circular(_radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Icon(Icons.add_rounded, size: 30, color: cs.onPrimary),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // The open tab: a lavender pill behind a violet icon.
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              width: 52,
              height: 30,
              decoration: BoxDecoration(
                color: selected ? cs.primaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                selected ? selectedIcon : icon,
                size: 20,
                color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 3),
            // Long labels ("Transactions") shrink a little rather than cut.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: text.labelSmall?.copyWith(
                    fontSize: 11,
                    color: selected
                        ? cs.onPrimaryContainer
                        : cs.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
