import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../../debts/data/debt_check.dart';
import '../domain/holdings.dart';

/// How a purchase that is not yet paid for is being paid.
typedef Installments = ({int paidBefore, Schedule? schedule});

enum TopUpRefusal { beforePurchase, noQuantity, changesItem }

/// A change that would leave added money at odds with its purchase.
class TopUpError extends StateError {
  TopUpError(this.reason) : super(reason.name);
  final TopUpRefusal reason;
}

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

  Stream<List<InvestmentTopUp>> watchTopUps() =>
      (_db.select(_db.investmentTopUps)..orderBy([
            (t) => OrderingTerm.asc(t.date),
            (t) => OrderingTerm.asc(t.id),
          ]))
          .watch();

  Future<void> saveTopUp(InvestmentTopUpsCompanion row) => _change(() async {
    if (!row.id.present) {
      await _db.into(_db.investmentTopUps).insert(row);
      return;
    }
    final old = await (_db.select(
      _db.investmentTopUps,
    )..where((t) => t.id.equals(row.id.value))).getSingleOrNull();
    await _db
        .update(_db.investmentTopUps)
        .replace(row.copyWith(enteredAt: Value(old?.enteredAt)));
  });

  Future<void> deleteTopUp(int id) => _change(
    () => (_db.delete(_db.investmentTopUps)..where((t) => t.id.equals(id))).go(),
  );

  /// Without [installments] the purchase is paid for: a debt it had is
  /// removed, unless payments were recorded on it ([DebtError]).
  Future<void> savePurchase(
    InvestmentsCompanion row, {
    Installments? installments,
  }) => _change(() async {
    final old = row.id.present ? await _debtOf(row.id.value) : null;
    // Read from the debt as it was, before anything is written.
    final plan = installments == null
        ? null
        : await applySchedule(_db, old, installments.schedule);
    var id = row.id.present ? row.id.value : 0;
    if (row.id.present) {
      await _keepItem(row);
      final before = await (_db.select(
        _db.investments,
      )..where((i) => i.id.equals(id))).getSingleOrNull();
      await _db
          .update(_db.investments)
          .replace(row.copyWith(enteredAt: Value(before?.enteredAt)));
    } else {
      id = await _db.into(_db.investments).insert(row);
    }

    if (installments == null) {
      if (old != null) {
        final paid = await (_db.select(
          _db.investmentPayments,
        )..where((p) => p.debtId.equals(old.id))).get();
        if (paid.isNotEmpty) throw DebtError(DebtRefusal.hasPayments);
        await (_db.delete(_db.debts)..where((d) => d.id.equals(old.id))).go();
      }
      return;
    }
    final debt = DebtsCompanion(
      kind: const Value(DebtKind.investment),
      investmentId: Value(id),
      paidBefore: Value(installments.paidBefore),
      monthly: Value(plan!.monthly),
      firstDue: Value(plan.firstDue),
    );
    if (old == null) {
      await _db.into(_db.debts).insert(debt);
      await noteRecurringInstallment(_db);
    } else {
      await (_db.update(
        _db.debts,
      )..where((d) => d.id.equals(old.id))).write(debt);
    }
  });

  Future<void> saveSale(InvestmentSalesCompanion row) => _change(() async {
    if (!row.id.present) {
      await _db.into(_db.investmentSales).insert(row);
      return;
    }
    final old = await (_db.select(
      _db.investmentSales,
    )..where((s) => s.id.equals(row.id.value))).getSingleOrNull();
    await _db
        .update(_db.investmentSales)
        .replace(row.copyWith(enteredAt: Value(old?.enteredAt)));
  });

  /// Its installments go with it.
  Future<void> deletePurchase(int id) => _change(() async {
    final debt = await _debtOf(id);
    if (debt != null) {
      await (_db.delete(
        _db.investmentPayments,
      )..where((p) => p.debtId.equals(debt.id))).go();
      await (_db.delete(_db.debts)..where((d) => d.id.equals(debt.id))).go();
    }
    await (_db.delete(
      _db.investmentTopUps,
    )..where((t) => t.investmentId.equals(id))).go();
    await (_db.delete(_db.investments)..where((t) => t.id.equals(id))).go();
  });

  /// An added weight only means something while the purchase stays the same
  /// kind of thing and keeps a weight of its own.
  Future<void> _keepItem(InvestmentsCompanion row) async {
    final id = row.id.value;
    final weighed =
        await (_db.select(_db.investmentTopUps)..where(
              (t) => t.investmentId.equals(id) & t.quantity.isNotNull(),
            ))
            .get();
    if (weighed.isEmpty) return;
    final old = await (_db.select(
      _db.investments,
    )..where((p) => p.id.equals(id))).getSingle();
    if (row.kind.value != old.kind || row.quantity.value == null) {
      throw TopUpError(TopUpRefusal.changesItem);
    }
  }

  Future<void> _checkTopUps(List<Investment> purchases) async {
    final byId = {for (final p in purchases) p.id: p};
    DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
    for (final t in await _db.select(_db.investmentTopUps).get()) {
      final purchase = byId[t.investmentId]!;
      if (day(t.date).isBefore(day(purchase.date))) {
        throw TopUpError(TopUpRefusal.beforePurchase);
      }
      if (t.quantity != null && purchase.quantity == null) {
        throw TopUpError(TopUpRefusal.noQuantity);
      }
      if (t.amount <= 0 || (t.quantity ?? 1) <= 0) {
        throw ArgumentError.value(t.amount, 'amount');
      }
    }
  }

  Future<Debt?> _debtOf(int investmentId) => (_db.select(
    _db.debts,
  )..where((d) => d.investmentId.equals(investmentId))).getSingleOrNull();

  Future<void> deleteSale(int id) => _change(
    () => (_db.delete(_db.investmentSales)..where((t) => t.id.equals(id))).go(),
  );

  Future<void> _change(Future<void> Function() write) =>
      _db.transaction(() async {
        await write();
        final purchases = await _db.select(_db.investments).get();
        final sales = await _db.select(_db.investmentSales).get();
        await _checkTopUps(purchases);
        final topUps = await _db.select(_db.investmentTopUps).get();
        final gifts = await _db.select(_db.gifts).get();
        if (!holdingsStayNonNegative(
          purchases,
          sales,
          topUps: topUps,
          gifts: gifts,
        )) {
          throw StateError('more sold than held');
        }
        await checkDebts(_db);
      });
}
