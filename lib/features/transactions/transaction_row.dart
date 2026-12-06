import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/amount_text.dart';
import '../../core/widgets/icon_well.dart';
import '../../l10n/generated/app_localizations.dart';
import 'categories.dart';
import 'transaction.dart';

/// One transaction in a list: the category's tinted icon well, the note
/// (or category) over the category, the amount. Tap to edit.
class TransactionRow extends StatelessWidget {
  const TransactionRow(this.t, {super.key});

  final Transaction t;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cat = categoryLabel(l, t.category);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      minVerticalPadding: AppSpacing.md,
      leading: IconWell(
        categoryIcon(t.category),
        tint: AppTints.forKey(context, t.category),
      ),
      title: Text(
        t.note.isEmpty ? cat : t.note,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: t.note.isEmpty ? null : Text(cat),
      trailing: AmountText(
        t.millimes,
        kind: t.isIncome ? AmountKind.income : AmountKind.expense,
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
      onTap: () => context.push('/transactions/${t.id}'),
    );
  }
}
