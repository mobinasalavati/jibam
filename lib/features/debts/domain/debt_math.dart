import 'dart:math';

import 'package:shamsi_date/shamsi_date.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../investments/domain/investment_labels.dart';
import 'installment_plan.dart';

/// One payment of a debt: a linked expense, or an investment's installment.
class Payment {
  const Payment({
    required this.id,
    required this.amount,
    required this.date,
    required this.note,
    required this.beforeSchedule,
    required this.isTransaction,
  });
  final int id, amount;
  final DateTime date;
  final String note;
  final bool beforeSchedule, isTransaction;
}

/// What a debt stands at. Nothing here is stored.
class DebtState {
  const DebtState({
    required this.debt,
    required this.investment,
    required this.name,
    required this.total,
    required this.date,
    required this.payments,
    required this.nextDue,
    required this.nextDueAmount,
    required this.dueByMonthEnd,
    required this.overdue,
    this.upcoming = const [],
  });
  final Debt debt;
  final Investment? investment;
  final String name;
  final int total;
  final DateTime date;

  /// Newest first.
  final List<Payment> payments;

  int get paid => payments.fold(debt.paidBefore, (sum, p) => sum + p.amount);
  int get remaining => total - paid;

  /// Installments not yet fully paid and all of them; null without a schedule.
  (int, int)? get installmentCounts {
    if (debt.installments case final text?) {
      final plan = decodePlan(text);
      var sum = 0, left = 0;
      for (final i in plan) {
        sum += i.amount;
        if (sum > paid) left++;
      }
      return (left, plan.length);
    }
    final monthly = debt.monthly;
    if (monthly == null || monthly <= 0) return null;
    int of(int amount) => (amount + monthly - 1) ~/ monthly;
    return (of(remaining), of(total));
  }

  /// The date a form shows for the schedule. A settled debt has no next one
  /// and shows the stored date.
  DateTime? get formDue => nextDue ?? debt.firstDue;

  /// The first installment not yet fully paid, and what is left of it.
  final DateTime? nextDue;
  final int nextDueAmount;

  /// What should be paid before this Jalali month ends, overdue included.
  final int dueByMonthEnd, overdue;

  /// The installments not yet paid, each with what is left of it.
  final List<Installment> upcoming;
}

/// The unpaid installments of each month, under the debt's name, from this month
/// (late ones included) to the last month that has any. Empty when none are
/// scheduled.
List<(JalaliMonth, List<(String, Installment)>)> installmentMonths(
  List<DebtState> states,
  DateTime now, {
  String Function(DebtState)? label,
}) {
  final current = JalaliMonth.of(now);
  final byMonth = <JalaliMonth, List<(String, Installment)>>{};
  for (final state in states) {
    for (final i in state.upcoming) {
      var month = JalaliMonth.of(i.date);
      if (month.compareTo(current) < 0) month = current;
      byMonth.putIfAbsent(month, () => []).add((label?.call(state) ?? state.name, i));
    }
  }
  if (byMonth.isEmpty) return const [];
  for (final list in byMonth.values) {
    list.sort((a, b) => a.$2.date.compareTo(b.$2.date));
  }
  final last = byMonth.keys.reduce((a, b) => a.compareTo(b) > 0 ? a : b);
  return [
    for (var m = current; m.compareTo(last) <= 0; m = m.next)
      (m, byMonth[m] ?? const []),
  ];
}

/// How far ahead installments are listed: fifty years, so that a tiny one on a
/// huge debt is not listed millions of times.
const _listed = 600;

/// How many days before its day an installment is brought to the user's eye.
const reminderDays = 5;

/// The debts whose next installment is near or late, the most pressing first,
/// each with the days left to it (negative when it has passed).
List<(DebtState, int)> reminders(List<DebtState> states, DateTime now) => [
  for (final state in states)
    if (state.nextDue case final due?)
      if (daysUntil(due, now) case final left when left <= reminderDays)
        (state, left),
]..sort((a, b) => a.$2.compareTo(b.$2));

/// Days from [now] to [due]; negative when it has passed.
int daysUntil(DateTime due, DateTime now) {
  // In UTC, where every day is as long as the next.
  DateTime day(DateTime d) => DateTime.utc(d.year, d.month, d.day);
  return day(due).difference(day(now)).inDays;
}

/// How many of [count] installments starting on [first] had their day before
/// today.
int installmentsPassed(DateTime first, DateTime now, int count) {
  final today = DateTime(now.year, now.month, now.day);
  final from = Jalali.fromDateTime(first);
  final to = Jalali.fromDateTime(today);
  final months = (to.year - from.year) * 12 + to.month - from.month;
  final passed = months < 0
      ? 0
      : months + (dueDate(first, months).isBefore(today) ? 1 : 0);
  return passed.clamp(0, count);
}

/// [first] moved [index] Jalali months ahead, on its day of the month or the
/// last day of a shorter month.
DateTime dueDate(DateTime first, int index) {
  final from = Jalali.fromDateTime(first);
  final months = from.year * 12 + from.month - 1 + index;
  final month = JalaliMonth(months ~/ 12, months % 12 + 1);
  final start = month.start;
  final day = from.day > month.length ? month.length : from.day;
  return DateTime(start.year, start.month, start.day + day - 1);
}

List<DebtState> debtStates({
  required List<Debt> debts,
  required List<Investment> investments,
  required List<TransactionEntry> transactions,
  required List<InvestmentPayment> payments,
  required DateTime now,
}) {
  final byId = {for (final i in investments) i.id: i};
  final paid = <int, List<Payment>>{};
  for (final t in transactions) {
    final debtId = t.debtId;
    if (debtId == null || t.type != TransactionType.expense) continue;
    paid
        .putIfAbsent(debtId, () => [])
        .add(
          Payment(
            id: t.id,
            amount: t.amount,
            date: t.date,
            note: t.note,
            beforeSchedule: t.beforeSchedule ?? false,
            isTransaction: true,
          ),
        );
  }
  for (final p in payments) {
    paid
        .putIfAbsent(p.debtId, () => [])
        .add(
          Payment(
            id: p.id,
            amount: p.amount,
            date: p.date,
            note: p.note,
            beforeSchedule: p.beforeSchedule ?? false,
            isTransaction: false,
          ),
        );
  }
  final states = <DebtState>[];
  for (final debt in debts) {
    final investment = byId[debt.investmentId];
    final own = paid[debt.id] ?? [];
    own.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });
    final String name;
    final int total;
    final DateTime date;
    if (debt.kind == DebtKind.investment) {
      if (investment == null) continue;
      name = itemLabel(
        investment.kind,
        investment.coinType,
        investment.coinSoot,
        investment.name,
      );
      total = investment.amount;
      date = investment.date;
    } else {
      name = debt.name;
      total = debt.total ?? 0;
      date = debt.date ?? now;
    }
    states.add(_state(debt, investment, name, total, date, own, now));
  }
  return states;
}

DebtState _state(
  Debt debt,
  Investment? investment,
  String name,
  int total,
  DateTime date,
  List<Payment> payments,
  DateTime now,
) {
  DateTime? nextDue;
  var nextDueAmount = 0, dueByMonthEnd = 0, overdue = 0;
  final upcoming = <Installment>[];
  final monthly = debt.monthly;
  final first = debt.firstDue;
  if (debt.installments case final text?) {
    // Payments cover the installments in order, whenever they were made.
    final paid = payments.fold(debt.paidBefore, (sum, p) => sum + p.amount);
    final today = DateTime(now.year, now.month, now.day);
    final monthEnd = JalaliMonth.of(today).endExclusive;
    var sum = 0, beforeToday = 0, byMonthEnd = 0;
    for (final i in decodePlan(text)) {
      sum += i.amount;
      if (sum > paid) {
        upcoming.add((date: i.date, amount: min<int>(i.amount, sum - paid)));
      }
      if (i.date.isBefore(today)) beforeToday = sum;
      if (i.date.isBefore(monthEnd)) byMonthEnd = sum;
      if (nextDue == null && sum > paid) {
        nextDue = i.date;
        nextDueAmount = sum - paid;
      }
    }
    overdue = max(0, beforeToday - paid);
    dueByMonthEnd = max(0, byMonthEnd - paid);
  } else if (monthly != null && monthly > 0 && first != null) {
    var scheduled = total - debt.paidBefore;
    var covered = 0;
    for (final p in payments) {
      if (p.beforeSchedule) {
        scheduled -= p.amount;
      } else {
        covered += p.amount;
      }
    }
    final count = scheduled <= 0 ? 0 : (scheduled + monthly - 1) ~/ monthly;
    int sumOf(int installments) =>
        min(installments.clamp(0, count) * monthly, max(scheduled, 0));

    final from = Jalali.fromDateTime(first);
    final to = Jalali.fromDateTime(now);
    final months = (to.year - from.year) * 12 + to.month - from.month;
    final passed = installmentsPassed(first, now, count);
    overdue = max(0, sumOf(passed) - covered);
    dueByMonthEnd = max(0, sumOf(months + 1) - covered);

    final next = covered ~/ monthly;
    for (var k = next; k < min<int>(count, next + _listed); k++) {
      final left = sumOf(k + 1) - max<int>(covered, sumOf(k));
      if (left > 0) upcoming.add((date: dueDate(first, k), amount: left));
    }
    if (next < count && scheduled > covered) {
      nextDue = dueDate(first, next);
      nextDueAmount = sumOf(next + 1) - covered;
    }
  }
  return DebtState(
    debt: debt,
    investment: investment,
    name: name,
    total: total,
    date: date,
    payments: payments,
    nextDue: nextDue,
    nextDueAmount: nextDueAmount,
    dueByMonthEnd: dueByMonthEnd,
    overdue: overdue,
    upcoming: upcoming,
  );
}
