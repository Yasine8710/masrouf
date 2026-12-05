import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/widgets/amount_text.dart';
import '../../l10n/generated/app_localizations.dart';
import '../receipt/receipt_scan.dart';
import 'categories.dart';
import 'transaction.dart';
import 'transactions_store.dart';

/// One month of transactions, grouped by day, newest first.
class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  void _shift(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).toString();
    final all = ref.watch(transactionsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.transactions),
        actions: [
          IconButton(
            tooltip: l.scanReceipt,
            icon: const Icon(Icons.document_scanner_outlined),
            onPressed: () => scanReceipt(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: l.addTransaction,
        onPressed: () => context.push('/transactions/new'),
        child: const Icon(Icons.add),
      ),
      body: Column(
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
                DateFormat.yMMMM(lang).format(_month),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              IconButton(
                tooltip: l.nextMonth,
                icon: const Icon(Icons.chevron_right),
                onPressed: () => _shift(1),
              ),
            ],
          ),
          Expanded(
            child: all.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (list) => _DayList(inMonth(list, _month)),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayList extends StatelessWidget {
  const _DayList(this.items);

  final List<Transaction> items;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (items.isEmpty) return Center(child: Text(l.noTransactions));
    final lang = Localizations.localeOf(context).toString();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    String dayLabel(DateTime d) {
      final day = DateTime(d.year, d.month, d.day);
      if (day == today) return l.today;
      if (day == today.subtract(const Duration(days: 1))) return l.yesterday;
      return DateFormat.MMMEd(lang).format(day);
    }

    final rows = <Widget>[];
    String? header;
    for (final t in items) {
      final h = dayLabel(t.date);
      if (h != header) {
        header = h;
        rows.add(
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: Text(
              h,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        );
      }
      rows.add(
        ListTile(
          title: Text(categoryLabel(l, t.category)),
          subtitle: t.note.isEmpty ? null : Text(t.note),
          trailing: AmountText(
            t.millimes,
            kind: t.isIncome ? AmountKind.income : AmountKind.expense,
          ),
          onTap: () => context.push('/transactions/${t.id}'),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 88), // clear of the FAB
      children: rows,
    );
  }
}
