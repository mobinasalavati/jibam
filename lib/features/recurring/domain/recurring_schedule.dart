import '../../../core/database/database.dart';

DateTime nextOccurrence(DateTime date, RecurrenceFrequency frequency) {
  switch (frequency) {
    case RecurrenceFrequency.daily:
      return date.add(const Duration(days: 1));
    case RecurrenceFrequency.weekly:
      return date.add(const Duration(days: 7));
    case RecurrenceFrequency.monthly:
      return _clampedMonthlyOccurrence(date);
    case RecurrenceFrequency.yearly:
      return DateTime(date.year + 1, date.month, date.day);
  }
}

/// Advances one month, clamping to the last day of the target month when
/// the current day-of-month doesn't exist there (e.g. Jan 31 -> Feb 28).
/// Note: once a short month forces a clamp, the day-of-month does not
/// recover back to the original in later, longer months (e.g. a day-31
/// recurrence becomes day-28 from February onward) — an accepted V1
/// limitation rather than a bug to fix here.
DateTime _clampedMonthlyOccurrence(DateTime date) {
  final firstOfNextMonth = DateTime(date.year, date.month + 1, 1);
  final daysInNextMonth = DateTime(
    firstOfNextMonth.year,
    firstOfNextMonth.month + 1,
    0,
  ).day;
  final day = date.day > daysInNextMonth ? daysInNextMonth : date.day;
  return DateTime(firstOfNextMonth.year, firstOfNextMonth.month, day);
}

List<DateTime> dueOccurrences({
  required DateTime lastGeneratedDate,
  required DateTime asOf,
  required RecurrenceFrequency frequency,
}) {
  final occurrences = <DateTime>[];
  var next = nextOccurrence(lastGeneratedDate, frequency);
  while (!next.isAfter(asOf)) {
    occurrences.add(next);
    next = nextOccurrence(next, frequency);
  }
  return occurrences;
}
