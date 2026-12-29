import '../../../core/database/database.dart';

/// Today's prices, by `priceKey`.
class PriceRepository {
  PriceRepository(this._db);
  final AppDatabase _db;

  Map<String, ItemPrice> _byKey(List<ItemPrice> rows) => {
    for (final row in rows) row.key: row,
  };

  Stream<Map<String, ItemPrice>> watchAll() =>
      _db.select(_db.itemPrices).watch().map(_byKey);

  Future<Map<String, ItemPrice>> getAll() async =>
      _byKey(await _db.select(_db.itemPrices).get());

  Future<void> save(String key, int price, DateTime date) async {
    if (price <= 0) throw ArgumentError.value(price, 'price');
    await _db
        .into(_db.itemPrices)
        .insertOnConflictUpdate(
          ItemPrice(key: key, price: price, date: date),
        );
  }

  Future<void> remove(String key) =>
      (_db.delete(_db.itemPrices)..where((p) => p.key.equals(key))).go();
}
