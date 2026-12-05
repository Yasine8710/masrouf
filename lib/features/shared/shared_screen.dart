import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/icon_well.dart';
import '../../core/widgets/sheet.dart';

import '../../core/ids.dart';
import '../../core/money.dart';
import '../../core/theme/app_spacing.dart';
import '../../l10n/generated/app_localizations.dart';
import 'shared.dart';

/// Shared budgets. Tap one to see its expenses and who owes whom.
class SharedScreen extends ConsumerWidget {
  const SharedScreen({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<(String, List<String>)>(
      context: context,
      builder: (_) => const _BudgetDialog(),
    );
    if (result == null) return; // cancelled
    await ref
        .read(sharedProvider.notifier)
        .save(SharedBudget(id: newId(), name: result.$1, members: result.$2));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final budgets = ref.watch(sharedProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(l.sharedBudgets)),
      floatingActionButton: FloatingActionButton(
        tooltip: l.addSharedBudget,
        onPressed: () => _add(context, ref),
        child: const Icon(Icons.add),
      ),
      body: Sheet(
        child: budgets.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(l.noSharedBudgets, textAlign: TextAlign.center),
                ),
              )
            : ListView(
                children: [
                  for (final b in budgets)
                    ListTile(
                      leading: const IconWell(Icons.group_outlined),
                      title: Text(b.name),
                      subtitle: Text(b.members.join(', ')),
                      onTap: () => context.push('/shared/${b.id}'),
                    ),
                ],
              ),
      ),
    );
  }
}

/// One shared budget: who owes whom, then its expenses.
class SharedBudgetScreen extends ConsumerWidget {
  const SharedBudgetScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final store = ref.read(sharedProvider.notifier);
    final b = ref
        .watch(sharedProvider)
        .value
        ?.where((x) => x.id == id)
        .firstOrNull;
    if (b == null) return Scaffold(appBar: AppBar());
    final transfers = settleUp(balances(b));
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(b.name),
        actions: [
          IconButton(
            tooltip: l.delete,
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              context.pop();
              store.delete(id);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: l.addSharedExpense,
        onPressed: () async {
          final e = await showDialog<SharedExpense>(
            context: context,
            builder: (_) => _ExpenseDialog(b.members),
          );
          if (e == null) return;
          await store.save(
            SharedBudget(
              id: b.id,
              name: b.name,
              members: b.members,
              expenses: [e, ...b.expenses],
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: Sheet(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 88), // clear of the FAB
          children: [
            ListTile(title: Text(l.whoOwesWhom, style: text.titleMedium)),
            if (transfers.isEmpty) ListTile(title: Text(l.allSettled)),
            for (final t in transfers)
              ListTile(
                leading: const Icon(Icons.arrow_forward),
                title: Text(
                  l.owesTo(t.from, t.to, formatAmount(t.millimes, lang)),
                ),
              ),
            const Divider(),
            for (final e in b.expenses)
              ListTile(
                title: Text(e.note.isEmpty ? l.amount : e.note),
                subtitle: Text('${l.paidBy}: ${e.paidBy}'),
                trailing: Text(formatAmount(e.millimes, lang)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Asks for a name and the members (comma-separated).
class _BudgetDialog extends StatefulWidget {
  const _BudgetDialog();

  @override
  State<_BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<_BudgetDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _members = TextEditingController();

  List<String> get _list => {
    for (final m in _members.text.split(','))
      if (m.trim().isNotEmpty) m.trim(),
  }.toList();

  @override
  void dispose() {
    _name.dispose();
    _members.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.addSharedBudget),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              autofocus: true,
              decoration: InputDecoration(labelText: l.envelopeName),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? l.envelopeNameRequired : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _members,
              decoration: InputDecoration(labelText: l.sharedMembers),
              keyboardType: TextInputType.emailAddress,
              validator: (_) =>
                  _list.length < 2 ? l.sharedMembersRequired : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            Navigator.of(context).pop((_name.text.trim(), _list));
          },
          child: Text(l.save),
        ),
      ],
    );
  }
}

/// Asks what, how much, who paid and who shares it (equal split).
class _ExpenseDialog extends StatefulWidget {
  const _ExpenseDialog(this.members);

  final List<String> members;

  @override
  State<_ExpenseDialog> createState() => _ExpenseDialogState();
}

class _ExpenseDialogState extends State<_ExpenseDialog> {
  final _form = GlobalKey<FormState>();
  final _note = TextEditingController();
  final _amount = TextEditingController();
  late String _paidBy = widget.members.first;
  late final _between = {...widget.members};

  @override
  void dispose() {
    _note.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate() || _between.isEmpty) return;
    final between = [
      for (final m in widget.members)
        if (_between.contains(m)) m,
    ];
    Navigator.of(context).pop(
      SharedExpense(
        id: newId(),
        note: _note.text.trim(),
        paidBy: _paidBy,
        shares: splitEqually(parseMillimes(_amount.text)!, between),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.addSharedExpense),
      content: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _note,
                autofocus: true,
                decoration: InputDecoration(labelText: l.note),
                textCapitalization: TextCapitalization.sentences,
              ),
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
              DropdownButtonFormField<String>(
                initialValue: _paidBy,
                decoration: InputDecoration(labelText: l.paidBy),
                items: [
                  for (final m in widget.members)
                    DropdownMenuItem(value: m, child: Text(m)),
                ],
                onChanged: (m) => setState(() => _paidBy = m!),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(l.splitBetween),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final m in widget.members)
                    FilterChip(
                      label: Text(m),
                      selected: _between.contains(m),
                      onSelected: (on) => setState(
                        () => on ? _between.add(m) : _between.remove(m),
                      ),
                    ),
                ],
              ),
            ],
          ),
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
