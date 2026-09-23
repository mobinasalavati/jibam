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

  Future<void> delete(int id) =>
      (_db.delete(_db.categories)..where((c) => c.id.equals(id))).go();
}
