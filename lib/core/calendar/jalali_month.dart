import 'package:shamsi_date/shamsi_date.dart';

const _gregorianMonths = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// A month of the Persian (Jalali) calendar, the basis for every monthly
/// total in the app. Stored dates stay ordinary [DateTime]s.
class JalaliMonth implements Comparable<JalaliMonth> {
  const JalaliMonth(this.year, this.month);

  factory JalaliMonth.of(DateTime date) {
    final jalali = Jalali.fromDateTime(date);
    return JalaliMonth(jalali.year, jalali.month);
  }

  final int year;
  final int month;

  JalaliMonth get next =>
      month == 12 ? JalaliMonth(year + 1, 1) : JalaliMonth(year, month + 1);

  JalaliMonth get previous =>
      month == 1 ? JalaliMonth(year - 1, 12) : JalaliMonth(year, month - 1);

  /// Midnight of the first day.
  DateTime get start {
    final date = Jalali(year, month, 1).toDateTime();
    return DateTime(date.year, date.month, date.day);
  }

  /// Midnight of the first day of the following month.
  DateTime get endExclusive => next.start;

  String get name => Jalali(year, month, 1).formatter.mN;

  int get length => Jalali(year, month, 1).monthLength;

  bool contains(DateTime date) =>
      !date.isBefore(start) && date.isBefore(endExclusive);

  /// For example `دی 1405 · Dec 2026 – Jan 2027`.
  String get label {
    final from = start;
    final to = Jalali(year, month, length).toDateTime();
    final fromText = _gregorianMonths[from.month - 1];
    final toText = '${_gregorianMonths[to.month - 1]} ${to.year}';
    final gregorian = from.year == to.year
        ? '$fromText – $toText'
        : '$fromText ${from.year} – $toText';
    return '$name $year · $gregorian';
  }

  @override
  int compareTo(JalaliMonth other) =>
      year != other.year ? year - other.year : month - other.month;

  @override
  bool operator ==(Object other) =>
      other is JalaliMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => 'JalaliMonth($year, $month)';
}
