import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'transaction.dart';

/// All of the user's transactions, newest first.
// shortcut: kept in memory, lost on restart; switch build/save/delete to
// Supabase once the schema (#3) and auth (#4) land. The API stays the same.
final transactionsProvider =
    AsyncNotifierProvider<TransactionsStore, List<Transaction>>(
      TransactionsStore.new,
    );

class TransactionsStore extends AsyncNotifier<List<Transaction>> {
  @override
  Future<List<Transaction>> build() async => const [];

  /// Adds [t], or replaces the transaction with the same id.
  Future<void> save(Transaction t) async {
    await future; // a write before the first load would be overwritten by it
    final list = [...?state.value]..removeWhere((x) => x.id == t.id);
    state = AsyncData(
      list
        ..add(t)
        ..sort((a, b) => b.date.compareTo(a.date)),
    );
  }

  /// Removes and returns the transaction, so the caller can undo with save.
  Future<Transaction?> delete(String id) async {
    await future; // a write before the first load would be overwritten by it
    final list = [...?state.value];
    final i = list.indexWhere((x) => x.id == id);
    if (i < 0) return null;
    final removed = list.removeAt(i);
    state = AsyncData(list);
    return removed;
  }
}

/// Transactions in [month] (any day of it), newest first.
List<Transaction> inMonth(List<Transaction> all, DateTime month) => all
    .where((t) => t.date.year == month.year && t.date.month == month.month)
    .toList();
