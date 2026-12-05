import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/ids.dart';
import '../../core/money.dart';
import '../../core/widgets/sheet.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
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
  String _amount = ''; // what the keypad typed, e.g. "8,5"
  bool _showErrors = false;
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
      _amount = _amountText(sms.millimes);
      _date = sms.date ?? _date;
      _note.text = sms.merchant ?? _note.text;
    }
    final t = _editing;
    if (t != null) {
      _isIncome = t.isIncome;
      _category = t.category;
      _envelope = t.envelope;
      _date = t.date;
      _amount = _amountText(t.millimes);
      _note.text = t.note;
    }
  }

  static String _amountText(int millimes) => (millimes / 1000)
      .toString()
      .replaceFirst(RegExp(r'\.0$'), '')
      .replaceFirst('.', ',');

  /// "8," is a number being typed: read it as "8".
  int get _millimes =>
      parseMillimes(_amount.replaceFirst(RegExp(r',$'), '')) ?? 0;

  void _key(String k) => setState(() {
    if (k == '<') {
      if (_amount.isNotEmpty) {
        _amount = _amount.substring(0, _amount.length - 1);
      }
      return;
    }
    final comma = _amount.indexOf(',');
    if (k == ',') {
      if (comma < 0) _amount = _amount.isEmpty ? '0,' : '$_amount,';
      return;
    }
    if (comma >= 0 && _amount.length - comma > 3) return; // millimes: 3 max
    if (comma < 0 && _amount.replaceFirst(RegExp('^0'), '').length >= 6) {
      return;
    }
    _amount = _amount == '0' ? k : '$_amount$k';
  });

  @override
  void dispose() {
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
    if (_millimes <= 0 || _category == null) {
      setState(() => _showErrors = true);
      return;
    }
    await ref
        .read(transactionsProvider.notifier)
        .save(
          Transaction(
            id: _editing?.id ?? newId(),
            isIncome: _isIncome,
            millimes: _millimes,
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
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final text = theme.textTheme;
    final envelopes = ref.watch(envelopesProvider).value ?? const [];
    final amountError = _showErrors && _millimes <= 0;
    final categoryError = _showErrors && _category == null;
    final today = DateUtils.dateOnly(DateTime.now());

    final whole = _amount.isEmpty ? '0' : _amount.split(',').first;
    final decimals = _amount.contains(',') ? _amount.split(',').last : '';

    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: Text(_editing == null ? l.addTransaction : l.editTransaction),
        actions: [
          if (_editing != null)
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _delete,
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false, // the sheet runs to the bottom edge
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Column(
                children: [
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(value: false, label: Text(l.expense)),
                      ButtonSegment(value: true, label: Text(l.income)),
                    ],
                    selected: {_isIncome},
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      foregroundColor: AppColors.onPlumMuted,
                      selectedForegroundColor: AppColors.plum,
                      selectedBackgroundColor: AppColors.onPlum,
                      side: BorderSide(
                        color: AppColors.onPlum.withValues(alpha: 0.2),
                      ),
                    ),
                    onSelectionChanged: (s) => setState(() {
                      _isIncome = s.first;
                      if (!_categories.contains(_category)) _category = null;
                    }),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // The amount, typed by the keypad below. Digits stay LTR.
                  Semantics(
                    label: l.amount,
                    value:
                        '$_amount ${currencyLabel(Localizations.localeOf(context).languageCode)}',
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              decimals.isEmpty && !_amount.contains(',')
                                  ? whole
                                  : '$whole,$decimals',
                              style: AppTypography.figure(
                                72,
                                _amount.isEmpty
                                    ? AppColors.onPlumMuted
                                    : AppColors.onPlum,
                              ),
                            ),
                            Text(
                              ' ${currencyLabel(Localizations.localeOf(context).languageCode)}',
                              style: AppTypography.figure(
                                30,
                                AppColors.onPlumMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (amountError)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Text(
                        l.amountInvalid,
                        textAlign: TextAlign.center,
                        style: text.bodySmall?.copyWith(
                          color: const Color(0xFFFFB4AB),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Sheet(
                child: Column(
                  children: [
                    Expanded(
                      // Short content: a plain scroll view builds all of it.
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: AppSpacing.lg),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: [
                                ActionChip(
                                  avatar: const Icon(
                                    Icons.event_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    _date == today
                                        ? l.today
                                        : DateFormat.MMMEd(lang).format(_date),
                                  ),
                                  tooltip: l.date,
                                  onPressed: _pickDate,
                                ),
                                if (!_isIncome && envelopes.isNotEmpty)
                                  PopupMenuButton<String?>(
                                    tooltip: l.paidFrom,
                                    initialValue: _envelope,
                                    onSelected: (e) =>
                                        setState(() => _envelope = e),
                                    itemBuilder: (_) => [
                                      PopupMenuItem(child: Text(l.paidByCard)),
                                      for (final e in envelopes)
                                        PopupMenuItem(
                                          value: e.id,
                                          child: Text(e.name),
                                        ),
                                    ],
                                    child: Chip(
                                      avatar: const Icon(
                                        Icons.payments_rounded,
                                        size: 18,
                                      ),
                                      label: Text(
                                        envelopes
                                                .where((e) => e.id == _envelope)
                                                .firstOrNull
                                                ?.name ??
                                            l.paidByCard,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            TextField(
                              controller: _note,
                              textAlign: TextAlign.center,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: InputDecoration(
                                hintText: l.note,
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              l.category,
                              style: text.labelMedium?.copyWith(
                                color: categoryError
                                    ? cs.error
                                    : cs.onSurfaceVariant,
                              ),
                            ),
                            if (categoryError)
                              Text(
                                l.categoryRequired,
                                style: text.bodySmall?.copyWith(
                                  color: cs.error,
                                ),
                              ),
                            const SizedBox(height: AppSpacing.sm),
                            // One row that scrolls sideways: the keypad keeps
                            // its room on small phones.
                            SizedBox(
                              height: 84,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  for (final c in _categories)
                                    SizedBox(
                                      width: 78,
                                      child: _CategoryCell(
                                        icon: categoryIcon(c),
                                        label: categoryLabel(l, c),
                                        selected: c == _category,
                                        onTap: () =>
                                            setState(() => _category = c),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _Keypad(onKey: _key, deleteLabel: l.delete),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.xs,
                        AppSpacing.lg,
                        AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
                      ),
                      child: FilledButton(
                        onPressed: _save,
                        child: Text(l.save),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCell extends StatelessWidget {
  const _CategoryCell({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: selected ? cs.onSurface : cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(
                icon,
                size: 22,
                color: selected ? cs.surface : cs.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.xs + 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(
                color: selected ? cs.onSurface : cs.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w600 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 3x4 number pad: digits, the decimal comma and delete. Kept LTR in Arabic,
/// like every phone keypad.
class _Keypad extends StatelessWidget {
  const _Keypad({required this.onKey, required this.deleteLabel});

  final ValueChanged<String> onKey;
  final String deleteLabel;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.figure(
      28,
      Theme.of(context).colorScheme.onSurface,
    ).copyWith(fontFamily: 'Archivo', fontWeight: FontWeight.w500);
    Widget key(String k) => Expanded(
      child: SizedBox(
        height: 56,
        child: InkWell(
          key: Key('key-$k'),
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => onKey(k),
          child: Center(
            child: k == '<'
                ? Icon(Icons.backspace_outlined, semanticLabel: deleteLabel)
                : Text(k, style: style),
          ),
        ),
      ),
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: Column(
          children: [
            for (final row in const [
              ['1', '2', '3'],
              ['4', '5', '6'],
              ['7', '8', '9'],
              [',', '0', '<'],
            ])
              Row(children: [for (final k in row) key(k)]),
          ],
        ),
      ),
    );
  }
}
