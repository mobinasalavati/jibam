import 'package:shamsi_date/shamsi_date.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/utils/date_format.dart';

enum PeriodKind { day, week, month, season, year }

const periodNames = {
  PeriodKind.day: 'روز',
  PeriodKind.week: 'هفته',
  PeriodKind.month: 'ماه',
  PeriodKind.season: 'فصل',
  PeriodKind.year: 'سال',
};

const seasonNames = ['بهار', 'تابستان', 'پاییز', 'زمستان'];
const weekDayNames = ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'];

/// One bar or point of a trend chart.
class Bucket {
  const Bucket(this.label, this.title, this.start, this.endExclusive);

  /// Short, for the axis.
  final String label;

  /// In full, for a touched bar.
  final String title;
  final DateTime start;
  final DateTime endExclusive;

  bool contains(DateTime date) =>
      !date.isBefore(start) && date.isBefore(endExclusive);
}

DateTime _day(DateTime date, [int plus = 0]) =>
    DateTime(date.year, date.month, date.day + plus);

/// Whole days from [from] up to [to].
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// A day, a Saturday-first week, or a Jalali month, season or year.
class ReportPeriod {
  const ReportPeriod._(this.kind, this.start, this.endExclusive);

  factory ReportPeriod.of(PeriodKind kind, DateTime date) {
    final day = _day(date);
    final month = JalaliMonth.of(day);
    switch (kind) {
      case PeriodKind.day:
        return ReportPeriod._(kind, day, _day(day, 1));
      case PeriodKind.week:
        final start = _day(day, -((day.weekday + 1) % 7));
        return ReportPeriod._(kind, start, _day(start, 7));
      case PeriodKind.month:
        return ReportPeriod._(kind, month.start, month.endExclusive);
      case PeriodKind.season:
        final first = JalaliMonth(month.year, (month.month - 1) ~/ 3 * 3 + 1);
        return ReportPeriod._(kind, first.start, first.next.next.next.start);
      case PeriodKind.year:
        return ReportPeriod._(
          kind,
          JalaliMonth(month.year, 1).start,
          JalaliMonth(month.year + 1, 1).start,
        );
    }
  }

  final PeriodKind kind;
  final DateTime start;
  final DateTime endExclusive;

  ReportPeriod get previous => ReportPeriod.of(kind, _day(start, -1));
  ReportPeriod get next => ReportPeriod.of(kind, endExclusive);
  int get days => daysBetween(start, endExclusive);

  bool contains(DateTime date) =>
      !date.isBefore(start) && date.isBefore(endExclusive);

  String get label {
    final jalali = Jalali.fromDateTime(start);
    return switch (kind) {
      PeriodKind.day => formatJalaliDate(start),
      PeriodKind.week =>
        '${formatJalaliDate(start)} تا '
            '${formatJalaliDate(_day(endExclusive, -1))}',
      PeriodKind.month => '${jalali.formatter.mN} ${jalali.year}',
      PeriodKind.season =>
        '${seasonNames[(jalali.month - 1) ~/ 3]} ${jalali.year}',
      PeriodKind.year => 'سال ${jalali.year}',
    };
  }

  /// The Gregorian dates of the period.
  String get gregorian {
    String date(DateTime d) =>
        '${d.year}/${d.month.toString().padLeft(2, '0')}/'
        '${d.day.toString().padLeft(2, '0')}';
    return kind == PeriodKind.day
        ? date(start)
        : '${date(start)} – ${date(_day(endExclusive, -1))}';
  }

  /// Days of a week or month, months of a season or year; none for a day.
  List<Bucket> get buckets {
    switch (kind) {
      case PeriodKind.day:
        return const [];
      case PeriodKind.week:
      case PeriodKind.month:
        return [
          for (var i = 0; i < days; i++)
            Bucket(
              kind == PeriodKind.week ? weekDayNames[i] : '${i + 1}',
              formatJalaliDate(_day(start, i)),
              _day(start, i),
              _day(start, i + 1),
            ),
        ];
      case PeriodKind.season:
      case PeriodKind.year:
        final result = <Bucket>[];
        for (
          var month = JalaliMonth.of(start);
          month.start.isBefore(endExclusive);
          month = month.next
        ) {
          result.add(
            Bucket(
              kind == PeriodKind.season ? month.name : '${month.month}',
              '${month.name} ${month.year}',
              month.start,
              month.endExclusive,
            ),
          );
        }
        return result;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is ReportPeriod && other.kind == kind && other.start == start;

  @override
  int get hashCode => Object.hash(kind, start);
}
