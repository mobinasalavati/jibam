import 'package:drift/drift.dart';

import '../../../core/database/database.dart';

class BudgetRepository {
  BudgetRepository(this._db);
  final AppDatabase _db;

  Stream<List<Budget>> watchAll() => _db.select(_db.budgets).watch();

  Future<List<Budget>> getAll() => _db.select(_db.budgets).get();

  /// Sets or replaces the budget of a category. With neither a limit nor the
  /// fixed flag there is nothing to keep, so the row is removed.
  Future<void> save(
    int categoryId, {
    required int? monthlyLimit,
    required bool isFixed,
  }) async {
    if (monthlyLimit != null && monthlyLimit <= 0) {
      throw ArgumentError.value(monthlyLimit, 'monthlyLimit');
    }
    if (monthlyLimit == null && !isFixed) {
      await (_db.delete(
        _db.budgets,
      )..where((b) => b.categoryId.equals(categoryId))).go();
      return;
    }
    await _db
        .into(_db.budgets)
        .insertOnConflictUpdate(
          BudgetsCompanion(
            categoryId: Value(categoryId),
            monthlyLimit: Value(monthlyLimit),
            isFixed: Value(isFixed),
          ),
        );
  }
}
