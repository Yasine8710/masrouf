import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// A change the server does not have yet: [data] is null for a delete.
class PendingChange {
  const PendingChange(this.kind, this.id, this.data, this.version);

  final String kind; // 'transactions', 'recurring', 'envelopes', 'budgets'
  final String id;
  final Map<String, Object?>? data;
  final int version;
}

/// Everything the user saves, on the phone first. One row per item, with a
/// version that goes up on every change and a flag for "the server has it".
/// Deletes stay as tombstones until they are synced.
class LocalDb {
  LocalDb(this._db);

  final Database _db;

  /// Opens (or creates) the app's database file.
  static Future<LocalDb> open() async =>
      openAt(p.join(await getDatabasesPath(), 'masrouf.db'));

  /// Opens the database at [path]; tests pass [inMemoryDatabasePath].
  static Future<LocalDb> openAt(
    String path, {
    DatabaseFactory? factory,
  }) async => LocalDb(
    await (factory ?? databaseFactory).openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        singleInstance: false,
        onCreate: (db, _) => db.execute('''
          create table records (
            kind    text not null,
            id      text not null,
            data    text not null,
            deleted integer not null default 0,
            synced  integer not null default 0,
            version integer not null default 0,
            primary key (kind, id)
          )'''),
      ),
    ),
  );

  /// Every live item of [kind].
  Future<List<Map<String, Object?>>> load(String kind) async => [
    for (final row in await _db.query(
      'records',
      columns: ['data'],
      where: 'kind = ? and deleted = 0',
      whereArgs: [kind],
    ))
      jsonDecode(row['data']! as String) as Map<String, Object?>,
  ];

  /// Saves [data] as item [id] of [kind], waiting to sync.
  // Update-then-insert, not "on conflict": Android 7-10 ship SQLite < 3.24.
  Future<void> put(String kind, String id, Map<String, Object?> data) =>
      _db.transaction((tx) async {
        final json = jsonEncode(data);
        final n = await tx.rawUpdate(
          'update records set data = ?, deleted = 0, synced = 0, '
          'version = version + 1 where kind = ? and id = ?',
          [json, kind, id],
        );
        if (n == 0) {
          await tx.insert('records', {'kind': kind, 'id': id, 'data': json});
        }
      });

  /// True when the phone holds no entries (new phone, or after sign out).
  Future<bool> isEmpty() async =>
      Sqflite.firstIntValue(
        await _db.rawQuery('select count(*) from records'),
      ) ==
      0;

  /// Saves entries that came from the server; they count as synced.
  Future<void> restore(List<PendingChange> items) =>
      _db.transaction((tx) async {
        for (final i in items) {
          await tx.insert('records', {
            'kind': i.kind,
            'id': i.id,
            'data': jsonEncode(i.data),
            'synced': 1,
          }, conflictAlgorithm: ConflictAlgorithm.replace);
        }
      });

  /// Forgets every entry, so the next account on this phone starts clean.
  Future<void> clear() => _db.delete('records');

  /// Deletes item [id] of [kind]; the delete waits to sync.
  Future<void> remove(String kind, String id) => _db.rawUpdate(
    'update records set deleted = 1, synced = 0, version = version + 1 '
    'where kind = ? and id = ?',
    [kind, id],
  );

  /// Changes the server does not have yet.
  Future<List<PendingChange>> pending() async => [
    for (final r in await _db.query('records', where: 'synced = 0'))
      PendingChange(
        r['kind']! as String,
        r['id']! as String,
        r['deleted'] == 1
            ? null
            : jsonDecode(r['data']! as String) as Map<String, Object?>,
        r['version']! as int,
      ),
  ];

  Future<int> pendingCount() async =>
      Sqflite.firstIntValue(
        await _db.rawQuery('select count(*) from records where synced = 0'),
      ) ??
      0;

  /// Marks [changes] as on the server. A row edited again since [pending]
  /// read it has a newer version and stays pending.
  Future<void> markSynced(List<PendingChange> changes) =>
      _db.transaction((tx) async {
        for (final c in changes) {
          await tx.rawUpdate(
            'update records set synced = 1 '
            'where kind = ? and id = ? and version = ?',
            [c.kind, c.id, c.version],
          );
        }
        await tx.delete('records', where: 'deleted = 1 and synced = 1');
      });

  Future<void> close() => _db.close();
}

/// The phone's database. Null keeps every store in memory only (tests);
/// main() opens the real one.
final localDbProvider = Provider<LocalDb?>((ref) => null);
