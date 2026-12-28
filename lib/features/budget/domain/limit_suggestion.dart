import '../../../core/utils/currency_format.dart';
import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../../core/finance/finance_calculator.dart';
import 'goal_math.dart';

enum SuggestionStatus {
  noCompleteMonth,
  noIncome,
  noActiveGoal,
  reachable,
  unreachable,
}

class LimitSuggestion {
  const LimitSuggestion({
    required this.status,
    this.limits = const {},
    this.spendingExceedsIncome = false,
    this.achievable = const {},
    this.noAchievableDate = false,
  });

  final SuggestionStatus status;

  /// Suggested monthly limit per category id.
  final Map<int, int> limits;
  final bool spendingExceedsIncome;

  /// For goals that will be late: goal id to the month they can be reached.
  final Map<int, JalaliMonth> achievable;
  final bool noAchievableDate;
}

/// Beyond this year a date means nothing to anyone, and soon leaves the range
/// of the Jalali calendar.
const _lastUsefulYear = 1600;

/// Suggests limits from what was spent in the latest complete months, cut
/// where the goals need it, but never by more than 30% in a category.
LimitSuggestion suggestLimits({
  required List<TransactionEntry> transactions,
  required Set<int> fixedCategoryIds,
  required List<Goal> goals,
  required DateTime today,
}) {
  final months = _completeMonths(transactions, today);
  if (months.isEmpty) {
    return const LimitSuggestion(status: SuggestionStatus.noCompleteMonth);
  }

  var incomeSum = 0;
  final sums = <int, int>{};
  for (final month in months) {
    incomeSum += calculateMonthlySummary(
      transactions: transactions,
      month: month,
    ).totalIncome;
    calculateCategoryTotals(
      transactions: transactions,
      month: month,
    ).forEach((id, total) => sums[id] = (sums[id] ?? 0) + total);
  }
  int average(int sum) {
    final count = months.length * moneyStep;
    return (sum * 2 + count) ~/ (count * 2) * moneyStep;
  }
  final averages = {
    for (final MapEntry(:key, :value) in sums.entries)
      if (average(value) > 0) key: average(value),
  };
  final income = average(incomeSum);
  final expense = averages.values.fold(0, (sum, v) => sum + v);

  if (income == 0) {
    return LimitSuggestion(status: SuggestionStatus.noIncome, limits: averages);
  }
  final exceeds = expense > income;
  final active = [
    for (final goal in goals)
      if (goalState(goal, today) == GoalState.active) goal,
  ]..sort((a, b) => a.targetDate.compareTo(b.targetDate));
  if (active.isEmpty) {
    return LimitSuggestion(
      status: SuggestionStatus.noActiveGoal,
      limits: averages,
      spendingExceedsIncome: exceeds,
    );
  }

  final flexible = {
    for (final MapEntry(:key, :value) in averages.entries)
      if (!fixedCategoryIds.contains(key)) key: value,
  };
  int cap(int value) => value * 30 ~/ (100 * moneyStep) * moneyStep;
  final flexibleSum = flexible.values.fold(0, (sum, v) => sum + v);
  final maxCut = flexible.values.fold(0, (sum, v) => sum + cap(v));
  final deficit = totalRequiredMonthly(active, today) - (income - expense);

  LimitSuggestion result(
    SuggestionStatus status,
    int Function(int average) cut, {
    Map<int, JalaliMonth> achievable = const {},
    bool noAchievableDate = false,
  }) => LimitSuggestion(
    status: status,
    limits: {
      for (final MapEntry(:key, :value) in averages.entries)
        key: flexible.containsKey(key) ? value - cut(value) : value,
    },
    spendingExceedsIncome: exceeds,
    achievable: achievable,
    noAchievableDate: noAchievableDate,
  );

  if (deficit <= 0) return result(SuggestionStatus.reachable, (_) => 0);
  if (deficit <= maxCut) {
    return result(SuggestionStatus.reachable, (value) {
      // The product can pass the range of int before it is divided.
      final parts = BigInt.from(flexibleSum) * BigInt.from(moneyStep);
      final share =
          (BigInt.from(deficit) * BigInt.from(value) + parts - BigInt.one) ~/
          parts;
      final cut = share.toInt() * moneyStep;
      return cut < cap(value) ? cut : cap(value);
    });
  }

  final capacity = income - expense + maxCut;
  if (capacity <= 0) {
    return result(SuggestionStatus.unreachable, cap, noAchievableDate: true);
  }
  final current = JalaliMonth.of(today);
  final achievable = <int, JalaliMonth>{};
  var remaining = 0;
  for (final goal in active) {
    remaining += goal.targetAmount - goal.savedAmount;
    final needed = (remaining + capacity - 1) ~/ capacity;
    final index = current.year * 12 + current.month - 1 + needed - 1;
    final month = JalaliMonth(index ~/ 12, index % 12 + 1);
    if (month.year > _lastUsefulYear) {
      return result(SuggestionStatus.unreachable, cap, noAchievableDate: true);
    }
    if (month.compareTo(JalaliMonth.of(goal.targetDate)) > 0) {
      achievable[goal.id] = month;
    }
  }
  return result(
    achievable.isEmpty
        ? SuggestionStatus.reachable
        : SuggestionStatus.unreachable,
    cap,
    achievable: achievable,
  );
}

/// Finished months after the one the records start in, the latest three.
List<JalaliMonth> _completeMonths(
  List<TransactionEntry> transactions,
  DateTime today,
) {
  if (transactions.isEmpty) return const [];
  final first = transactions
      .map((t) => t.date)
      .reduce((a, b) => a.isBefore(b) ? a : b);
  final start = JalaliMonth.of(first);
  final months = <JalaliMonth>[];
  var month = JalaliMonth.of(today).previous;
  while (months.length < 3 && month.compareTo(start) > 0) {
    months.add(month);
    month = month.previous;
  }
  return months;
}
