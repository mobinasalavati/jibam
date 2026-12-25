import 'package:financial_management/core/utils/date_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('shows the Jalali date first and the Gregorian date beside it', () {
    expect(formatDate(DateTime(2026, 12, 26)), '1405/10/05 · 2026/12/26');
  });

  test('zero-pads single-digit months and days in both calendars', () {
    expect(formatDate(DateTime(2026, 3, 21)), '1405/01/01 · 2026/03/21');
  });
}
