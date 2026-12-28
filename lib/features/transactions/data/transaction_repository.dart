import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../../debts/data/debt_check.dart';

class TransactionFilter {
  const TransactionFilter({
    this.accountId,
    this.categoryId,
    this.from,
    this.before,
  });
  final int? accountId;
  final int? categoryId;
  final DateTime? from;

  /// Exclusive: entries on or after this moment are left out.
  final DateTime? before;

  TransactionFilter copyWith({
    Value<int?> accountId = const Value.absent(),
    Value<int?> categoryId = const Value.absent(),
    Value<DateTime?> from = const Value.absent(),
    Value<DateTime?> before = const Value.absent(),
  }) {
    return TransactionFilter(
      accountId: accountId.present ? accountId.value : this.accountId,
      categoryId: categoryId.present ? categoryId.value : this.categoryId,
      from: from.present ? from.value : this.from,
      before: before.present ? before.value : this.before,
    );
  }
}

class TransactionRepository {
  TransactionRepository(this._db);
  final AppDatabase _db;

  Stream<List<TransactionEntry>> watchFiltered(TransactionFilter filter) {
    final query = _db.select(_db.transactionEntries)
      ..orderBy([(t) => OrderingTerm.desc(t.date)]);
    if (filter.accountId != null) {
      query.where((t) => t.accountId.equals(filter.accountId!));
    }
    if (filter.categoryId != null) {
      query.where((t) => t.categoryId.equals(filter.categoryId!));
    }
    if (filter.from != null) {
      query.where((t) => t.date.isBiggerOrEqualValue(filter.from!));
    }
    if (filter.before != null) {
      query.where((t) => t.date.isSmallerThanValue(filter.before!));
    }
    return query.watch();
  }

  Stream<List<TransactionEntry>> watchRecent(int limit) {
    return (_db.select(_db.transactionEntries)
          ..orderBy([(t) => OrderingTerm.desc(t.date)])
          ..limit(limit))
        .watch();
  }

  Stream<List<TransactionEntry>> watchAll() =>
      _db.select(_db.transactionEntries).watch();

  Future<List<TransactionEntry>> getAll() =>
      _db.select(_db.transactionEntries).get();

  Future<int> add({
    required int amount,
    required DateTime date,
    required int accountId,
    int? categoryId,
    String note = '',
    required TransactionType type,
    int? toAccountId,
    int? debtId,
  }) => _checked(
    debtId,
    () => _db
        .into(_db.transactionEntries)
        .insert(
          TransactionEntriesCompanion.insert(
            amount: amount,
            date: date,
            accountId: accountId,
            categoryId: Value(categoryId),
            note: Value(note),
            type: type,
            toAccountId: Value(toAccountId),
            debtId: Value(debtId),
          ),
        ),
  );

  /// My share of an outing, or a gift's expense, is refused with a
  /// [StateError]: it changes only through the outing or the gift.
  Future<void> update(TransactionEntry entry) async {
    await _refuseOutingExpense(entry.id);
    await _checked(
      entry.debtId,
      () => _db.update(_db.transactionEntries).replace(entry),
    );
  }

  Future<void> _refuseOutingExpense(int id) async {
    final stored = await (_db.select(
      _db.transactionEntries,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (stored?.outingId != null || stored?.giftId != null) {
      throw StateError('This expense changes only through what made it.');
    }
  }

  /// A payment of a debt is saved only if it does not overpay it.
  Future<T> _checked<T>(int? debtId, Future<T> Function() write) =>
      debtId == null
      ? write()
      : _db.transaction(() async {
          final result = await write();
          await checkDebts(_db);
          return result;
        });

  Future<void> delete(int id) async {
    await _refuseOutingExpense(id);
    await (_db.delete(
      _db.transactionEntries,
    )..where((t) => t.id.equals(id))).go();
  }
}
