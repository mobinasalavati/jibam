import 'package:drift/drift.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../domain/credit_math.dart';
import '../domain/installment_plan.dart';
import 'debt_check.dart';
import 'debt_repository.dart';

enum CreditRefusal { noCredit, futureDate }

/// A credit purchase that was not made.
class CreditError extends StateError {
  CreditError(this.reason) : super(reason.name);
  final CreditRefusal reason;
}

/// Credit services and their purchases, which are ordinary purchases with a
/// dated plan.
class CreditRepository {
  CreditRepository(this._db) : _debts = DebtRepository(_db);
  final AppDatabase _db;
  final DebtRepository _debts;

  Stream<List<CreditService>> watch() =>
      _db.select(_db.creditServices).watch();

  Future<void> save({
    CreditService? old,
    required String name,
    required int limit,
  }) async {
    final row = CreditServicesCompanion.insert(
      name: name,
      creditLimit: limit,
    );
    if (old == null) {
      await _db.into(_db.creditServices).insert(row);
    } else {
      await (_db.update(
        _db.creditServices,
      )..where((c) => c.id.equals(old.id))).write(row);
    }
  }

  /// Its purchases and their payments stay, on their own.
  Future<void> delete(int serviceId) => _db.transaction(() async {
    await (_db.update(_db.debts)..where((d) => d.serviceId.equals(serviceId)))
        .write(const DebtsCompanion(serviceId: Value(null)));
    await (_db.delete(
      _db.creditServices,
    )..where((c) => c.id.equals(serviceId))).go();
  });

  /// The first [paidCount] installments were already paid: as an expense each,
  /// on its day, when [asExpense]. [creditPart] is what the user says went on
  /// credit, in place of what is left of the limit.
  Future<int> buy({
    required int serviceId,
    required String name,
    required int price,
    required DateTime date,
    int? creditPart,
    required int paidCount,
    required bool asExpense,
    DateTime? now,
  }) => _db.transaction(() async {
    final today = _day(now ?? DateTime.now());
    if (_day(date).isAfter(today)) throw CreditError(CreditRefusal.futureDate);
    final service = await (_db.select(
      _db.creditServices,
    )..where((c) => c.id.equals(serviceId))).getSingle();
    final available = creditAvailable(service.creditLimit, [
      for (final s in await loadDebtStates(_db, now: today))
        if (s.debt.serviceId == serviceId) s,
    ]);
    final credit = creditShare(price, available, chosen: creditPart);
    if (credit == 0) throw CreditError(CreditRefusal.noCredit);
    final plan = creditSchedule(date, price: price, credit: credit);
    if (paidCount < 0 ||
        paidCount > plan.length ||
        plan.take(paidCount).any((i) => i.date.isAfter(today))) {
      throw ArgumentError.value(paidCount, 'paidCount');
    }

    final id = await _debts.savePurchase(
      name: name,
      total: price,
      date: date,
      plan: plan,
    );
    await (_db.update(_db.debts)..where((d) => d.id.equals(id))).write(
      DebtsCompanion(
        serviceId: Value(serviceId),
        cashPart: Value(price - credit),
        paidBefore: Value(
          asExpense
              ? 0
              : plan.take(paidCount).fold<int>(0, (sum, i) => sum + i.amount),
        ),
      ),
    );
    if (asExpense) {
      for (final Installment row in plan.take(paidCount)) {
        await _debts.pay(id, amount: row.amount, date: row.date);
      }
    }
    await checkDebts(_db);
    return id;
  });

  /// The purchase and every payment of it, as if never made.
  Future<void> removePurchase(int debtId) => _db.transaction(() async {
    await (_db.delete(
      _db.transactionEntries,
    )..where((t) => t.debtId.equals(debtId))).go();
    await _debts.delete(debtId);
  });

  /// Pays every installment of the service that is late or due before this
  /// month ends, each as an expense of its own, today.
  Future<List<PaymentReceipt>> payMonth(int serviceId, {DateTime? now}) =>
      _db.transaction(() async {
        final today = now ?? DateTime.now();
        final end = JalaliMonth.of(today).endExclusive;
        return [
          for (final state in await loadDebtStates(_db, now: today))
            if (state.debt.serviceId == serviceId)
              for (final row in state.upcoming)
                if (row.date.isBefore(end))
                  await _debts.pay(
                    state.debt.id,
                    amount: row.amount,
                    date: today,
                  ),
        ];
      });

  Future<void> undoPayments(List<PaymentReceipt> receipts) =>
      _db.transaction(() async {
        for (final receipt in receipts.reversed) {
          await _debts.undoPay(receipt);
        }
      });

  /// Joins purchases recorded on their own to a service.
  Future<void> attach(int serviceId, List<int> debtIds) =>
      (_db.update(_db.debts)..where(
            (d) =>
                d.id.isIn(debtIds) & d.kind.equalsValue(DebtKind.purchase),
          ))
          .write(DebtsCompanion(serviceId: Value(serviceId)));

  Future<void> detach(int debtId) =>
      (_db.update(_db.debts)..where((d) => d.id.equals(debtId))).write(
        const DebtsCompanion(serviceId: Value(null)),
      );
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
