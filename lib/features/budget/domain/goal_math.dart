import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';

/// The goals with [invested] added to those that count it. For showing
/// only: saving one of these would keep the added money.
List<Goal> withInvestments(List<Goal> goals, int invested) => [
  for (final goal in goals)
    goal.countsInvestments
        ? goal.copyWith(savedAmount: goal.savedAmount + invested)
        : goal,
];

/// Big goals first, then the everyday ones; in each, the more stars the
/// higher, and the older of two alike.
List<Goal> goalsInOrder(Iterable<Goal> goals) => [...goals]
  ..sort((a, b) {
    if (a.isBig != b.isBig) return a.isBig ? -1 : 1;
    return a.stars != b.stars ? b.stars - a.stars : a.id - b.id;
  });

bool isReached(Goal goal) => goal.savedAmount >= goal.targetAmount;

/// How far the goal is, rounded down: 100 only when it is reached.
int percentOf(Goal goal) =>
    isReached(goal) ? 100 : goal.savedAmount * 100 ~/ goal.targetAmount;

/// Beyond this year a date means nothing to anyone, and soon leaves the range
/// of the Jalali calendar.
const _lastUsefulYear = 1600;

/// The month the goal is reached in when [monthly] is put aside from this
/// month on; null when nothing can be said or nothing is missing.
JalaliMonth? reachMonth(Goal goal, int monthly, DateTime today) {
  if (monthly <= 0 || isReached(goal)) return null;
  final short = goal.targetAmount - goal.savedAmount;
  final months = (short + monthly - 1) ~/ monthly;
  final current = JalaliMonth.of(today);
  final index = current.year * 12 + current.month - 1 + months - 1;
  if (index ~/ 12 > _lastUsefulYear) return null;
  return JalaliMonth(index ~/ 12, index % 12 + 1);
}

/// The overspend as days of the monthly saving; null when that says nothing.
int? overspendDays(int overspend, int monthly) {
  if (monthly <= 0) return null;
  final days = (overspend * 30 / monthly).round();
  return days == 0 ? null : days;
}
