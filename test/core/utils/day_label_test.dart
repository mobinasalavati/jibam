import 'package:financial_management/core/utils/date_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 26, 1);

  test('names today regardless of the time of day', () {
    expect(formatDayLabel(DateTime(2026, 12, 26, 23, 59), now: now), 'امروز');
  });

  test('names yesterday across midnight', () {
    expect(formatDayLabel(DateTime(2026, 12, 25, 23), now: now), 'دیروز');
  });

  test('falls back to both calendar dates for other days', () {
    final date = DateTime(2026, 12, 24);
    expect(formatDayLabel(date, now: now), formatDate(date));
    final tomorrow = DateTime(2026, 12, 27);
    expect(formatDayLabel(tomorrow, now: now), formatDate(tomorrow));
  });
}
