import 'package:drift/drift.dart';

import '../../../core/database/database.dart';

class AccountRepository {
  AccountRepository(this._db);
  final AppDatabase _db;

  Stream<List<Account>> watchAll() => _db.select(_db.accounts).watch();

  Future<int> add({
    required String name,
    required AccountType type,
    required int openingBalance,
  }) {
    return _db
        .into(_db.accounts)
        .insert(
          AccountsCompanion.insert(
            name: name,
            type: type,
            openingBalance: Value(openingBalance),
          ),
        );
  }

  Future<void> updateNameAndType({
    required int id,
    required String name,
    required AccountType type,
  }) {
    return (_db.update(_db.accounts)..where((a) => a.id.equals(id))).write(
      AccountsCompanion(name: Value(name), type: Value(type)),
    );
  }

  /// Throws a [StateError] if [id] has any transactions referencing it
  /// (as either the source or destination account), since deleting the
  /// account would otherwise violate the foreign key constraint.
  Future<void> delete(int id) async {
    final hasTransactions =
        await (_db.select(_db.transactionEntries)
              ..where((t) => t.accountId.equals(id) | t.toAccountId.equals(id)))
            .get()
            .then((rows) => rows.isNotEmpty);
    if (hasTransactions) {
      throw StateError('Cannot delete an account that has transactions.');
    }
    await (_db.delete(_db.accounts)..where((a) => a.id.equals(id))).go();
  }

  Stream<List<TransactionEntry>> watchAccountTransactions(int accountId) {
    return (_db.select(_db.transactionEntries)..where(
          (t) =>
              t.accountId.equals(accountId) | t.toAccountId.equals(accountId),
        ))
        .watch();
  }
}
