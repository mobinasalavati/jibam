import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/fold_name.dart';
import '../domain/debt_math.dart';

/// The key of the notice about a recurring rule that would count an
/// installment a second time.
const installmentNotice = 'installment-recurring';

enum DebtRefusal { overpaid, hasPayments, wrongKind, negative }

/// A change to a debt that was not made.
class DebtError extends StateError {
  DebtError(this.reason) : super(reason.name);
  final DebtRefusal reason;
}

/// The amount of each installment and the date of the next one to be paid.
typedef Schedule = ({int monthly, DateTime firstDue});

Future<List<DebtState>> loadDebtStates(AppDatabase db, {DateTime? now}) async =>
    debtStates(
      debts: await db.select(db.debts).get(),
      investments: await db.select(db.investments).get(),
      transactions: await (db.select(
        db.transactionEntries,
      )..where((t) => t.debtId.isNotNull())).get(),
      payments: await db.select(db.investmentPayments).get(),
      now: now ?? DateTime.now(),
    );

/// Throws if more has been paid on some debt than is owed, or less than
/// nothing was paid before it (a backup with that cannot be read back). Call
/// it last in the database transaction of a change.
Future<void> checkDebts(AppDatabase db) async {
  final states = await loadDebtStates(db);
  if (states.any((s) => s.debt.paidBefore < 0)) {
    throw DebtError(DebtRefusal.negative);
  }
  if (states.any((s) => s.remaining < 0)) {
    throw DebtError(DebtRefusal.overpaid);
  }
}

/// The schedule columns of [old] after the form gave [schedule]. A first or
/// changed schedule marks the payments made so far, so they cover none of it.
/// Call it before anything else of the change is written.
Future<({int? monthly, DateTime? firstDue})> applySchedule(
  AppDatabase db,
  Debt? old,
  Schedule? schedule,
) async {
  if (schedule == null) return (monthly: null, firstDue: null);
  if (old == null) {
    return (monthly: schedule.monthly, firstDue: schedule.firstDue);
  }
  final shown = (await loadDebtStates(db))
      .where((s) => s.debt.id == old.id)
      .firstOrNull
      ?.formDue;
  final unchanged =
      old.monthly == schedule.monthly &&
      shown != null &&
      _sameDay(shown, schedule.firstDue);
  if (unchanged) return (monthly: old.monthly, firstDue: old.firstDue);

  await (db.update(db.transactionEntries)
        ..where((t) => t.debtId.equals(old.id)))
      .write(const TransactionEntriesCompanion(beforeSchedule: Value(true)));
  await (db.update(db.investmentPayments)
        ..where((p) => p.debtId.equals(old.id)))
      .write(const InvestmentPaymentsCompanion(beforeSchedule: Value(true)));
  return (monthly: schedule.monthly, firstDue: schedule.firstDue);
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Asks the user, once, to remove a recurring installment they already have.
/// Call it when a debt is created.
Future<void> noteRecurringInstallment(AppDatabase db) async {
  final ids = [
    for (final c in await db.select(db.categories).get())
      if (c.kind == CategoryKind.expense &&
          foldName(c.name) == foldName('اقساط'))
        c.id,
  ];
  final rules =
      await (db.select(db.recurringTransactions)..where(
            (r) =>
                r.categoryId.isIn(ids) &
                r.type.equalsValue(TransactionType.expense),
          ))
          .get();
  if (rules.isEmpty) return;
  await db
      .into(db.notices)
      .insert(
        NoticesCompanion.insert(key: installmentNotice),
        mode: InsertMode.insertOrIgnore,
      );
}
