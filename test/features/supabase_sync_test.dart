import 'package:flutter_test/flutter_test.dart';
import 'package:masrouf/core/local_db.dart';
import 'package:masrouf/features/sync/supabase_sync.dart';

void main() {
  const ids = {'food': 'cat-food', 'rent': 'cat-rent'};
  final today = DateTime(2026, 12, 5);
  PendingChange change(String kind, String id, [Map<String, Object?>? d]) =>
      PendingChange(kind, id, d, 1);

  test('transaction upserts by id with category id, date, trimmed note', () {
    final ops = syncOps(
      [
        change('transactions', 't1', {
          'id': 't1',
          'isIncome': false,
          'millimes': 12500,
          'category': 'food',
          'date': '2026-12-04',
          'note': '  ${'x' * 600}  ',
          'envelope': 'e1',
        }),
      ],
      ids,
      today,
    );
    final op = ops.single;
    expect(op.table, 'transactions');
    expect(op.onConflict, 'id');
    expect(op.row, {
      'id': 't1',
      'type': 'expense',
      'amount_millimes': 12500,
      'category_id': 'cat-food',
      'note': 'x' * 500,
      'occurred_on': '2026-12-04',
      'envelope_id': 'e1',
    });
  });

  test('deletes match the id; empty note is null; unknown category null', () {
    final ops = syncOps(
      [
        change('transactions', 'gone'),
        change('transactions', 't2', {
          'isIncome': true,
          'millimes': 1,
          'category': 'mystery',
          'date': '2026-12-01',
          'note': '',
        }),
      ],
      ids,
      today,
    );
    expect(ops[0].row, isNull);
    expect(ops[0].match, {'id': 'gone'});
    expect(ops[1].row!['type'], 'income');
    expect(ops[1].row!['note'], isNull);
    expect(ops[1].row!['category_id'], isNull);
  });

  test('recurring first; next due is the month after the last confirmed', () {
    final ops = syncOps(
      [
        change('transactions', 't', {
          'isIncome': false,
          'millimes': 1,
          'category': 'rent',
          'date': '2026-12-01',
        }),
        change('recurring', 'r1', {
          'isIncome': false,
          'millimes': 300000,
          'category': 'rent',
          'day': 31,
          'done': [202612, 202611],
        }),
        change('recurring', 'r2', {
          'isIncome': true,
          'millimes': 900000,
          'category': 'salary',
          'day': 25,
          'done': <int>[],
        }),
      ],
      ids,
      today,
    );
    expect(ops.map((o) => o.table), ['recurring', 'recurring', 'transactions']);
    expect(ops[0].row, containsPair('start_on', '2026-11-30'));
    expect(ops[0].row, containsPair('next_due_on', '2027-01-31'));
    expect(ops[0].row, containsPair('frequency', 'monthly'));
    expect(ops[1].row, containsPair('start_on', '2026-12-25'));
    expect(ops[1].row, containsPair('next_due_on', '2026-12-25'));
  });

  test('budgets key by month and category; envelopes go first', () {
    final ops = syncOps(
      [
        change('budgets', '2026-12-01|food', {
          'month': '2026-12-01',
          'category': 'food',
          'millimes': 200000,
        }),
        change('budgets', '2026-12-01|rent'),
        change('budgets', '2026-12-01|mystery', {'millimes': 5}),
        change('envelopes', 'e1', {'name': 'Cash', 'millimes': 1}),
      ],
      ids,
      today,
    );
    expect(ops, hasLength(3));
    expect(ops.first.table, 'envelopes');
    expect(ops.first.row, {'id': 'e1', 'name': 'Cash', 'millimes': 1});
    ops.removeAt(0);
    expect(ops[0].row, {
      'category_id': 'cat-food',
      'month': '2026-12-01',
      'limit_millimes': 200000,
    });
    expect(ops[0].onConflict, 'user_id,category_id,month');
    expect(ops[1].match, {'category_id': 'cat-rent', 'month': '2026-12-01'});
  });

  test('income never carries an envelope; long names are cut to 40', () {
    final ops = syncOps(
      [
        change('transactions', 't', {
          'isIncome': true,
          'millimes': 5,
          'category': 'salary',
          'date': '2026-12-01',
          'envelope': 'e1',
        }),
        change('envelopes', 'e2', {'name': '  ${'n' * 50} ', 'millimes': 0}),
      ],
      ids,
      today,
    );
    expect(ops[0].row!['name'], 'n' * 40);
    expect(ops[1].row!['envelope_id'], isNull);
  });

  test('pull brings envelopes and the envelope of each expense back', () {
    final entries = localEntries(
      transactions: [
        {
          'id': 't',
          'type': 'expense',
          'amount_millimes': 3000,
          'category_id': 'cat-food',
          'occurred_on': '2026-12-02',
          'note': null,
          'envelope_id': 'e1',
        },
      ],
      recurring: const [],
      budgets: const [],
      envelopes: [
        {'id': 'e1', 'name': 'Cash', 'millimes': 60000},
      ],
      categoryKeys: const {'cat-food': 'food'},
    );
    expect(entries.map((e) => e.kind), ['transactions', 'envelopes']);
    expect(entries.first.data!['envelope'], 'e1');
    expect(entries.first.data!['category'], 'food');
    expect(entries.last.data, {'id': 'e1', 'name': 'Cash', 'millimes': 60000});
  });
}
