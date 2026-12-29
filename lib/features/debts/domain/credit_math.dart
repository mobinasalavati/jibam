import 'dart:math';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/utils/currency_format.dart';
import 'debt_math.dart';
import 'installment_plan.dart';

/// How much of a purchase of [price] goes on credit: [chosen], or as much as
/// [available] covers. A share too small for four installments is none.
int creditShare(int price, int available, {int? chosen}) {
  final share = max(0, min(price, chosen ?? available));
  return share < 4 * moneyStep ? 0 : share;
}

/// The credit a purchase still takes. Payments go to its cash part first.
int creditUsed(DebtState s) =>
    max(0, min(s.remaining, s.total - s.debt.cashPart));

/// What is left of a service's [limit] under its [purchases].
int creditAvailable(int limit, Iterable<DebtState> purchases) =>
    max(0, limit - purchases.fold(0, (sum, s) => sum + creditUsed(s)));

/// The four installments of a purchase made on [date], [credit] of its [price]
/// on credit. The first is due that day and carries the cash part and the
/// remainder of the division; the others are due at the end of a month.
List<Installment> creditSchedule(
  DateTime date, {
  required int price,
  required int credit,
}) {
  if (credit <= 0) return const [];
  // To the hundredth even in toman, so that the four are alike.
  final quarter = credit ~/ 4;
  final day = DateTime(date.year, date.month, date.day);
  var month = JalaliMonth.of(day);
  // From the 16th on, this month's end is too close to count.
  if (day.difference(month.start).inHours >= 15 * 24 - 12) month = month.next;
  final rows = [(date: day, amount: price - 3 * quarter)];
  for (var i = 0; i < 3; i++) {
    final start = month.start;
    rows.add((
      date: DateTime(start.year, start.month, start.day + month.length - 1),
      amount: quarter,
    ));
    month = month.next;
  }
  return rows;
}
