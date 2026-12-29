import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../reports/domain/period_report.dart';

/// What goes into investments in a month, worked out from [entries]
/// (`investmentEntriesOf`): the average of the latest three finished months,
/// from the month of the first purchase on. [hadSale] warns that money moved
/// from one investment to another may be counted in it.
({int amount, bool hadSale}) automaticSaving(
  List<ReportEntry> entries,
  DateTime today,
) {
  final bought = [
    for (final e in entries)
      if (e.type == TransactionType.expense) e,
  ];
  if (bought.isEmpty) return (amount: 0, hadSale: false);
  final first = JalaliMonth.of(
    bought.map((e) => e.date).reduce((a, b) => a.isBefore(b) ? a : b),
  );
  final months = <JalaliMonth>{};
  var month = JalaliMonth.of(today).previous;
  while (months.length < 3 && month.compareTo(first) >= 0) {
    months.add(month);
    month = month.previous;
  }
  if (months.isEmpty) return (amount: 0, hadSale: false);
  bool inMonths(ReportEntry e) => months.contains(JalaliMonth.of(e.date));
  final sum = bought.where(inMonths).fold(0, (total, e) => total + e.amount);
  return (
    amount: roundMoney((sum / months.length).round()),
    hadSale: entries.any(
      (e) => e.type == TransactionType.income && inMonths(e),
    ),
  );
}
