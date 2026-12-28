import 'package:drift/drift.dart';

import '../../../core/database/database.dart';

class CategoryRepository {
  CategoryRepository(this._db);
  final AppDatabase _db;

  Stream<List<Category>> watchByKind(CategoryKind kind) {
    return (_db.select(
      _db.categories,
    )..where((c) => c.kind.equalsValue(kind))).watch();
  }

  Stream<List<Category>> watchAll() => _db.select(_db.categories).watch();

  Future<List<Category>> getAll() => _db.select(_db.categories).get();

  Future<int> add({
    required String name,
    required String icon,
    required CategoryKind kind,
  }) {
    return _db
        .into(_db.categories)
        .insert(CategoriesCompanion.insert(name: name, icon: icon, kind: kind));
  }

  Future<void> update({
    required int id,
    required String name,
    required String icon,
  }) {
    return (_db.update(_db.categories)..where((c) => c.id.equals(id))).write(
      CategoriesCompanion(name: Value(name), icon: Value(icon)),
    );
  }

  /// Throws a [StateError] if [id] has any transactions, recurring
  /// transactions or outings referencing it, since deleting the category would
  /// otherwise violate the foreign key constraint.
  Future<void> delete(int id) {
    // One transaction, so the budget only goes if the category does.
    return _db.transaction(() async {
      final hasTransactions =
          await (_db.select(_db.transactionEntries)
                ..where((t) => t.categoryId.equals(id)))
              .get()
              .then((rows) => rows.isNotEmpty);
      final hasRecurring =
          await (_db.select(_db.recurringTransactions)
                ..where((t) => t.categoryId.equals(id)))
              .get()
              .then((rows) => rows.isNotEmpty);
      final hasOutings =
          await (_db.select(_db.outings)..where((o) => o.categoryId.equals(id)))
              .get()
              .then((rows) => rows.isNotEmpty);
      if (hasTransactions || hasRecurring || hasOutings) {
        throw StateError('Cannot delete a category that has transactions.');
      }
      await (_db.delete(
        _db.budgets,
      )..where((b) => b.categoryId.equals(id))).go();
      await (_db.delete(_db.categories)..where((c) => c.id.equals(id))).go();
    });
  }
}
