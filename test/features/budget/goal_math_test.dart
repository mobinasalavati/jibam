import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/budget/domain/goal_math.dart';
import 'package:financial_management/features/debts/domain/debt_math.dart';
import 'package:flutter_test/flutter_test.dart';

Goal goal(
  DateTime date, {
  int target = 10,
  int saved = 0,
  bool counts = false,
}) => Goal(
  id: 1,
  name: 'خانه',
  targetAmount: target,
  savedAmount: saved,
  targetDate: date,
  countsInvestments: counts,
);

void main() {
  // 1405/10/05.
  final today = DateTime(2026, 12, 26, 15);

  test('only the chosen goal gets the investments added', () {
    final goals = [
      goal(DateTime(2027), saved: 1, counts: true),
      goal(DateTime(2027), saved: 2),
    ];
    expect(
      [for (final g in withInvestments(goals, 100)) g.savedAmount],
      [101, 2],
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
    expect(
      investedMoney([bought(1, 1000), bought(2, 500)], const [], states),
      1200,
    );
  });

  test('a goal dated today is active with one month left', () {
    final g = goal(DateTime(2026, 12, 26));
    expect(goalState(g, today), GoalState.active);
    expect(monthsRemaining(g.targetDate, today), 1);
    expect(requiredMonthly(g, today), 10);
  });

  test('an earlier day is overdue and needs nothing', () {
    final g = goal(DateTime(2026, 12, 25));
    expect(goalState(g, today), GoalState.overdue);
    expect(requiredMonthly(g, today), 0);
  });

  test('a saved goal is completed even when its date passed', () {
    final g = goal(DateTime(2020), saved: 10);
    expect(goalState(g, today), GoalState.completed);
    expect(requiredMonthly(g, today), 0);
  });

  test('the remainder is spread over the months, rounded up', () {
    // 2027-02-25 is in Esfand 1405: Dey, Bahman and Esfand.
    final g = goal(DateTime(2027, 2, 25));
    expect(monthsRemaining(g.targetDate, today), 3);
    expect(requiredMonthly(g, today), 4);
    expect(totalRequiredMonthly([g, g], today), 8);
  });

  test('overspend is expressed as days of saving', () {
    expect(overspendDays(200, 3000), 2);
    expect(overspendDays(1, 1000000), isNull);
    expect(overspendDays(500, 0), isNull);
  });
}
