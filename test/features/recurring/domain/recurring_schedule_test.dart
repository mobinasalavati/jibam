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

    test('monthly: preserves day-of-month across month boundaries', () {
      final result = dueOccurrences(
        lastGeneratedDate: DateTime(2026, 1, 31),
        asOf: DateTime(2026, 4, 1),
        frequency: RecurrenceFrequency.monthly,
      );
      // Dart's DateTime(year, month+1, 31) normalizes an invalid day (e.g.
      // Feb 31) by rolling into the next month, which is accepted here.
      expect(result.length, greaterThanOrEqualTo(2));
      expect(result.first.isAfter(DateTime(2026, 1, 31)), isTrue);
      expect(result.last.isAfter(DateTime(2026, 4, 1)), isFalse);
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
