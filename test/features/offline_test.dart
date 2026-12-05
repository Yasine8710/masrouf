import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:masrouf/app.dart';
import 'package:masrouf/core/ids.dart';
import 'package:masrouf/core/local_db.dart';
import 'package:masrouf/features/budgets/budgets_store.dart';
import 'package:masrouf/features/envelopes/envelopes_store.dart';
import 'package:masrouf/features/recurring/recurring.dart';
import 'package:masrouf/features/recurring/recurring_store.dart';
import 'package:masrouf/features/sync/sync.dart';
import 'package:masrouf/features/transactions/transaction.dart';
import 'package:masrouf/features/transactions/transactions_store.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

Future<LocalDb> memoryDb() =>
    LocalDb.openAt(inMemoryDatabasePath, factory: databaseFactoryFfi);

ProviderContainer containerWith(LocalDb db, {RemoteSync? remote}) {
  final c = ProviderContainer(
    overrides: [
      localDbProvider.overrideWithValue(db),
      remoteSyncProvider.overrideWithValue(remote),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

Transaction tx(String id, {int millimes = 12500}) => Transaction(
  id: id,
  isIncome: false,
  millimes: millimes,
  category: 'food',
  date: DateTime(2026, 12, 4),
  note: 'lablabi',
  envelope: 'env',
);

/// A server that keeps one row per (kind, id), like an upsert.
class FakeServer implements RemoteSync {
  final rows = <String, Map<String, Object?>>{};
  var pushes = 0;
  var down = false;

  @override
  Future<void> push(List<PendingChange> changes) async {
    if (down) throw const SocketException('offline');
    pushes++;
    for (final c in changes) {
      final key = '${c.kind}/${c.id}';
      c.data == null ? rows.remove(key) : rows[key] = c.data!;
    }
  }

  @override
  Future<List<PendingChange>> pull() async {
    if (down) throw const SocketException('offline');
    return [
      for (final e in rows.entries)
        PendingChange(
          e.key.split('/').first,
          e.key.split('/').last,
          e.value,
          0,
        ),
    ];
  }
}

void main() {
  setUpAll(sqfliteFfiInit);

  group('LocalDb', () {
    test('put, load, remove and what is pending', () async {
      final db = await memoryDb();
      await db.put('t', 'a', {'x': 1});
      await db.put('t', 'b', {'x': 2});
      await db.put('t', 'a', {'x': 3}); // edit
      await db.remove('t', 'b');
      expect(await db.load('t'), [
        {'x': 3},
      ]);
      final p = await db.pending();
      expect(p.map((c) => '${c.id} ${c.data} v${c.version}'), [
        'a {x: 3} v1',
        'b null v1', // the delete is pending too
      ]);
    });

    test('an edit made while syncing stays pending', () async {
      final db = await memoryDb();
      await db.put('t', 'a', {'x': 1});
      final read = await db.pending();
      await db.put('t', 'a', {'x': 2}); // after the read, before the reply
      await db.markSynced(read);
      expect((await db.pending()).single.data, {'x': 2});
    });

    test('synced deletes are purged', () async {
      final db = await memoryDb();
      await db.put('t', 'a', {'x': 1});
      await db.remove('t', 'a');
      await db.markSynced(await db.pending());
      expect(await db.pendingCount(), 0);
      await db.put('t', 'a', {'x': 9}); // same id comes back as new
      expect(await db.load('t'), [
        {'x': 9},
      ]);
    });
  });

  test('everything survives an app restart', () async {
    final dir = await Directory.systemTemp.createTemp('masrouf');
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/masrouf.db';

    var db = await LocalDb.openAt(path, factory: databaseFactoryFfi);
    var c = containerWith(db);
    await c.read(transactionsProvider.notifier).save(tx('t1'));
    await c.read(transactionsProvider.notifier).save(tx('t2'));
    await c.read(transactionsProvider.notifier).delete('t2');
    await c
        .read(envelopesProvider.notifier)
        .save(const Envelope(id: 'env', name: 'Food', millimes: 60000));
    await c
        .read(recurringProvider.notifier)
        .save(
          const Recurring(
            id: 'rent',
            isIncome: false,
            millimes: 450000,
            category: 'rent',
            day: 5,
            note: 'Rent',
          ),
        );
    await c
        .read(recurringProvider.notifier)
        .confirm('rent', DateTime(2026, 12));
    await c
        .read(budgetsProvider.notifier)
        .setLimit(DateTime(2026, 12, 9), 'food', 200000);
    c.dispose();
    await db.close();

    db = await LocalDb.openAt(path, factory: databaseFactoryFfi);
    c = containerWith(db);
    final txs = await c.read(transactionsProvider.future);
    expect(txs.map((t) => t.id).toSet(), {
      't1',
      idFor('recurring/rent/202612'),
    });
    final t1 = txs.firstWhere((t) => t.id == 't1');
    expect(
      [t1.millimes, t1.category, t1.date, t1.note, t1.envelope],
      [12500, 'food', DateTime(2026, 12, 4), 'lablabi', 'env'],
    );
    expect((await c.read(envelopesProvider.future)).single.name, 'Food');
    final rent = (await c.read(recurringProvider.future)).single;
    expect(
      [rent.note, rent.done],
      [
        'Rent',
        {202612},
      ],
    );
    expect(await c.read(budgetsProvider.future), {
      DateTime(2026, 12): {'food': 200000},
    });
    await db.close();
  });

  group('sync', () {
    test('no server yet: saved on the phone, all pending', () async {
      final c = containerWith(await memoryDb());
      await c.read(syncProvider.future);
      await c.read(transactionsProvider.notifier).save(tx('a'));
      await c.read(syncProvider.notifier).sync();
      final s = c.read(syncProvider).value!;
      expect([s.online, s.pending], [false, 1]);
    });

    test('pushes changes, then nothing is pending', () async {
      final server = FakeServer();
      final c = containerWith(await memoryDb(), remote: server);
      await c.read(syncProvider.future);
      await c.read(transactionsProvider.notifier).save(tx('a'));
      await c.read(syncProvider.notifier).sync();
      expect(server.rows.keys, ['transactions/a']);
      expect(c.read(syncProvider).value!.pending, 0);
    });

    test('offline keeps changes; back online sends them once', () async {
      final server = FakeServer()..down = true;
      final c = containerWith(await memoryDb(), remote: server);
      await c.read(syncProvider.future);
      final store = c.read(transactionsProvider.notifier);
      await store.save(tx('a'));
      await store.save(tx('a', millimes: 13000)); // edited while offline
      await store.save(tx('b'));
      await store.delete('b');
      await c.read(syncProvider.notifier).sync();
      expect(c.read(syncProvider).value!.pending, 2);
      expect(server.rows, isEmpty);

      server.down = false;
      await c.read(syncProvider.notifier).sync();
      await c.read(syncProvider.notifier).sync(); // a second try sends nothing
      expect(server.rows.keys, ['transactions/a']); // one copy, b deleted
      expect(server.rows['transactions/a']!['millimes'], 13000);
      expect(server.pushes, 1);
      expect(c.read(syncProvider).value!.pending, 0);
    });
  });

  test('newId is a UUID v4 and unique', () {
    final ids = List.generate(1000, (_) => newId());
    expect(ids.toSet().length, 1000);
    for (final id in ids.take(20)) {
      expect(
        id,
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
    }
  });

  testWidgets('dashboard shows the sync status', (tester) async {
    final db = await tester.runAsync(memoryDb);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [localDbProvider.overrideWithValue(db)],
        child: const MasroufApp(locale: Locale('en')),
      ),
    );
    // The database opens on a real thread: wait for the sync status to show
    // (up to 2 s) rather than a fixed delay, which raced on a busy machine.
    final cloud = find.byIcon(Icons.cloud_off_outlined);
    for (var i = 0; i < 40 && cloud.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    await tester.tap(cloud);
    await tester.pump();
    expect(
      find.text('Saved on this phone. Syncing starts once you sign in.'),
      findsWidgets,
    );
    // The tap started a sync that still reads the database: let it finish.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(db!.close);
  });

  test(
    'an empty phone downloads the account, then signing out clears it',
    () async {
      final server = FakeServer()
        ..rows['transactions/t9'] = {
          'id': 't9',
          'isIncome': false,
          'millimes': 4000,
          'category': 'food',
          'date': '2026-12-01',
          'note': '',
        };
      final db = await LocalDb.openAt(
        inMemoryDatabasePath,
        factory: databaseFactoryFfi,
      );
      final c = containerWith(db, remote: server);
      await c.read(syncProvider.future);
      expect((await c.read(transactionsProvider.future)).single.id, 't9');
      expect((await c.read(syncProvider.future)).pending, 0);

      // Let the syncs started by the stores reloading finish first.

      await Future<void>.delayed(const Duration(milliseconds: 200));

      await db.clear();

      expect(await db.isEmpty(), isTrue);

      c.dispose();

      await db.close();
    },
  );
}
