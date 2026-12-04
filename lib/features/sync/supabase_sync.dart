import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/local_db.dart';
import '../transactions/transaction.dart' show dateOnly;
import 'sync.dart';

/// One write to the server: an upsert of [row], or a delete of the rows
/// matching [match].
typedef SyncOp = ({
  String table,
  Map<String, Object?>? row,
  String? onConflict,
  Map<String, Object>? match,
});

/// Turns local changes into server writes. [categoryIds] maps a default
/// category key ('food') to the user's category id on the server.
/// Envelopes and recurring rows go first: transactions may point at them.
List<SyncOp> syncOps(
  List<PendingChange> changes,
  Map<String, String> categoryIds,
  DateTime today,
) {
  // Envelopes and recurring rows first: transactions point at them.
  const order = ['envelopes', 'recurring', 'transactions', 'budgets'];
  final sorted = changes.where((c) => order.contains(c.kind)).toList()
    ..sort((a, b) => order.indexOf(a.kind) - order.indexOf(b.kind));
  final ops = <SyncOp>[];
  for (final c in sorted) {
    final d = c.data;
    if (c.kind == 'budgets') {
      // Local id is "2026-12-01|food"; the server keys budgets by month and
      // category instead.
      final [month, key] = c.id.split('|');
      final category = categoryIds[key];
      if (category == null) continue; // unknown category: nothing to match
      ops.add(
        d == null
            ? (
                table: 'budgets',
                row: null,
                onConflict: null,
                match: {'category_id': category, 'month': month},
              )
            : (
                table: 'budgets',
                row: {
                  'category_id': category,
                  'month': month,
                  'limit_millimes': d['millimes'],
                },
                onConflict: 'user_id,category_id,month',
                match: null,
              ),
      );
      continue;
    }
    if (d == null) {
      ops.add((
        table: c.kind,
        row: null,
        onConflict: null,
        match: {'id': c.id},
      ));
      continue;
    }
    if (c.kind == 'envelopes') {
      final name = (d['name'] as String? ?? '').trim();
      ops.add((
        table: 'envelopes',
        row: {
          'id': c.id,
          // The server allows 1 to 40 characters.
          'name': name.isEmpty
              ? '?'
              : (name.length > 40 ? name.substring(0, 40) : name),
          'millimes': d['millimes'],
        },
        onConflict: 'id',
        match: null,
      ));
      continue;
    }
    final common = {
      'id': c.id,
      'type': d['isIncome'] == true ? 'income' : 'expense',
      'amount_millimes': d['millimes'],
      'category_id': categoryIds[d['category']],
      'note': _note(d['note']),
    };
    ops.add((
      table: c.kind,
      row: c.kind == 'transactions'
          ? {
              ...common,
              'occurred_on': d['date'],
              // Only expenses are paid from an envelope (server check).
              'envelope_id': d['isIncome'] == true ? null : d['envelope'],
            }
          : {...common, ..._recurringDates(d, today)},
      onConflict: 'id',
      match: null,
    ));
  }
  return ops;
}

/// The server caps notes at 500 characters; an empty note is no note.
String? _note(Object? note) {
  final s = (note as String? ?? '').trim();
  if (s.isEmpty) return null;
  return s.length > 500 ? s.substring(0, 500) : s;
}

/// The app keeps a day of the month and the months already confirmed; the
/// server keeps the next due date. Next due = the month after the last
/// confirmed one, or this month when none is.
Map<String, Object?> _recurringDates(Map<String, Object?> d, DateTime today) {
  final day = d['day']! as int;
  final months = (d['done'] as List? ?? const []).cast<int>();
  DateTime due(int year, int month) {
    final last = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, day > last ? last : day);
  }

  final done = [...months]..sort();
  final first = done.isEmpty
      ? due(today.year, today.month)
      : due(done.first ~/ 100, done.first % 100);
  final next = done.isEmpty
      ? first
      : due(done.last ~/ 100, done.last % 100 + 1);
  return {
    'frequency': 'monthly',
    'start_on': dateOnly(first),
    'next_due_on': dateOnly(next),
  };
}

/// Turns server rows back into local entries. [categoryKeys] maps the
/// user's category id to its default key; other ids stay as they are.
List<PendingChange> localEntries({
  required List<Map<String, dynamic>> transactions,
  required List<Map<String, dynamic>> recurring,
  required List<Map<String, dynamic>> budgets,
  List<Map<String, dynamic>> envelopes = const [],
  required Map<String, String> categoryKeys,
}) {
  String? key(Object? id) => id == null ? null : categoryKeys[id] ?? '$id';
  PendingChange entry(String kind, String id, Map<String, Object?> data) =>
      PendingChange(kind, id, data, 0);
  return [
    for (final r in transactions)
      entry('transactions', r['id'] as String, {
        'id': r['id'],
        'isIncome': r['type'] == 'income',
        'millimes': r['amount_millimes'],
        'category': key(r['category_id']) ?? 'other_expense',
        'date': r['occurred_on'],
        'note': r['note'] ?? '',
        'envelope': r['envelope_id'],
      }),
    for (final r in recurring)
      entry('recurring', r['id'] as String, {
        'id': r['id'],
        'isIncome': r['type'] == 'income',
        'millimes': r['amount_millimes'],
        'category': key(r['category_id']) ?? 'other_expense',
        'day': DateTime.parse(r['start_on'] as String).day,
        'note': r['note'] ?? '',
        'done': _monthsBefore(
          DateTime.parse(r['start_on'] as String),
          DateTime.parse(r['next_due_on'] as String),
        ),
      }),
    for (final r in envelopes)
      entry('envelopes', r['id'] as String, {
        'id': r['id'],
        'name': r['name'],
        'millimes': r['millimes'],
      }),
    for (final r in budgets)
      if (key(r['category_id']) case final k?)
        entry('budgets', '${r['month']}|$k', {
          'month': r['month'],
          'category': k,
          'millimes': r['limit_millimes'],
        }),
  ];
}

/// Month keys from [start]'s month up to, not including, [next]'s month.
List<int> _monthsBefore(DateTime start, DateTime next) => [
  for (
    var m = DateTime(start.year, start.month);
    m.isBefore(DateTime(next.year, next.month));
    m = DateTime(m.year, m.month + 1)
  )
    m.year * 100 + m.month,
];

/// Sends local changes to Supabase as the signed-in user (row-level
/// security fills user_id and keeps other users' rows out of reach).
class SupabaseSync implements RemoteSync {
  SupabaseSync(this.db);

  final SupabaseClient db;

  /// Default category key -> the user's category id.
  Future<Map<String, String>> _categoryIds() async => {
    for (final r
        in await db
            .from('categories')
            .select('id, default_key')
            .not('default_key', 'is', null))
      r['default_key'] as String: r['id'] as String,
  };

  @override
  Future<List<PendingChange>> pull() async {
    final ids = await _categoryIds();
    return localEntries(
      transactions: await db.from('transactions').select(),
      recurring: await db.from('recurring').select(),
      budgets: await db.from('budgets').select(),
      envelopes: await db.from('envelopes').select(),
      categoryKeys: {for (final e in ids.entries) e.value: e.key},
    );
  }

  @override
  Future<void> push(List<PendingChange> changes) async {
    for (final op in syncOps(changes, await _categoryIds(), DateTime.now())) {
      final table = db.from(op.table);
      if (op.row != null) {
        await table.upsert(op.row!, onConflict: op.onConflict);
      } else {
        await table.delete().match(op.match!);
      }
    }
  }
}
