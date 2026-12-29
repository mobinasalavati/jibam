import '../../../core/utils/currency_format.dart';
import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../../core/finance/finance_calculator.dart';

enum SuggestionStatus {
  noCompleteMonth,
  noIncome,
  noSaving,

  /// What is spent now already leaves the monthly saving.
  enough,
  reachable,

  /// Even the largest cuts leave less than the monthly saving.
  short,
}

class LimitSuggestion {
  const LimitSuggestion({
    required this.status,
    this.limits = const {},
    this.remains = 0,
  });

  final SuggestionStatus status;

  /// Suggested monthly limit per category id.
  final Map<int, int> limits;

  /// For [SuggestionStatus.short]: what the limits leave each month.
  final int remains;
}

/// Suggests limits from what was spent in the latest complete months, cut
/// where the monthly saving needs it, but never by more than 30% in a
/// category.
LimitSuggestion suggestLimits({
  required List<TransactionEntry> transactions,
  required Set<int> fixedCategoryIds,
  required int monthly,
  required DateTime today,
}) {
  // What was bought for a goal is no everyday spending.
  final everyday = [
    for (final t in transactions)
      if (t.goalId == null) t,
  ];
  final months = _completeMonths(everyday, today);
  if (months.isEmpty) {
    return const LimitSuggestion(status: SuggestionStatus.noCompleteMonth);
  }

  var incomeSum = 0;
  final sums = <int, int>{};
  for (final month in months) {
    incomeSum += calculateMonthlySummary(
      transactions: everyday,
      month: month,
    ).totalIncome;
    calculateCategoryTotals(
      transactions: everyday,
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
    return const LimitSuggestion(status: SuggestionStatus.noIncome);
  }
  if (monthly <= 0) {
    return const LimitSuggestion(status: SuggestionStatus.noSaving);
  }

  final flexible = {
    for (final MapEntry(:key, :value) in averages.entries)
      if (!fixedCategoryIds.contains(key)) key: value,
  };
  int cap(int value) => value * 30 ~/ (100 * moneyStep) * moneyStep;
  final flexibleSum = flexible.values.fold(0, (sum, v) => sum + v);
  final maxCut = flexible.values.fold(0, (sum, v) => sum + cap(v));
  final shortfall = monthly - (income - expense);

  LimitSuggestion result(
    SuggestionStatus status,
    int Function(int average) cut, {
    int remains = 0,
  }) => LimitSuggestion(
    status: status,
    limits: {
      for (final MapEntry(:key, :value) in averages.entries)
        key: flexible.containsKey(key) ? value - cut(value) : value,
    },
    remains: remains,
  );

  if (shortfall <= 0) return result(SuggestionStatus.enough, (_) => 0);
  if (shortfall <= maxCut) {
    return result(SuggestionStatus.reachable, (value) {
      // The product can pass the range of int before it is divided.
      final parts = BigInt.from(flexibleSum) * BigInt.from(moneyStep);
      final share =
          (BigInt.from(shortfall) * BigInt.from(value) + parts - BigInt.one) ~/
          parts;
      final cut = share.toInt() * moneyStep;
      return cut < cap(value) ? cut : cap(value);
    });
  }
  final remains = income - expense + maxCut;
  return result(SuggestionStatus.short, cap, remains: remains > 0 ? remains : 0);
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
