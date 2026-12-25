import 'package:shamsi_date/shamsi_date.dart';

String _twoDigits(int value) => value.toString().padLeft(2, '0');

/// The Jalali date with the Gregorian date beside it,
/// e.g. `1405/10/05 · 2026/12/26`.
String formatDate(DateTime date) {
  final jalali = Jalali.fromDateTime(date);
  return '${jalali.year}/${_twoDigits(jalali.month)}/${_twoDigits(jalali.day)}'
      ' · ${date.year}/${_twoDigits(date.month)}/${_twoDigits(date.day)}';
}
