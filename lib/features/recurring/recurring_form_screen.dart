import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/sheet.dart';

import '../../core/ids.dart';
import '../../core/money.dart';
import '../../core/theme/app_spacing.dart';
import '../../l10n/generated/app_localizations.dart';
import '../transactions/categories.dart';
import 'recurring.dart';
import 'recurring_store.dart';

/// Adds a monthly income or bill.
class RecurringFormScreen extends ConsumerStatefulWidget {
  const RecurringFormScreen({super.key});

  @override
  ConsumerState<RecurringFormScreen> createState() => _FormState();
}

class _FormState extends ConsumerState<RecurringFormScreen> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  bool _isIncome = false;
  String? _category;
  int _day = DateTime.now().day;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  List<String> get _categories =>
      _isIncome ? incomeCategories : expenseCategories;

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await ref
        .read(recurringProvider.notifier)
        .save(
          Recurring(
            id: newId(),
            isIncome: _isIncome,
            millimes: parseMillimes(_amount.text)!,
            category: _category!,
            day: _day,
            note: _note.text.trim(),
          ),
        );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.addRecurring)),
      body: Sheet(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(l.expense)),
                  ButtonSegment(value: true, label: Text(l.income)),
                ],
                selected: {_isIncome},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() {
                  _isIncome = s.first;
                  if (!_categories.contains(_category)) _category = null;
                }),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _amount,
                decoration: InputDecoration(
                  labelText: l.amount,
                  suffixText: appCurrency,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) =>
                    (parseMillimes(v ?? '') ?? 0) > 0 ? null : l.amountInvalid,
              ),
              const SizedBox(height: AppSpacing.lg),
              DropdownButtonFormField<String>(
                // Key resets the field when the list switches with the type.
                key: ValueKey(_isIncome),
                initialValue: _category,
                decoration: InputDecoration(labelText: l.category),
                items: [
                  for (final c in _categories)
                    DropdownMenuItem(
                      value: c,
                      child: Text(categoryLabel(l, c)),
                    ),
                ],
                onChanged: (c) => setState(() => _category = c),
                validator: (c) => c == null ? l.categoryRequired : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              DropdownButtonFormField<int>(
                initialValue: _day,
                decoration: InputDecoration(labelText: l.dayOfMonth),
                items: [
                  for (var d = 1; d <= 31; d++)
                    DropdownMenuItem(value: d, child: Text('$d')),
                ],
                onChanged: (d) => setState(() => _day = d!),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _note,
                decoration: InputDecoration(labelText: l.note),
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton(onPressed: _save, child: Text(l.save)),
            ],
          ),
        ),
      ),
    );
  }
}
