import 'package:financial_management/core/calendar/jalali_month.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('knows the Jalali month of a date, its bounds and its label', () {
    final dey = JalaliMonth.of(DateTime(2026, 12, 26));

    expect((dey.year, dey.month), (1405, 10));
    expect(dey.start, DateTime(2026, 12, 22));
    expect(dey.endExclusive, DateTime(2027, 1, 21));
    expect(dey.label, 'دی 1405 · Dec 2026 – Jan 2027');
  });

  test('shows the Gregorian year once when the month stays in one year', () {
    expect(JalaliMonth(1405, 1).label, 'فروردین 1405 · Mar – Apr 2026');
  });

  test('handles leap years and year boundaries', () {
    expect(JalaliMonth(1403, 12).length, 30);
    expect(JalaliMonth(1405, 12).length, 29);
    expect(JalaliMonth(1405, 12).next, JalaliMonth(1406, 1));
    expect(JalaliMonth(1406, 1).previous, JalaliMonth(1405, 12));
  });

  test('orders months and contains only its own dates', () {
    final dey = JalaliMonth(1405, 10);

    expect(dey.compareTo(JalaliMonth(1405, 9)), greaterThan(0));
    expect(dey.compareTo(JalaliMonth(1406, 1)), lessThan(0));
    expect(dey.contains(DateTime(2026, 12, 22)), isTrue);
    expect(dey.contains(DateTime(2027, 1, 20, 23, 59)), isTrue);
    expect(dey.contains(DateTime(2026, 12, 21, 23, 59)), isFalse);
    expect(dey.contains(DateTime(2027, 1, 21)), isFalse);
  });
}
