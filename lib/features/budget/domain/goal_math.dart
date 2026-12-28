import '../../../core/utils/currency_format.dart';
import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../debts/domain/debt_math.dart';
import '../../investments/domain/holdings.dart';

enum GoalState { active, completed, overdue }

/// The money in what is still held, less what is not yet paid of it.
int investedMoney(
  List<Investment> investments,
  List<InvestmentSale> sales,
  List<DebtState> debts, {
  List<InvestmentTopUp> topUps = const [],
  List<Gift> gifts = const [],
}) {
  final owed = debts
      .where((s) => s.investment != null)
      .fold(0, (sum, s) => sum + s.remaining);
  final paid = portfolioAsOf(
        investments,
        sales,
        topUps: topUps,
        gifts: gifts,
      ).totalCost -
      owed;
  return paid < 0 ? 0 : paid;
}

/// The goals with [invested] added to the one that counts it. For showing
/// only: saving one of these would keep the added money.
List<Goal> withInvestments(List<Goal> goals, int invested) => [
  for (final goal in goals)
    goal.countsInvestments
        ? goal.copyWith(savedAmount: goal.savedAmount + invested)
        : goal,
];

GoalState goalState(Goal goal, DateTime today) {
  if (goal.savedAmount >= goal.targetAmount) return GoalState.completed;
  final date = goal.targetDate;
  final overdue = DateTime(
    date.year,
    date.month,
    date.day,
  ).isBefore(DateTime(today.year, today.month, today.day));
  return overdue ? GoalState.overdue : GoalState.active;
}

/// Jalali months from today's to the target's, counting both; at least 1.
int monthsRemaining(DateTime targetDate, DateTime today) {
  final target = JalaliMonth.of(targetDate);
  final current = JalaliMonth.of(today);
  final months =
      (target.year - current.year) * 12 + target.month - current.month + 1;
  return months < 1 ? 1 : months;
}

/// What has to be put aside each month, rounded up; 0 unless active.
int requiredMonthly(Goal goal, DateTime today) {
  if (goalState(goal, today) != GoalState.active) return 0;
  final months = monthsRemaining(goal.targetDate, today);
  final parts = months * moneyStep;
  return (goal.targetAmount - goal.savedAmount + parts - 1) ~/ parts * moneyStep;
}

int totalRequiredMonthly(List<Goal> goals, DateTime today) =>
    goals.fold(0, (sum, goal) => sum + requiredMonthly(goal, today));

/// The overspend as days of the required saving; null when that says nothing.
int? overspendDays(int overspend, int requiredMonthly) {
  if (requiredMonthly <= 0) return null;
  final days = (overspend * 30 / requiredMonthly).round();
  return days == 0 ? null : days;
}
