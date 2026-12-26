import 'package:financial_management/core/calendar/jalali_month.dart';
import 'package:financial_management/features/telegram/domain/send_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // 2026-12-26 is in Dey 1405.
  final now = DateTime(2026, 12, 26);

  test('lists every completed month not sent yet, oldest first', () {
    expect(monthsToSend(lastSent: const JalaliMonth(1405, 7), now: now), const [
      JalaliMonth(1405, 8),
      JalaliMonth(1405, 9),
    ]);
  });

  test('sends nothing when the last sent month is current or in the future', () {
    for (final lastSent in const [
      JalaliMonth(1405, 9),
      JalaliMonth(1405, 10),
      JalaliMonth(1410, 1),
    ]) {
      expect(monthsToSend(lastSent: lastSent, now: now), isEmpty);
    }
  });
}
