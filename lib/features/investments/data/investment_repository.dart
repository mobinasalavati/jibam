import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../domain/holdings.dart';

/// Saves purchases and sales. A change that would leave more sold than held
/// on any date throws a [StateError] and changes nothing.
class InvestmentRepository {
  InvestmentRepository(this._db);
  final AppDatabase _db;

  Stream<List<Investment>> watchPurchases() =>
      (_db.select(_db.investments)..orderBy([
            (t) => OrderingTerm.desc(t.date),
            (t) => OrderingTerm.desc(t.id),
          ]))
          .watch();

  Stream<List<InvestmentSale>> watchSales() =>
      (_db.select(_db.investmentSales)..orderBy([
            (t) => OrderingTerm.desc(t.date),
            (t) => OrderingTerm.desc(t.id),
          ]))
          .watch();

  Future<void> savePurchase(InvestmentsCompanion row) => _change(
    () => row.id.present
        ? _db.update(_db.investments).replace(row)
        : _db.into(_db.investments).insert(row),
  );

  Future<void> saveSale(InvestmentSalesCompanion row) => _change(
    () => row.id.present
        ? _db.update(_db.investmentSales).replace(row)
        : _db.into(_db.investmentSales).insert(row),
  );

  Future<void> deletePurchase(int id) => _change(
    () => (_db.delete(_db.investments)..where((t) => t.id.equals(id))).go(),
  );

  Future<void> deleteSale(int id) => _change(
    () => (_db.delete(_db.investmentSales)..where((t) => t.id.equals(id))).go(),
  );

  Future<void> _change(Future<void> Function() write) =>
      _db.transaction(() async {
        await write();
        final purchases = await _db.select(_db.investments).get();
        final sales = await _db.select(_db.investmentSales).get();
        if (!holdingsStayNonNegative(purchases, sales)) {
          throw StateError('more sold than held');
        }
      });
}
