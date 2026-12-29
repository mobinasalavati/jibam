import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/fold_name.dart';
import '../../accounts/data/account_repository.dart';
import '../domain/debt_math.dart';
import '../domain/installment_plan.dart';
import '../../transactions/data/transaction_repository.dart';
import 'debt_check.dart';

export 'debt_check.dart' show DebtError, DebtRefusal, Schedule;

/// What [DebtRepository.undoPay] needs to take a payment back.
typedef PaymentReceipt = ({
  int debtId,
  int paymentId,
  bool isInvestment,
  String? planBefore,
  String? planAfter,
  int? totalBefore,
});

/// Saves loans, installment purchases and payments. A change that would leave
/// more paid than owed throws a [DebtError] and changes nothing.
class DebtRepository {
  DebtRepository(this._db);
  final AppDatabase _db;

  Stream<List<Debt>> watchDebts() => _db.select(_db.debts).watch();

  Stream<List<InvestmentPayment>> watchInvestmentPayments() =>
      _db.select(_db.investmentPayments).watch();

  /// [received] adds the money of a new loan as an income.
  Future<void> saveLoan({
    Debt? old,
    required String name,
    required int total,
    required DateTime date,
    int paidBefore = 0,
    Schedule? schedule,
    int? received,
  }) => _change(() async {
    await _save(old, DebtKind.loan, name, total, date, paidBefore, schedule);
    if (old == null && received != null) {
      await _addEntry(
        amount: received,
        date: date,
        note: name,
        type: TransactionType.income,
        categoryId: await _categoryId('وام', 'salary', CategoryKind.income),
      );
    }
  });

  /// [recordPaidAsExpense] keeps what a new purchase has had paid as an
  /// expense instead of only taking it off the total.
  Future<int> savePurchase({
    Debt? old,
    required String name,
    required int total,
    required DateTime date,
    int paidBefore = 0,
    Schedule? schedule,
    bool recordPaidAsExpense = false,
    List<Installment>? plan,
  }) => _change(() async {
    if (plan != null) {
      // The installments are the whole of it: [total] and the rest are not
      // read.
      return _save(
        old,
        DebtKind.purchase,
        name,
        plan.fold(0, (sum, i) => sum + i.amount),
        date,
        old?.paidBefore ?? 0,
        null,
        plan: plan,
      );
    }
    final asExpense = old == null && recordPaidAsExpense && paidBefore > 0;
    final id = await _save(
      old,
      DebtKind.purchase,
      name,
      total,
      date,
      asExpense ? 0 : paidBefore,
      schedule,
    );
    if (asExpense) {
      await _addInstallment(id, paidBefore, date, name, beforeSchedule: true);
    }
    return id;
  });

  Future<PaymentReceipt> pay(
    int debtId, {
    required int amount,
    required DateTime date,
    String? note,
  }) => _change(() async {
    final state = (await loadDebtStates(_db))
        .firstWhere((s) => s.debt.id == debtId);
    final text = note == null || note.trim().isEmpty ? state.name : note.trim();
    // A credit service's rows are what it charges: a payment only covers them.
    if (state.debt.installments case final plan?
        when state.debt.serviceId == null) {
      await _settle(state, decodePlan(plan), amount);
    }
    final after = await (_db.select(
      _db.debts,
    )..where((d) => d.id.equals(debtId))).getSingle();
    final isInvestment = state.debt.kind == DebtKind.investment;
    final paymentId = isInvestment
        ? await _db
              .into(_db.investmentPayments)
              .insert(
                InvestmentPaymentsCompanion.insert(
                  debtId: debtId,
                  amount: amount,
                  date: date,
                  note: Value(text),
                ),
              )
        : await _addInstallment(debtId, amount, date, text);
    return (
      debtId: debtId,
      paymentId: paymentId,
      isInvestment: isInvestment,
      planBefore: state.debt.installments,
      planAfter: after.installments,
      totalBefore: state.debt.total,
    );
  });

  /// Takes back what [pay] did. An installment changed since keeps its change.
  Future<void> undoPay(PaymentReceipt receipt) => _change(() async {
    if (receipt.isInvestment) {
      await (_db.delete(
        _db.investmentPayments,
      )..where((p) => p.id.equals(receipt.paymentId))).go();
    } else {
      await TransactionRepository(_db).delete(receipt.paymentId);
    }
    if (receipt.planAfter case final after?) {
      await (_db.update(_db.debts)..where(
            (d) => d.id.equals(receipt.debtId) & d.installments.equals(after),
          ))
          .write(
            DebtsCompanion(
              total: Value(receipt.totalBefore),
              installments: Value(receipt.planBefore),
            ),
          );
    }
  });

  /// Makes the installment being paid as large as what pays it, since its
  /// amount was only expected.
  Future<void> _settle(
    DebtState state,
    List<Installment> plan,
    int amount,
  ) async {
    var before = 0;
    for (var i = 0; i < plan.length; i++) {
      if (before + plan[i].amount <= state.paid) {
        before += plan[i].amount;
        continue;
      }
      plan[i] = (date: plan[i].date, amount: state.paid - before + amount);
      await (_db.update(
        _db.debts,
      )..where((d) => d.id.equals(state.debt.id))).write(
        DebtsCompanion(
          total: Value(plan.fold<int>(0, (sum, i) => sum + i.amount)),
          installments: Value(encodePlan(plan)),
        ),
      );
      return;
    }
  }

  Future<void> updateInvestmentPayment(InvestmentPayment row) =>
      _change(() async {
        final old = await (_db.select(
          _db.investmentPayments,
        )..where((p) => p.id.equals(row.id))).getSingleOrNull();
        await _db
            .update(_db.investmentPayments)
            .replace(row.copyWith(enteredAt: Value(old?.enteredAt)));
      });

  Future<void> deleteInvestmentPayment(int id) => _change(
    () => (_db.delete(
      _db.investmentPayments,
    )..where((p) => p.id.equals(id))).go(),
  );

  /// Removes a loan or a purchase. Its transactions stay, unlinked. An
  /// installment investment goes with the investment, not from here.
  Future<void> delete(int debtId) => _change(() async {
    final debt = await (_db.select(
      _db.debts,
    )..where((d) => d.id.equals(debtId))).getSingle();
    if (debt.kind == DebtKind.investment) {
      throw DebtError(DebtRefusal.wrongKind);
    }
    await (_db.update(
      _db.transactionEntries,
    )..where((t) => t.debtId.equals(debtId))).write(
      const TransactionEntriesCompanion(
        debtId: Value(null),
        beforeSchedule: Value(null),
      ),
    );
    await (_db.delete(_db.debts)..where((d) => d.id.equals(debtId))).go();
  });

  Future<T> _change<T>(Future<T> Function() write) =>
      _db.transaction(() async {
        final result = await write();
        await checkDebts(_db);
        return result;
      });

  Future<int> _save(
    Debt? old,
    DebtKind kind,
    String name,
    int total,
    DateTime date,
    int paidBefore,
    Schedule? schedule, {
    List<Installment>? plan,
  }) async {
    if (old != null && old.kind != kind) {
      throw DebtError(DebtRefusal.wrongKind);
    }
    final scheduled = await applySchedule(_db, old, schedule);
    final row = DebtsCompanion(
      kind: Value(kind),
      name: Value(name),
      total: Value(total),
      date: Value(date),
      paidBefore: Value(paidBefore),
      monthly: Value(scheduled.monthly),
      firstDue: Value(scheduled.firstDue),
      installments: Value(plan == null ? null : encodePlan(plan)),
    );
    if (old != null) {
      await (_db.update(
        _db.debts,
      )..where((d) => d.id.equals(old.id))).write(row);
      // Payments carry the debt's name as their note; one written by hand
      // stays.
      if (old.name != name) {
        await (_db.update(_db.transactionEntries)..where(
              (t) => t.debtId.equals(old.id) & t.note.equals(old.name),
            ))
            .write(TransactionEntriesCompanion(note: Value(name)));
      }
      return old.id;
    }
    final id = await _db.into(_db.debts).insert(row);
    await noteRecurringInstallment(_db);
    return id;
  }

  Future<int> _addInstallment(
    int debtId,
    int amount,
    DateTime date,
    String note, {
    bool? beforeSchedule,
  }) async => _addEntry(
    amount: amount,
    date: date,
    note: note,
    type: TransactionType.expense,
    categoryId: await _categoryId(
      'اقساط',
      'installments',
      CategoryKind.expense,
    ),
    debtId: debtId,
    beforeSchedule: beforeSchedule,
  );

  Future<int> _addEntry({
    required int amount,
    required DateTime date,
    required String note,
    required TransactionType type,
    required int categoryId,
    int? debtId,
    bool? beforeSchedule,
  }) async => _db
      .into(_db.transactionEntries)
      .insert(
        TransactionEntriesCompanion.insert(
          amount: amount,
          date: date,
          accountId: await AccountRepository(_db).mainAccountId(),
          categoryId: Value(categoryId),
          note: Value(note),
          type: type,
          debtId: Value(debtId),
          beforeSchedule: Value(beforeSchedule),
        ),
      );

  Future<int> _categoryId(String name, String icon, CategoryKind kind) async {
    for (final c in await _db.select(_db.categories).get()) {
      if (c.kind == kind && foldName(c.name) == foldName(name)) return c.id;
    }
    return _db
        .into(_db.categories)
        .insert(CategoriesCompanion.insert(name: name, icon: icon, kind: kind));
  }
}
