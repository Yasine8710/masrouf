import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/app_spacing.dart';

/// The app's four tabs in a plain bar along the bottom, and the add button
/// floating above it at the end (bottom right, bottom left in Arabic). The
/// bar sits on the sheet colour, so it reads as part of every tab's sheet.
class PillNavShell extends StatelessWidget {
  const PillNavShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _barHeight = 64.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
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
    return Scaffold(
      body: shell,
      floatingActionButton: FloatingActionButton(
        tooltip: l.addTransaction,
        onPressed: () => context.push('/transactions/new'),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: cs.surface,
          border: Border(top: BorderSide(color: cs.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: _barHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                children: [
                  for (var i = 0; i < tabs.length; i++)
                    Expanded(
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
            // The open tab: a soft purple pill behind the icon.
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
