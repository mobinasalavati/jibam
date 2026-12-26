import '../../../core/calendar/jalali_month.dart';
import '../../../core/finance/finance_calculator.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../backup/domain/backup_codec.dart';

/// The readable summary of [month]. With [until], only what is dated before
/// that moment counts, for a report of a month still running.
String buildReport({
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
  final names = {for (final c in data.categories) c.id: c.name};
  final balance = calculateBalanceBefore(
    accounts: data.accounts,
    transactions: transactions,
    before: month.endExclusive,
  );

  return [
    'گزارش ${month.label}'
        '${until == null ? '' : ' (تا ${formatJalaliDate(until)})'}',
    'درآمد: ${formatToman(summary.totalIncome)}',
    'هزینه: ${formatToman(summary.totalExpense)}',
    for (final total in totals)
      '- ${names[total.key]}: ${formatToman(total.value)}',
    '${until == null ? 'موجودی کل پایان ماه' : 'موجودی کل'}: '
        '${formatToman(balance)}',
  ].join('\n');
}
