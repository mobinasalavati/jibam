import 'package:drift/drift.dart' show Value;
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

/// One complete month (Azar) with the given income, rent 500 and food 1000.
List<TransactionEntry> oneMonth(int income) => [
  entry(8, 1, food),
  entry(9, 500, rent),
  entry(9, 1000, food),
  if (income > 0) entry(9, income),
];

LimitSuggestion suggest(
  List<TransactionEntry> transactions, {
  int monthly = 0,
}) => suggestLimits(
  transactions: transactions,
  fixedCategoryIds: {rent},
  monthly: monthly,
  today: today,
);

void main() {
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
      entry(9, 100000),
    ], monthly: 1);
    expect(result.limits, {food: 300});
  });

  test('a month without spending counts as zero', () {
    final result = suggest([
      entry(6, 1, rent),
      entry(7, 900, food),
      entry(9, 5, rent),
      entry(9, 100000),
    ], monthly: 1);
    expect(result.limits, {food: 300, rent: 2});
  });

  test('without income there is nothing to suggest', () {
    final result = suggest(oneMonth(0), monthly: 10);
    expect(result.status, SuggestionStatus.noIncome);
    expect(result.limits, isEmpty);
  });

  test('without a monthly saving there is nothing to suggest', () {
    final result = suggest(oneMonth(1000));
    expect(result.status, SuggestionStatus.noSaving);
    expect(result.limits, isEmpty);
  });

  test('spending that leaves enough is kept', () {
    final result = suggest(oneMonth(2000), monthly: 500);
    expect(result.status, SuggestionStatus.enough);
    expect(result.limits, {rent: 500, food: 1000});
  });

  test('a shortfall is taken from the categories that are not fixed', () {
    final result = suggest(oneMonth(2000), monthly: 600);
    expect(result.status, SuggestionStatus.reachable);
    expect(result.limits, {rent: 500, food: 900});
  });

  test('no category is cut by more than 30 percent', () {
    final result = suggest(oneMonth(2000), monthly: 900);
    expect(result.status, SuggestionStatus.short);
    expect(result.limits, {rent: 500, food: 700});
    expect(result.remains, 800);
    expect(suggest(oneMonth(100), monthly: 900).remains, 0);
  });

  test('what bought a goal is no everyday spending', () {
    final bought = entry(9, 100000, food).copyWith(goalId: const Value(1));
    final result = suggest([...oneMonth(2000), bought], monthly: 500);
    expect(result.limits, {rent: 500, food: 1000});
  });

  test('very large amounts do not overflow', () {
    const big = 1000000000000;
    final result = suggest(
      [
        entry(8, 1, food),
        entry(9, big, food),
        entry(9, 2 * big),
      ],
      monthly: big + big ~/ 10,
    );
    expect(result.limits, {food: big - big ~/ 10});
  });
}
