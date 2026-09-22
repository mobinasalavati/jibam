import '../database/database.dart';

int calculateAccountBalance({
  required int openingBalance,
  required int accountId,
  required List<TransactionEntry> transactions,
}) {
  var balance = openingBalance;
  for (final t in transactions) {
    if (t.accountId == accountId) {
      switch (t.type) {
        case TransactionType.income:
          balance += t.amount;
        case TransactionType.expense:
        case TransactionType.transfer:
          balance -= t.amount;
      }
    }
    if (t.toAccountId == accountId && t.type == TransactionType.transfer) {
      balance += t.amount;
    }
  }
  return balance;
}

/// Sums every account's opening balance plus all income minus all expense.
/// Transfers between the user's own accounts are intentionally excluded:
/// they debit one account and credit another, netting to zero across the
/// total.
int calculateTotalBalance({
  required List<Account> accounts,
  required List<TransactionEntry> transactions,
}) {
  var total = accounts.fold<int>(0, (sum, a) => sum + a.openingBalance);
  for (final t in transactions) {
    if (t.type == TransactionType.income) total += t.amount;
    if (t.type == TransactionType.expense) total -= t.amount;
  }
  return total;
}

class MonthlySummary {
  const MonthlySummary({required this.totalIncome, required this.totalExpense});
  final int totalIncome;
  final int totalExpense;
}

MonthlySummary calculateMonthlySummary({
  required List<TransactionEntry> transactions,
  required int year,
  required int month,
}) {
  var income = 0;
  var expense = 0;
  for (final t in transactions) {
    if (t.date.year != year || t.date.month != month) continue;
    if (t.type == TransactionType.income) income += t.amount;
    if (t.type == TransactionType.expense) expense += t.amount;
  }
  return MonthlySummary(totalIncome: income, totalExpense: expense);
}

Map<int, int> calculateCategoryTotals({
  required List<TransactionEntry> transactions,
  required int year,
  required int month,
}) {
  final totals = <int, int>{};
  for (final t in transactions) {
    if (t.date.year != year || t.date.month != month) continue;
    if (t.type != TransactionType.expense) continue;
    final categoryId = t.categoryId;
    if (categoryId == null) continue;
    totals[categoryId] = (totals[categoryId] ?? 0) + t.amount;
  }
  return totals;
}
