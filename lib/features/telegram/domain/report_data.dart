import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../../core/finance/finance_calculator.dart';
import '../../../core/utils/date_format.dart';
import '../../backup/domain/backup_codec.dart';

class ReportCategory {
  const ReportCategory(this.name, this.amount, this.percent);
  final String name;
  final int amount;
  final int percent;
}

class ReportExpense {
  const ReportExpense(this.date, this.category, this.note, this.amount);
  final DateTime date;
  final String category;
  final String note;
  final int amount;
}

/// What the report of one month says.
class ReportData {
  const ReportData({
    required this.title,
    required this.income,
    required this.expense,
    required this.balance,
    required this.balanceLabel,
    required this.categories,
    required this.expenses,
  });
  final String title;
  final int income;
  final int expense;
  final int balance;
  final String balanceLabel;

  /// Largest first.
  final List<ReportCategory> categories;

  /// Oldest first.
  final List<ReportExpense> expenses;
}

/// The report of [month]. With [until], only what is dated before that moment
/// counts, for a month still running.
ReportData buildReportData({
  required JalaliMonth month,
  required BackupData data,
  DateTime? until,
}) {
  final transactions = until == null
      ? data.transactions
      : [
          for (final t in data.transactions)
            if (t.date.isBefore(until)) t,
        ];
  final summary = calculateMonthlySummary(
    transactions: transactions,
    month: month,
  );
  final totals = calculateCategoryTotals(
    transactions: transactions,
    month: month,
  ).entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  final percents = calculatePercentages([for (final t in totals) t.value]);
  final names = {for (final c in data.categories) c.id: c.name};
  final expenses = [
    for (final t in transactions)
      if (t.type == TransactionType.expense && month.contains(t.date)) t,
  ]..sort((a, b) => a.date.compareTo(b.date));

  return ReportData(
    title:
        'گزارش ${month.name} ${month.year}'
        '${until == null ? '' : ' (تا ${formatJalaliDate(until)})'}',
    income: summary.totalIncome,
    expense: summary.totalExpense,
    balance: calculateBalanceBefore(
      accounts: data.accounts,
      transactions: transactions,
      before: month.endExclusive,
    ),
    balanceLabel: until == null ? 'موجودی کل پایان ماه' : 'موجودی کل',
    categories: [
      for (var i = 0; i < totals.length; i++)
        ReportCategory(names[totals[i].key]!, totals[i].value, percents[i]),
    ],
    expenses: [
      for (final t in expenses)
        ReportExpense(t.date, names[t.categoryId] ?? '', t.note, t.amount),
    ],
  );
}
