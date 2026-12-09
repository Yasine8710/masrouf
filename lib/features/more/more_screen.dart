import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/icon_well.dart';
import '../../core/widgets/sheet.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth.dart';
import '../sync/sync.dart';

/// Everything that is not a tab: envelopes, bills, recap, student mode,
/// shared budgets, the pet, and signing out.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final tints = AppTints.of(context);
    var n = 0; // each row takes the next tint
    Widget item(IconData icon, String label, VoidCallback onTap) => ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      minVerticalPadding: AppSpacing.md,
      leading: IconWell(icon, tint: tints[n++ % tints.length]),
      title: Text(label),
      trailing: Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
      onTap: onTap,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.navMore)),
      body: Sheet(
        child: ListView(
          padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: 88),
          children: [
            item(
              Icons.payments_outlined,
              l.envelopes,
              () => context.push('/envelopes'),
            ),
            item(
              Icons.event_repeat_outlined,
              l.recurring,
              () => context.push('/recurring'),
            ),
            item(
              Icons.shopping_bag_outlined,
              l.canIAfford,
              () => context.push('/afford'),
            ),
            item(
              Icons.auto_awesome_outlined,
              l.wrapped,
              () => context.push('/wrapped'),
            ),
            item(
              Icons.school_outlined,
              l.studentMode,
              () => context.push('/student'),
            ),
            item(
              Icons.group_outlined,
              l.sharedBudgets,
              () => context.push('/shared'),
            ),
            item(Icons.pets_outlined, l.pet, () => context.push('/pet')),
            if (ref.watch(authApiProvider).enabled) ...[
              const Divider(height: AppSpacing.xl),
              item(
                Icons.logout_rounded,
                l.signOut,
                // The router sends the user to /login once signed out.
                () => signOutAndClear(ref, ref.read(authApiProvider).signOut),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
