import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../../core/finance/finance_calculator.dart';

enum BudgetLevel { ok, notice, over }

class BudgetStatus {
  const BudgetStatus(this.categoryId, this.spent, this.limit, this.level);
  final int categoryId;
  final int spent;
  final int limit;
  final BudgetLevel level;
}

/// How each category with a limit stands in [month].
List<BudgetStatus> budgetStatuses({
  required List<Budget> budgets,
  required List<TransactionEntry> transactions,
  required JalaliMonth month,
}) {
  final totals = calculateCategoryTotals(
    // What was bought for a goal was saved for, and breaks no limit.
    transactions: [
      for (final t in transactions)
        if (t.goalId == null) t,
    ],
    month: month,
  );
  return [
    for (final budget in budgets)
      if (budget.monthlyLimit case final limit?)
        BudgetStatus(
          budget.categoryId,
          totals[budget.categoryId] ?? 0,
          limit,
          _level(totals[budget.categoryId] ?? 0, limit, budget.isFixed),
        ),
  ];
}

BudgetLevel _level(int spent, int limit, bool isFixed) {
  if (spent > limit) return BudgetLevel.over;
  if (!isFixed && spent * 100 >= limit * 80) return BudgetLevel.notice;
  return BudgetLevel.ok;
}

int totalOverspend(List<BudgetStatus> statuses) => statuses.fold(
  0,
  (sum, s) => s.spent > s.limit ? sum + s.spent - s.limit : sum,
);
