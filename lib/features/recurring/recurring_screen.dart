import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/icon_well.dart';
import '../../core/widgets/sheet.dart';

import '../../core/ids.dart';
import '../../core/money.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/amount_text.dart';
import '../../l10n/generated/app_localizations.dart';
import '../reminders/reminders.dart';
import '../transactions/categories.dart';
import '../transactions/transactions_store.dart';
import 'recurring.dart';
import 'recurring_store.dart';

/// This month's recurring incomes and bills, by day; one tap confirms one.
class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final now = DateTime.now();
    final month = DateTime(now.year, now.month);
    final all = ref.watch(recurringProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.recurring)),
      floatingActionButton: FloatingActionButton(
        tooltip: l.addRecurring,
        onPressed: () => context.push('/recurring/new'),
        child: const Icon(Icons.add),
      ),
      body: Sheet(
        child: all.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (list) {
            final suggestions = suggestRecurring(
              ref.watch(transactionsProvider).value ?? const [],
              list,
              now,
            );
            if (list.isEmpty && suggestions.isEmpty) {
              return Center(child: Text(l.noRecurring));
            }
            return ListView(
              padding: const EdgeInsets.only(bottom: 88), // clear of the FAB
              children: [
                if (list.isNotEmpty)
                  ListTile(
                    title: Text(l.upcomingBills),
                    trailing: AmountText(
                      upcomingBillsMillimes(list, month),
                      kind: AmountKind.expense,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                if (list.isNotEmpty) const Divider(height: AppSpacing.sm),
                for (final r in list)
                  ListTile(
                    leading: IconWell(
                      categoryIcon(r.category),
                      tint: AppTints.forKey(context, r.category),
                    ),
                    title: Text(categoryLabel(l, r.category)),
                    subtitle: Text(
                      [
                        l.recurringDay(r.dueIn(month).day),
                        if (r.note.isNotEmpty) r.note,
                      ].join(' · '),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AmountText(
                          r.millimes,
                          kind: r.isIncome
                              ? AmountKind.income
                              : AmountKind.expense,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        r.isDoneIn(month)
                            ? Icon(Icons.check, semanticLabel: l.confirmed)
                            : TextButton(
                                onPressed: () => ref
                                    .read(recurringProvider.notifier)
                                    .confirm(r.id, month),
                                child: Text(l.confirm),
                              ),
                      ],
                    ),
                  ),
                if (suggestions.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.lg,
                      0,
                    ),
                    child: Text(
                      l.suggestedRecurring,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  for (final s in suggestions)
                    ListTile(
                      leading: IconWell(
                        categoryIcon(s.category),
                        tint: AppTints.forKey(context, s.category),
                      ),
                      title: Text(categoryLabel(l, s.category)),
                      subtitle: Text(
                        [
                          l.recurringDay(s.day),
                          formatAmount(
                            s.millimes,
                            Localizations.localeOf(context).languageCode,
                          ),
                          if (s.note.isNotEmpty) s.note,
                        ].join(' · '),
                      ),
                      trailing: TextButton(
                        onPressed: () => ref
                            .read(recurringProvider.notifier)
                            .save(
                              Recurring(
                                id: newId(),
                                isIncome: false,
                                millimes: s.millimes,
                                category: s.category,
                                day: s.day,
                                note: s.note,
                              ),
                            ),
                        child: Text(l.makeRecurring),
                      ),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
