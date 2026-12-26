import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../domain/entry_import.dart';

/// Holds imported entries, whose real account is not known. Its opening
/// balance offsets them, so they change no balance.
const historyAccountName = 'هزینه‌های قبلی';

class ImportRepository {
  ImportRepository(this._db);
  final AppDatabase _db;

  /// Saves the rows not imported before and returns how many that was.
  Future<int> import(List<ImportRow> rows) => _db.transaction(() async {
    if (rows.isEmpty) return 0;
    final account =
        await (_db.select(_db.accounts)
              ..where((a) => a.name.equals(historyAccountName))
              ..limit(1))
            .getSingleOrNull();
    final accountId =
        account?.id ??
        await _db
            .into(_db.accounts)
            .insert(
              AccountsCompanion.insert(
                name: historyAccountName,
                type: AccountType.cash,
              ),
            );

    final categoryIds = {
      for (final c in await _db.select(_db.categories).get())
        (c.kind, foldName(c.name)): c.id,
    };
    // How many of each entry are saved already. A file may hold several equal
    // rows (two taxi rides), so they are counted rather than merged.
    final saved = <Object, int>{};
    for (final t in await (_db.select(
      _db.transactionEntries,
    )..where((t) => t.accountId.equals(accountId))).get()) {
      final key = (t.date, t.amount, t.categoryId, t.type, t.note);
      saved[key] = (saved[key] ?? 0) + 1;
    }

    var added = 0;
    var offset = 0;
    for (final row in rows) {
      final kind = row.type == TransactionType.income
          ? CategoryKind.income
          : CategoryKind.expense;
      final categoryId = categoryIds[(kind, foldName(row.category))] ??=
          await _db
              .into(_db.categories)
              .insert(
                CategoriesCompanion.insert(
                  name: row.category,
                  icon: 'other',
                  kind: kind,
                ),
              );
      final key = (row.date, row.amount, categoryId, row.type, row.note);
      final left = saved[key] ?? 0;
      if (left > 0) {
        saved[key] = left - 1;
        continue;
      }
      await _db
          .into(_db.transactionEntries)
          .insert(
            TransactionEntriesCompanion.insert(
              amount: row.amount,
              date: row.date,
              accountId: accountId,
              categoryId: Value(categoryId),
              note: Value(row.note),
              type: row.type,
            ),
          );
      added++;
      offset += row.type == TransactionType.expense ? row.amount : -row.amount;
    }

    await (_db.update(
      _db.accounts,
    )..where((a) => a.id.equals(accountId))).write(
      AccountsCompanion(
        openingBalance: Value((account?.openingBalance ?? 0) + offset),
      ),
    );
    return added;
  });
}
