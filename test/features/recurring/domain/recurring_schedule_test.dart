import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/recurring/domain/recurring_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('dueOccurrences', () {
    test('daily: returns one date per day strictly after lastGeneratedDate up to asOf', () {
      final result = dueOccurrences(
        lastGeneratedDate: DateTime(2026, 1, 1),
        asOf: DateTime(2026, 1, 4),
        frequency: RecurrenceFrequency.daily,
      );
      expect(result, [
        DateTime(2026, 1, 2),
        DateTime(2026, 1, 3),
        DateTime(2026, 1, 4),
      ]);
    });

    test('weekly: steps by 7 days', () {
      final result = dueOccurrences(
        lastGeneratedDate: DateTime(2026, 1, 1),
        asOf: DateTime(2026, 1, 22),
        frequency: RecurrenceFrequency.weekly,
      );
      expect(result, [
        DateTime(2026, 1, 8),
        DateTime(2026, 1, 15),
        DateTime(2026, 1, 22),
      ]);
    });

    test('monthly: preserves day-of-month across month boundaries, clamping to the shorter month', () {
      final result = dueOccurrences(
        lastGeneratedDate: DateTime(2026, 1, 31),
        asOf: DateTime(2026, 4, 1),
        frequency: RecurrenceFrequency.monthly,
      );
      // Jan 31 clamps to Feb 28 (2026 is not a leap year), then to Mar 28
      // (28 <= days in March), then Apr 28 is past asOf and excluded.
      expect(result, [DateTime(2026, 2, 28), DateTime(2026, 3, 28)]);
    });

    test('monthly: clamps Jan 31 to Feb 29 in a leap year', () {
      final result = dueOccurrences(
        lastGeneratedDate: DateTime(2024, 1, 31),
        asOf: DateTime(2024, 2, 29),
        frequency: RecurrenceFrequency.monthly,
      );
      expect(result, [DateTime(2024, 2, 29)]);
    });

    test('monthly: rolls over a year boundary', () {
      final result = dueOccurrences(
        lastGeneratedDate: DateTime(2026, 12, 15),
        asOf: DateTime(2027, 1, 15),
        frequency: RecurrenceFrequency.monthly,
      );
      expect(result, [DateTime(2027, 1, 15)]);
    });

    test('yearly: steps by 1 year', () {
      final result = dueOccurrences(
        lastGeneratedDate: DateTime(2024, 6, 1),
        asOf: DateTime(2026, 6, 1),
        frequency: RecurrenceFrequency.yearly,
      );
      expect(result, [DateTime(2025, 6, 1), DateTime(2026, 6, 1)]);
    });

    test('returns an empty list when nothing is due yet', () {
      final result = dueOccurrences(
        lastGeneratedDate: DateTime(2026, 1, 1),
        asOf: DateTime(2026, 1, 1),
        frequency: RecurrenceFrequency.daily,
      );
      expect(result, isEmpty);
    });
  });
}
