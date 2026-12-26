import 'package:financial_management/features/reports/domain/report_period.dart';
import 'package:financial_management/features/telegram/domain/send_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Saturday 5 Dey 1405.
  final now = DateTime(2026, 12, 26);
  List<String> labels(PeriodKind kind, DateTime sentUntil) => [
    for (final p in periodsToSend(kind: kind, sentUntil: sentUntil, now: now))
      p.label,
  ];

  test('lists the finished periods not sent yet', () {
    // From 1 Aban.
    expect(labels(PeriodKind.month, DateTime(2026, 10, 23)), [
      'آبان 1405',
      'آذر 1405',
    ]);
    expect(labels(PeriodKind.week, DateTime(2026, 12, 19)), [
      '1405/09/28 تا 1405/10/04',
    ]);
  });

  test('nothing is due for the running period or a clock set back', () {
    expect(labels(PeriodKind.week, now), isEmpty);
    expect(labels(PeriodKind.month, DateTime(2027, 5, 1)), isEmpty);
  });

  test('a long absence sends only the latest periods', () {
    expect(labels(PeriodKind.week, DateTime(2026, 1, 1)), hasLength(maxBacklog));
  });
}
