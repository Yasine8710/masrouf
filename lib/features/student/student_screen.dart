import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/sheet.dart';

import '../../core/money.dart';
import '../../core/theme/app_spacing.dart';
import '../../l10n/generated/app_localizations.dart';
import '../budgets/budgets_store.dart';
import '../recurring/recurring_store.dart';
import 'student.dart';

/// Sets up a month around a scholarship or allowance paid on a fixed day.
class StudentScreen extends ConsumerStatefulWidget {
  const StudentScreen({super.key});

  @override
  ConsumerState<StudentScreen> createState() => _StudentScreenState();
}

class _StudentScreenState extends ConsumerState<StudentScreen> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  int _day = 1;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  /// Adds the allowance to recurring and replaces this month's limits for the
  /// student categories.
  Future<void> _apply() async {
    if (!_form.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final millimes = parseMillimes(_amount.text)!;
    final recurring = ref.read(recurringProvider.notifier);
    final budgets = ref.read(budgetsProvider.notifier);
    final done = (await ref.read(recurringProvider.future))
        .where((r) => r.id == allowanceId)
        .expand((r) => r.done)
        .toSet();
    await recurring.save(allowance(millimes, _day, done: done));
    for (final e in studentBudget(millimes).entries) {
      await budgets.setLimit(DateTime.now(), e.key, e.value);
    }
    messenger.showSnackBar(SnackBar(content: Text(l.studentApplied)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.studentMode)),
      body: Sheet(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              TextFormField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l.allowanceAmount),
                validator: (v) =>
                    (parseMillimes(v ?? '') ?? 0) > 0 ? null : l.amountInvalid,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<int>(
                initialValue: _day,
                decoration: InputDecoration(labelText: l.dayOfMonth),
                items: [
                  for (var d = 1; d <= 31; d++)
                    DropdownMenuItem(value: d, child: Text('$d')),
                ],
                onChanged: (d) => _day = d!,
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton(onPressed: _apply, child: Text(l.save)),
            ],
          ),
        ),
      ),
    );
  }
}
