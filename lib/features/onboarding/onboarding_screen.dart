import 'package:material_ui/material_ui.dart';

import '../../core/widgets/sheet.dart';

import '../../core/money.dart';
import '../../core/theme/app_spacing.dart';
import '../../l10n/generated/app_localizations.dart';
import '../transactions/categories.dart';
import 'onboarding_data.dart';

/// First run, one page: language, currency, income, payday, starter budget.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onLanguage,
    required this.onDone,
  });

  final ValueChanged<String> onLanguage;
  final ValueChanged<OnboardingData> onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _form = GlobalKey<FormState>();
  final _income = TextEditingController();
  final _limits = {
    for (final c in expenseCategories) c: TextEditingController(),
  };
  String _currency = currencies.first;
  int _payday = 1;

  @override
  void dispose() {
    _income.dispose();
    for (final c in _limits.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// A new income replaces the suggestions, including adjusted ones.
  void _suggest(String text) {
    final suggested = starterBudget(parseMillimes(text) ?? 0);
    for (final e in _limits.entries) {
      final millimes = suggested[e.key] ?? 0;
      e.value.text = millimes == 0 ? '' : '${millimes ~/ 1000}';
    }
  }

  void _submit(String language) {
    if (!_form.currentState!.validate()) return;
    widget.onDone(
      OnboardingData(
        language: language,
        currency: _currency,
        incomeMillimes: parseMillimes(_income.text)!,
        payday: _payday,
        limits: {
          for (final e in _limits.entries)
            if ((parseMillimes(e.value.text) ?? 0) > 0)
              e.key: parseMillimes(e.value.text)!,
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    const gap = SizedBox(height: AppSpacing.md);
    const number = TextInputType.numberWithOptions(decimal: true);
    return Scaffold(
      appBar: AppBar(title: Text(l.welcome)),
      body: Sheet(
        child: Form(
          key: _form,
          // Not a ListView: off-screen fields must still be validated.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'fr', label: Text('Français')),
                    ButtonSegment(value: 'ar', label: Text('العربية')),
                    ButtonSegment(value: 'en', label: Text('English')),
                  ],
                  selected: {language},
                  onSelectionChanged: (s) => widget.onLanguage(s.first),
                ),
                gap,
                DropdownButtonFormField<String>(
                  initialValue: _currency,
                  decoration: InputDecoration(labelText: l.currency),
                  items: [
                    for (final c in currencies)
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (c) => _currency = c!,
                ),
                gap,
                TextFormField(
                  key: const Key('income'),
                  controller: _income,
                  keyboardType: number,
                  decoration: InputDecoration(labelText: l.monthlyIncome),
                  onChanged: _suggest,
                  validator: (v) => (parseMillimes(v ?? '') ?? 0) > 0
                      ? null
                      : l.amountInvalid,
                ),
                gap,
                DropdownButtonFormField<int>(
                  initialValue: _payday,
                  decoration: InputDecoration(labelText: l.payday),
                  items: [
                    for (var d = 1; d <= 31; d++)
                      DropdownMenuItem(value: d, child: Text('$d')),
                  ],
                  onChanged: (d) => _payday = d!,
                ),
                gap,
                Text(
                  l.starterBudget,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                for (final e in _limits.entries) ...[
                  gap,
                  TextFormField(
                    key: Key('limit-${e.key}'),
                    controller: e.value,
                    keyboardType: number,
                    decoration: InputDecoration(
                      labelText: categoryLabel(l, e.key),
                    ),
                    // Empty or 0 means no limit.
                    validator: (v) =>
                        (v ?? '').trim().isEmpty || parseMillimes(v!) != null
                        ? null
                        : l.amountInvalid,
                  ),
                ],
                gap,
                FilledButton(
                  onPressed: () => _submit(language),
                  child: Text(l.start),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
