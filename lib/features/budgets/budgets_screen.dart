import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/icon_well.dart';
import '../../core/widgets/sheet.dart';

import '../../core/money.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../l10n/generated/app_localizations.dart';
import '../transactions/categories.dart';
import '../transactions/transactions_store.dart';
import 'budgets_store.dart';

/// One month of expense-category limits with spending progress.
class BudgetsScreen extends ConsumerStatefulWidget {
  const BudgetsScreen({super.key});

  @override
  ConsumerState<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends ConsumerState<BudgetsScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  void _shift(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  Future<void> _copy() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final copied = await ref
        .read(budgetsProvider.notifier)
        .copyPreviousMonth(_month);
    if (!copied) {
      messenger.showSnackBar(SnackBar(content: Text(l.nothingToCopy)));
    }
  }

  Future<void> _edit(String category, int? current) async {
    final l = AppLocalizations.of(context);
    final millimes = await showDialog<int>(
      context: context,
      builder: (_) => _LimitDialog(categoryLabel(l, category), current),
    );
    if (millimes == null) return; // cancelled
    await ref
        .read(budgetsProvider.notifier)
        .setLimit(_month, category, millimes);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final lang = locale.languageCode;
    final limits = ref.watch(budgetsProvider).value?[_month] ?? const {};
    final spent = spentByCategory(
      ref.watch(transactionsProvider).value ?? const [],
      _month,
    );
    final money = MoneyColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.budgets),
        actions: [
          IconButton(
            tooltip: l.copyLastMonth,
            icon: const Icon(Icons.content_copy_outlined),
            onPressed: _copy,
          ),
        ],
      ),
      body: Sheet(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 88), // clear of the add button
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: l.previousMonth,
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _shift(-1),
                ),
                Text(
                  DateFormat.yMMMM(locale.toString()).format(_month),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                IconButton(
                  tooltip: l.nextMonth,
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _shift(1),
                ),
              ],
            ),
            for (final c in expenseCategories)
              Builder(
                builder: (context) {
                  final limit = limits[c];
                  final used = spent[c] ?? 0;
                  return ListTile(
                    leading: IconWell(
                      categoryIcon(c),
                      tint: AppTints.forKey(context, c),
                    ),
                    title: Text(categoryLabel(l, c)),
                    subtitle: limit == null
                        ? Text(l.noBudget)
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: AppSpacing.xs),
                              LinearProgressIndicator(
                                value: (used / limit).clamp(0, 1).toDouble(),
                                color: switch (budgetLevel(used, limit)) {
                                  BudgetLevel.ok => null,
                                  BudgetLevel.warning => money.warning,
                                  BudgetLevel.over => scheme.error,
                                },
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                l.budgetSpentOf(
                                  formatAmount(used, lang),
                                  formatAmount(limit, lang),
                                ),
                              ),
                            ],
                          ),
                    onTap: () => _edit(c, limit),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// Asks for a limit. Pops the millimes, 0 for an empty field (remove).
class _LimitDialog extends StatefulWidget {
  const _LimitDialog(this.title, this.current);

  final String title;
  final int? current;

  @override
  State<_LimitDialog> createState() => _LimitDialogState();
}

class _LimitDialogState extends State<_LimitDialog> {
  final _form = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.current == null
        ? ''
        : (widget.current! / 1000).toString().replaceFirst(RegExp(r'\.0$'), ''),
  );

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pop(parseMillimes(_amount.text) ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _form,
        child: TextFormField(
          controller: _amount,
          autofocus: true,
          decoration: InputDecoration(
            labelText: l.budgetLimit,
            suffixText: appCurrency,
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (v) =>
              (v ?? '').trim().isEmpty || (parseMillimes(v!) ?? 0) > 0
              ? null
              : l.amountInvalid,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l.save)),
      ],
    );
  }
}
