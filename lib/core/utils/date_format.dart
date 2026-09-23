/// Formats [date] as a zero-padded `yyyy/MM/dd` string, e.g. `2026/09/03`.
String formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}/$month/$day';
}
