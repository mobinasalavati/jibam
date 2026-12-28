import 'package:financial_management/core/calendar/jalali_month.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/budget/domain/limit_suggestion.dart';
import 'package:flutter_test/flutter_test.dart';

const rent = 1;
const food = 2;

// 1405/10/05, so Aban (8) and Azar (9) are complete once Mehr has data.
final today = DateTime(2026, 12, 26);

var _id = 0;

/// A transaction in the middle of the Jalali month [month] of 1405.
TransactionEntry entry(int month, int amount, [int? category]) {
  return TransactionEntry(
    id: _id++,
    amount: amount,
    date: JalaliMonth(1405, month).start.add(const Duration(days: 14)),
    accountId: 1,
    categoryId: category,
    note: '',
    type: category == null ? TransactionType.income : TransactionType.expense,
  );
}

Goal goal(int id, int target, JalaliMonth month) => Goal(
  id: id,
  name: '$id',
  targetAmount: target,
  savedAmount: 0,
  countsInvestments: false,
  targetDate: month.start.add(const Duration(days: 14)),
);

/// One complete month (Azar) with the given income, rent 500 and food 1000.
List<TransactionEntry> oneMonth(int income) => [
  entry(8, 1, food),
  entry(9, 500, rent),
  entry(9, 1000, food),
  if (income > 0) entry(9, income),
];

LimitSuggestion suggest(
  List<TransactionEntry> transactions, {
  List<Goal> goals = const [],
}) => suggestLimits(
  transactions: transactions,
  fixedCategoryIds: {rent},
  goals: goals,
  today: today,
);

void main() {
  // Due this month, so its whole amount is required per month.
  Goal due(int amount) => goal(1, amount, const JalaliMonth(1405, 10));

  test('needs a finished month after the first one', () {
    final result = suggest([entry(9, 100, food), entry(10, 100, food)]);
    expect(result.status, SuggestionStatus.noCompleteMonth);
    expect(result.limits, isEmpty);
  });

  test('uses only the latest three complete months', () {
    final result = suggest([
      entry(4, 1, food),
      entry(5, 9000, food),
      entry(6, 9000, food),
      entry(7, 300, food),
      entry(8, 300, food),
      entry(9, 300, food),
    ]);
    expect(result.limits, {food: 300});
  });

  test('a month without spending counts as zero', () {
    final result = suggest([
      entry(6, 1, rent),
      entry(7, 900, food),
      entry(9, 5, rent),
    ]);
    expect(result.limits, {food: 300, rent: 2});
  });

  test('without income the averages are suggested', () {
    final result = suggest(oneMonth(0), goals: [due(10)]);
    expect(result.status, SuggestionStatus.noIncome);
    expect(result.limits, {rent: 500, food: 1000});
  });

  test('without an active goal the averages are suggested', () {
    final result = suggest(oneMonth(1000));
    expect(result.status, SuggestionStatus.noActiveGoal);
    expect(result.limits, {rent: 500, food: 1000});
    expect(result.spendingExceedsIncome, isTrue);
  });

  test('a goal already covered changes nothing', () {
    final result = suggest(oneMonth(2000), goals: [due(500)]);
    expect(result.status, SuggestionStatus.reachable);
    expect(result.limits, {rent: 500, food: 1000});
  });

  test('a deficit is taken from the categories that are not fixed', () {
    final result = suggest(oneMonth(2000), goals: [due(600)]);
    expect(result.status, SuggestionStatus.reachable);
    expect(result.limits, {rent: 500, food: 900});
  });

  test('no category is cut by more than 30 percent', () {
    final result = suggest(oneMonth(2000), goals: [due(900)]);
    expect(result.status, SuggestionStatus.unreachable);
    expect(result.limits, {rent: 500, food: 700});
    // 800 a month with the cuts: 900 takes two months.
    expect(result.achievable, {1: const JalaliMonth(1405, 11)});
  });

  test('later goals are filled after earlier ones', () {
    final result = suggest(
      oneMonth(2000),
      goals: [
        goal(2, 1600, const JalaliMonth(1405, 11)),
        due(900),
      ],
    );
    expect(result.achievable, {
      1: const JalaliMonth(1405, 11),
      2: const JalaliMonth(1406, 1),
    });
  });

  test('goals that are all met in time stay reachable', () {
    // 800 due now and 800 in ten months: the required sum is above the
    // capacity of 800, yet filling them in order meets both dates.
    final result = suggest(
      oneMonth(2000),
      goals: [due(800), goal(2, 800, const JalaliMonth(1406, 8))],
    );
    expect(result.status, SuggestionStatus.reachable);
    expect(result.achievable, isEmpty);
  });

  test('with no capacity there is no achievable date', () {
    final result = suggest(oneMonth(100), goals: [due(10)]);
    expect(result.status, SuggestionStatus.unreachable);
    expect(result.noAchievableDate, isTrue);
  });

  test('a date centuries away is not given', () {
    final result = suggest(oneMonth(1201), goals: [due(1000000000000)]);
    expect(result.noAchievableDate, isTrue);
    expect(result.achievable, isEmpty);
  });

  test('very large amounts do not overflow', () {
    const big = 1000000000000;
    final result = suggest(
      [
        entry(8, 1, food),
        entry(9, big, food),
        entry(9, 2 * big),
      ],
      goals: [due(big + big ~/ 10)],
    );
    expect(result.limits, {food: big - big ~/ 10});
  });
}
