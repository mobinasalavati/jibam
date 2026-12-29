import '../../../core/database/database.dart';
import '../../reports/domain/period_report.dart';
import '../domain/monthly_saving.dart';

/// The monthly saving the user wrote, if any.
class SavingRepository {
  SavingRepository(this._db);
  final AppDatabase _db;

  Stream<int?> watchManual() => _db
      .select(_db.savingPlans)
      .watchSingleOrNull()
      .map((row) => row?.monthly);

  Future<int?> getManual() async =>
      (await _db.select(_db.savingPlans).getSingleOrNull())?.monthly;

  /// Null goes back to working it out.
  Future<void> setManual(int? amount) async {
    if (amount == null) {
      await _db.delete(_db.savingPlans).go();
      return;
    }
    if (amount <= 0) throw ArgumentError.value(amount, 'amount');
    await _db
        .into(_db.savingPlans)
        .insertOnConflictUpdate(SavingPlan(id: 1, monthly: amount));
  }

  /// The written one, or else the worked out one; read once.
  Future<int> getEffective(DateTime today) async {
    final manual = await getManual();
    if (manual != null) return manual;
    return automaticSaving(
      investmentEntriesOf(
        await _db.select(_db.investments).get(),
        await _db.select(_db.investmentSales).get(),
        await _db.select(_db.debts).get(),
        await _db.select(_db.investmentPayments).get(),
        topUps: await _db.select(_db.investmentTopUps).get(),
      ),
      today,
    ).amount;
  }
}
