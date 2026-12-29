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
    int? goalId,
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
            // Only an expense can have bought a goal.
            goalId: Value(type == TransactionType.expense ? goalId : null),
          ),
        ),
  );

  /// My share of an outing, or a bought gift's expense, is refused with a
  /// [StateError]: it changes only through the outing or the gift. A gift
  /// picked from the expenses follows its expense's amount and day.
  Future<void> update(TransactionEntry entry) => _db.transaction(() async {
    final gift = await _giftOfOwnExpense(entry.id);
    if (entry.dueId != null && entry.type != TransactionType.expense) {
      throw StateError('A paid recurring cost stays an expense.');
    }
    var row = entry;
    if (gift != null) {
      if (entry.type == TransactionType.expense) {
        await (_db.update(_db.gifts)..where((g) => g.id.equals(gift.id))).write(
          GiftsCompanion(amount: Value(entry.amount), date: Value(entry.date)),
        );
        row = entry.copyWith(giftId: Value(gift.id));
      } else {
        row = entry.copyWith(giftId: const Value(null));
      }
    }
    if (row.type != TransactionType.expense) {
      row = row.copyWith(goalId: const Value(null));
    }
    // The forms build rows without the entry time; the stored one stays.
    final stored = await (_db.select(
      _db.transactionEntries,
    )..where((t) => t.id.equals(row.id))).getSingleOrNull();
    row = row.copyWith(enteredAt: Value(stored?.enteredAt));
    await _checked(
      row.debtId,
      () => _db.update(_db.transactionEntries).replace(row),
    );
  });

  /// The picked gift this expense is, or null; an expense made by an outing or
  /// a gift is refused.
  Future<Gift?> _giftOfOwnExpense(int id) async {
    final stored = await (_db.select(
      _db.transactionEntries,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    final giftId = stored?.giftId;
    final gift = giftId == null
        ? null
        : await (_db.select(
            _db.gifts,
          )..where((g) => g.id.equals(giftId))).getSingleOrNull();
    if (stored?.outingId != null ||
        (gift != null && gift.source != GiftSource.picked)) {
      throw StateError('This expense changes only through what made it.');
    }
    return gift;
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
    await _giftOfOwnExpense(id);
    await (_db.delete(
      _db.transactionEntries,
    )..where((t) => t.id.equals(id))).go();
  }
}
