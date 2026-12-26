import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../../import/data/import_repository.dart';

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

  Future<void> update({
    required int id,
    required String name,
    required AccountType type,
    required int openingBalance,
  }) {
    return (_db.update(_db.accounts)..where((a) => a.id.equals(id))).write(
      AccountsCompanion(
        name: Value(name),
        type: Value(type),
        openingBalance: Value(openingBalance),
      ),
    );
  }

  /// The account new entries go into. The user is not asked for one, so it is
  /// made on first use.
  Future<int> mainAccountId() => _db.transaction(() async {
    final account =
        await (_db.select(_db.accounts)
              ..where((a) => a.name.equals(historyAccountName).not())
              ..orderBy([(a) => OrderingTerm(expression: a.id)])
              ..limit(1))
            .getSingleOrNull();
    return account?.id ??
        await add(name: 'کیف پول', type: AccountType.cash, openingBalance: 0);
  });

  /// Throws a [StateError] if a transaction (as source or destination) or a
  /// recurring rule refers to [id], since deleting the account would otherwise
  /// violate the foreign key constraint.
  Future<void> delete(int id) => _db.transaction(() async {
    final transactions = await (_db.select(
      _db.transactionEntries,
    )..where((t) => t.accountId.equals(id) | t.toAccountId.equals(id))).get();
    final rules = await (_db.select(
      _db.recurringTransactions,
    )..where((r) => r.accountId.equals(id))).get();
    if (transactions.isNotEmpty || rules.isNotEmpty) {
      throw StateError('Cannot delete an account that is in use.');
    }
    await (_db.delete(_db.accounts)..where((a) => a.id.equals(id))).go();
  });

  Stream<List<TransactionEntry>> watchAccountTransactions(int accountId) {
    return (_db.select(_db.transactionEntries)..where(
          (t) =>
              t.accountId.equals(accountId) | t.toAccountId.equals(accountId),
        ))
        .watch();
  }
}
