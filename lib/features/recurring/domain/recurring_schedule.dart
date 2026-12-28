import 'package:shamsi_date/shamsi_date.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';

/// The occurrence that follows [last] for a rule that starts on [startDate].
/// It is always after the day of [startDate].
///
/// Monthly and yearly rules follow the Jalali calendar: the result is in a
/// later Jalali month (or year) than [last], on [startDate]'s Jalali day,
/// clamped to the month length. So a clamp in a short month does not stick,
/// and a rule last generated on another cadence is never charged twice in
/// the same month.
DateTime nextOccurrence(
  DateTime last,
  RecurrenceFrequency frequency, {
  required DateTime startDate,
}) {
  switch (frequency) {
    case RecurrenceFrequency.daily:
      return _nextByDays(last, 1, startDate);
    case RecurrenceFrequency.weekly:
      return _nextByDays(last, 7, startDate);
    case RecurrenceFrequency.monthly:
      final anchorDay = Jalali.fromDateTime(startDate).day;
      var month = JalaliMonth.of(last).next;
      var result = _dayOf(month, anchorDay);
      while (!_isAfterDay(result, startDate)) {
        month = month.next;
        result = _dayOf(month, anchorDay);
      }
      return result;
    case RecurrenceFrequency.yearly:
      final anchor = Jalali.fromDateTime(startDate);
      var year = Jalali.fromDateTime(last).year + 1;
      var result = _dayOf(JalaliMonth(year, anchor.month), anchor.day);
      while (!_isAfterDay(result, startDate)) {
        year++;
        result = _dayOf(JalaliMonth(year, anchor.month), anchor.day);
      }
      return result;
  }
}

DateTime _nextByDays(DateTime last, int days, DateTime startDate) {
  var next = last.add(Duration(days: days));
  // A start date moved ahead restarts the cadence from it.
  if (!_isAfterDay(next, startDate)) {
    next = startDate.add(Duration(days: days));
  }
  return next;
}

DateTime _dayOf(JalaliMonth month, int day) {
  final clamped = day > month.length ? month.length : day;
  return month.start.add(Duration(days: clamped - 1));
}

bool _isAfterDay(DateTime date, DateTime other) => DateTime(
  date.year,
  date.month,
  date.day,
).isAfter(DateTime(other.year, other.month, other.day));

List<DateTime> dueOccurrences({
  required DateTime lastGeneratedDate,
  required DateTime startDate,
  required DateTime asOf,
  required RecurrenceFrequency frequency,
}) {
  final occurrences = <DateTime>[];
  var next = nextOccurrence(lastGeneratedDate, frequency, startDate: startDate);
  while (!next.isAfter(asOf)) {
    occurrences.add(next);
    next = nextOccurrence(next, frequency, startDate: startDate);
  }
  return occurrences;
}

/// A calendar day as one number, which no time zone can move.
int dayKey(DateTime date) => date.year * 10000 + date.month * 100 + date.day;

DateTime dayOfKey(int key) =>
    DateTime(key ~/ 10000, key ~/ 100 % 100, key % 100);

/// What one rule may fall on only once: its Jalali month or year, or its day.
int _periodOf(DateTime date, RecurrenceFrequency frequency) {
  switch (frequency) {
    case RecurrenceFrequency.daily:
    case RecurrenceFrequency.weekly:
      return dayKey(date);
    case RecurrenceFrequency.monthly:
      final j = Jalali.fromDateTime(date);
      return j.year * 100 + j.month;
    case RecurrenceFrequency.yearly:
      return Jalali.fromDateTime(date).year;
  }
}

/// The days [rule] comes due after those already generated, up to [until].
/// A period that one of the [taken] days is in gets no second one.
List<DateTime> scheduleDays(
  RecurringTransaction rule,
  Iterable<DateTime> taken, {
  required DateTime until,
}) {
  final start = dayOfKey(dayKey(rule.startDate));
  final last = dayOfKey(dayKey(rule.lastGeneratedDate));
  final end = dayKey(until);
  final used = {for (final day in taken) _periodOf(day, rule.frequency)};
  final days = <DateTime>[];
  var next = rule.startIsDue && last.isBefore(start)
      ? start
      : nextOccurrence(last, rule.frequency, startDate: start);
  while (dayKey(next) <= end) {
    final day = dayOfKey(dayKey(next));
    if (used.add(_periodOf(day, rule.frequency))) days.add(day);
    next = nextOccurrence(day, rule.frequency, startDate: start);
  }
  return days;
}

/// A recurring cost that is neither paid nor set aside.
class UnpaidDue {
  const UnpaidDue(this.rule, this.day, this.amount);
  final RecurringTransaction rule;
  final DateTime day;
  final int amount;
}

/// The unpaid costs up to [until], oldest first: those kept in [dues] without
/// a payment, and those the schedules will bring.
List<UnpaidDue> unpaidDues({
  required List<RecurringTransaction> rules,
  required List<RecurringDue> dues,
  required Set<int> paidDueIds,
  required DateTime until,
}) {
  final end = dayKey(until);
  final result = <UnpaidDue>[];
  for (final rule in rules) {
    if (rule.type != TransactionType.expense) continue;
    final own = [
      for (final due in dues)
        if (due.recurringId == rule.id) due,
    ];
    for (final due in own) {
      if (due.skipped || paidDueIds.contains(due.id) || due.day > end) continue;
      result.add(UnpaidDue(rule, dayOfKey(due.day), due.amount));
    }
    final taken = [for (final due in own) dayOfKey(due.day)];
    for (final day in scheduleDays(rule, taken, until: until)) {
      result.add(UnpaidDue(rule, day, rule.amount));
    }
  }
  return result..sort((a, b) => a.day.compareTo(b.day));
}
