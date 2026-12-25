import 'package:drift/drift.dart';

import '../../../core/database/database.dart';

class RecurringRepository {
  RecurringRepository(this._db);
  final AppDatabase _db;

  Stream<List<RecurringTransaction>> watchAll() =>
      _db.select(_db.recurringTransactions).watch();

  Future<List<RecurringTransaction>> getAll() =>
      _db.select(_db.recurringTransactions).get();

  Future<RecurringTransaction?> getById(int id) => (_db.select(
    _db.recurringTransactions,
  )..where((r) => r.id.equals(id))).getSingleOrNull();

  Future<int> add({
    required int amount,
    required int accountId,
    int? categoryId,
    String note = '',
    required TransactionType type,
    required RecurrenceFrequency frequency,
    required DateTime startDate,
  }) {
    return _db
        .into(_db.recurringTransactions)
        .insert(
          RecurringTransactionsCompanion.insert(
            amount: amount,
            accountId: accountId,
            categoryId: Value(categoryId),
            note: Value(note),
            type: type,
            frequency: frequency,
            startDate: startDate,
            lastGeneratedDate: startDate,
          ),
        );
  }

  Future<void> update(RecurringTransaction recurring) =>
      _db.update(_db.recurringTransactions).replace(recurring);

  Future<void> updateLastGeneratedDate({
    required int id,
    required DateTime lastGeneratedDate,
  }) {
    return (_db.update(
      _db.recurringTransactions,
    )..where((r) => r.id.equals(id))).write(
      RecurringTransactionsCompanion(
        lastGeneratedDate: Value(lastGeneratedDate),
      ),
    );
  }

  Future<void> delete(int id) => (_db.delete(
    _db.recurringTransactions,
  )..where((r) => r.id.equals(id))).go();
}
