import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ids.dart';
import '../../core/money.dart';
import '../../core/theme/app_spacing.dart';
import '../../l10n/generated/app_localizations.dart';
import '../envelopes/envelopes_store.dart';
import '../sms/sms_parser.dart';
import 'categories.dart';
import 'transaction.dart';
import 'transactions_store.dart';

/// Add a transaction, or edit/delete the one with [id].
class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({super.key, this.id, this.note, this.prefill});

  final String? id;

  /// Prefills the note of a new transaction (text shared to the app).
  final String? note;

  /// Prefills a new transaction read from a scanned receipt.
  final ParsedSms? prefill;

  @override
  ConsumerState<TransactionFormScreen> createState() => _FormState();
}

class _FormState extends ConsumerState<TransactionFormScreen> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  bool _isIncome = false;
  String? _category;
  String? _envelope; // cash envelope id, null = card or bank
  late DateTime _date;
  Transaction? _editing;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _date = DateTime(now.year, now.month, now.day);
    final list = ref.read(transactionsProvider).value ?? const [];
    for (final t in list) {
      if (t.id == widget.id) _editing = t;
    }
    _note.text = widget.note ?? '';
    final sms =
        widget.prefill ?? (widget.note == null ? null : parseSms(widget.note!));
    if (sms != null) {
      _isIncome = sms.isIncome;
      _amount.text = _amountText(sms.millimes);
      _date = sms.date ?? _date;
      _note.text = sms.merchant ?? _note.text;
    }
    final t = _editing;
    if (t != null) {
      _isIncome = t.isIncome;
      _category = t.category;
      _envelope = t.envelope;
      _date = t.date;
      _amount.text = _amountText(t.millimes);
      _note.text = t.note;
    }
  }

  static String _amountText(int millimes) =>
      (millimes / 1000).toString().replaceFirst(RegExp(r'\.0$'), '');

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  List<String> get _categories =>
      _isIncome ? incomeCategories : expenseCategories;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await ref
        .read(transactionsProvider.notifier)
        .save(
          Transaction(
            id: _editing?.id ?? newId(),
            isIncome: _isIncome,
            millimes: parseMillimes(_amount.text)!,
            category: _category!,
            date: _date,
            note: _note.text.trim(),
            envelope: _isIncome ? null : _envelope,
          ),
        );
    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final store = ref.read(transactionsProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final removed = await store.delete(_editing!.id);
    if (!mounted || removed == null) return;
    context.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l.transactionDeleted),
        action: SnackBarAction(
          label: l.undo,
          onPressed: () => store.save(removed),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).toString();
    final envelopes = ref.watch(envelopesProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(
        title: Text(_editing == null ? l.addTransaction : l.editTransaction),
        actions: [
          if (_editing != null)
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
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
                  DropdownMenuItem(value: c, child: Text(categoryLabel(l, c))),
              ],
              onChanged: (c) => setState(() => _category = c),
              validator: (c) => c == null ? l.categoryRequired : null,
            ),
            if (!_isIncome && envelopes.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              DropdownButtonFormField<String?>(
                initialValue: envelopes.any((e) => e.id == _envelope)
                    ? _envelope
                    : null,
                decoration: InputDecoration(labelText: l.paidFrom),
                items: [
                  DropdownMenuItem(child: Text(l.paidByCard)),
                  for (final e in envelopes)
                    DropdownMenuItem(value: e.id, child: Text(e.name)),
                ],
                onChanged: (e) => setState(() => _envelope = e),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: Text(l.date),
              subtitle: Text(DateFormat.yMMMEd(lang).format(_date)),
              onTap: _pickDate,
            ),
            const SizedBox(height: AppSpacing.sm),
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
    );
  }
}
