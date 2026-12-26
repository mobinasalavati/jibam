import '../../../core/calendar/jalali_month.dart';
import '../../reports/domain/report_period.dart';

/// The most finished periods sent at once after a long absence.
const maxBacklog = 4;

/// The finished periods from [sentUntil] on, oldest first. Empty when the
/// clock was set back and [sentUntil] lies ahead.
List<ReportPeriod> periodsToSend({
  required PeriodKind kind,
  required DateTime sentUntil,
  required DateTime now,
}) {
  final due = <ReportPeriod>[];
  for (
    var period = ReportPeriod.of(kind, sentUntil);
    !period.endExclusive.isAfter(now);
    period = period.next
  ) {
    due.add(period);
  }
  return due.length > maxBacklog
      ? due.sublist(due.length - maxBacklog)
      : due;
}

/// The finished months after [lastSent], for the monthly backup file.
List<JalaliMonth> monthsToSend({
  required JalaliMonth lastSent,
  required DateTime now,
}) {
  final current = JalaliMonth.of(now);
  return [
    for (var m = lastSent.next; m.compareTo(current) < 0; m = m.next) m,
  ];
}
