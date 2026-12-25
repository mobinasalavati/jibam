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
  var next = nextOccurrence(
    lastGeneratedDate,
    frequency,
    startDate: startDate,
  );
  while (!next.isAfter(asOf)) {
    occurrences.add(next);
    next = nextOccurrence(next, frequency, startDate: startDate);
  }
  return occurrences;
}
