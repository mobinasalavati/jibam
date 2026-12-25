import '../calendar/jalali_month.dart';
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

/// The total balance counting only transactions dated before [before].
int calculateBalanceBefore({
  required List<Account> accounts,
  required List<TransactionEntry> transactions,
  required DateTime before,
}) {
  return calculateTotalBalance(
    accounts: accounts,
    transactions: [
      for (final t in transactions)
        if (t.date.isBefore(before)) t,
    ],
  );
}

MonthlySummary calculateMonthlySummary({
  required List<TransactionEntry> transactions,
  required JalaliMonth month,
}) {
  var income = 0;
  var expense = 0;
  for (final t in transactions) {
    if (!month.contains(t.date)) continue;
    if (t.type == TransactionType.income) income += t.amount;
    if (t.type == TransactionType.expense) expense += t.amount;
  }
  return MonthlySummary(totalIncome: income, totalExpense: expense);
}

Map<int, int> calculateCategoryTotals({
  required List<TransactionEntry> transactions,
  required JalaliMonth month,
}) {
  final totals = <int, int>{};
  for (final t in transactions) {
    if (!month.contains(t.date)) continue;
    if (t.type != TransactionType.expense) continue;
    final categoryId = t.categoryId;
    if (categoryId == null) continue;
    totals[categoryId] = (totals[categoryId] ?? 0) + t.amount;
  }
  return totals;
}

/// Each value's share of the sum as a whole percentage. The points lost to
/// rounding down go to the largest remainders, so the shares add up to 100.
List<int> calculatePercentages(List<int> values) {
  final total = values.fold<int>(0, (sum, v) => sum + v);
  if (total == 0) return List.filled(values.length, 0);
  final shares = [for (final v in values) v * 100 ~/ total];
  final byRemainder = List.generate(values.length, (i) => i)
    ..sort((a, b) {
      final diff = (values[b] * 100 % total) - (values[a] * 100 % total);
      return diff != 0 ? diff : a - b;
    });
  final missing = 100 - shares.fold<int>(0, (sum, v) => sum + v);
  for (final i in byRemainder.take(missing)) {
    shares[i]++;
  }
  return shares;
}
