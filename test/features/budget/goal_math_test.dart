import 'package:financial_management/core/calendar/jalali_month.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/budget/domain/goal_math.dart';
import 'package:financial_management/features/debts/domain/debt_math.dart';
import 'package:financial_management/features/investments/domain/valuation.dart';
import 'package:financial_management/features/investments/domain/holdings.dart';
import 'package:flutter_test/flutter_test.dart';

Goal goal(
  DateTime date, {
  int target = 10,
  int saved = 0,
  bool counts = false,
}) => Goal(
  isBig: true,
  stars: 1,
  id: 1,
  name: 'خانه',
  targetAmount: target,
  savedAmount: saved,
  targetDate: date,
  countsInvestments: counts,
  salePending: false,
);

void main() {
  // 1405/10/05.
  final today = DateTime(2026, 12, 26, 15);

  test('every goal that counts them gets the investments added', () {
    final goals = [
      goal(DateTime(2027), saved: 1, counts: true),
      goal(DateTime(2027), saved: 2),
      goal(DateTime(2027), saved: 3, counts: true),
    ];
    expect(
      [for (final g in withInvestments(goals, 100)) g.savedAmount],
      [101, 2, 103],
    );
  });

  test('what is still owed on installments is not yet savings', () {
    Investment bought(int id, int amount) => Investment(
      id: id,
      amount: amount,
      date: DateTime(2026, 10, 1),
      kind: InvestmentKind.goldMelted,
      name: '',
      note: '',
    );
    final debt = Debt(
      cashPart: 0,
      id: 1,
      kind: DebtKind.investment,
      name: 'سکه',
      total: 500,
      date: DateTime(2026, 10, 1),
      paidBefore: 200,
      investmentId: 2,
    );
    final states = debtStates(
      debts: [debt],
      investments: [bought(1, 1000), bought(2, 500)],
      transactions: const [],
      payments: const [],
      now: today,
    );
    final value = valueOf(
      portfolioAsOf([bought(1, 1000), bought(2, 500)], const []),
      const {},
      now: today,
    );
    expect(goalMoney(value, states), 1200);
  });

  test('the percent is rounded down and stops at 100', () {
    final date = DateTime(2027);
    expect(percentOf(goal(date, target: 1000, saved: 997)), 99);
    expect(percentOf(goal(date, target: 1000, saved: 2000)), 100);
    expect(percentOf(goal(date)), 0);
  });

  test('the month of reaching it counts this month as the first', () {
    final g = goal(DateTime(2027), target: 900);
    expect(reachMonth(g, 300, today), const JalaliMonth(1405, 12));
    expect(reachMonth(g, 299, today), const JalaliMonth(1406, 1));
    expect(reachMonth(g, 900, today), const JalaliMonth(1405, 10));
  });

  test('no month without a saving, when reached or centuries away', () {
    final g = goal(DateTime(2027), target: 900);
    expect(reachMonth(g, 0, today), isNull);
    expect(reachMonth(goal(DateTime(2027), saved: 10), 5, today), isNull);
    expect(
      reachMonth(goal(DateTime(2027), target: 1000000000000), 1, today),
      isNull,
    );
  });

  test('overspend is expressed as days of saving', () {
    expect(overspendDays(200, 3000), 2);
    expect(overspendDays(1, 1000000), isNull);
    expect(overspendDays(500, 0), isNull);
  });
}
