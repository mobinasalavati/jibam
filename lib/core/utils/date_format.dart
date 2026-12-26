import 'package:shamsi_date/shamsi_date.dart';

String _twoDigits(int value) => value.toString().padLeft(2, '0');

/// The Jalali date with the Gregorian date beside it,
/// e.g. `1405/10/05 · 2026/12/26`.
String formatDate(DateTime date) =>
    '${formatJalaliDate(date)}'
    ' · ${date.year}/${_twoDigits(date.month)}/${_twoDigits(date.day)}';

/// The Jalali date alone, e.g. `1405/10/05`, for places with little room.
String formatJalaliDate(DateTime date) {
  final jalali = Jalali.fromDateTime(date);
  return '${jalali.year}/${_twoDigits(jalali.month)}/${_twoDigits(jalali.day)}';
}

/// `امروز` or `دیروز` for those two days, [formatDate] for any other.
String formatDayLabel(DateTime date, {DateTime? now}) {
  final today = now ?? DateTime.now();
  bool sameDay(DateTime other) =>
      date.year == other.year &&
      date.month == other.month &&
      date.day == other.day;
  if (sameDay(today)) return 'امروز';
  if (sameDay(DateTime(today.year, today.month, today.day - 1))) return 'دیروز';
  return formatDate(date);
}
