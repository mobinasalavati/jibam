import '../../../core/calendar/jalali_month.dart';

/// The finished months after [lastSent], oldest first. Empty when the clock
/// was set back and [lastSent] lies in the future.
List<JalaliMonth> monthsToSend({
  required JalaliMonth lastSent,
  required DateTime now,
}) {
  final current = JalaliMonth.of(now);
  return [
    for (var m = lastSent.next; m.compareTo(current) < 0; m = m.next) m,
  ];
}
