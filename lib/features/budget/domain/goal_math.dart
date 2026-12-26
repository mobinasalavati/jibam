import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';

enum GoalState { active, completed, overdue }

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
  return (goal.targetAmount - goal.savedAmount + months - 1) ~/ months;
}

int totalRequiredMonthly(List<Goal> goals, DateTime today) =>
    goals.fold(0, (sum, goal) => sum + requiredMonthly(goal, today));

/// The overspend as days of the required saving; null when that says nothing.
int? overspendDays(int overspend, int requiredMonthly) {
  if (requiredMonthly <= 0) return null;
  final days = (overspend * 30 / requiredMonthly).round();
  return days == 0 ? null : days;
}
