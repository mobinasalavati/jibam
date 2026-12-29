import '../../../core/database/database.dart';
import '../../reports/domain/period_report.dart';

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Newest day first, and within a day the last entered first. The time of
/// [date] is not compared: one picked from the calendar is at midnight. Rows
/// from before the entry time was kept count as the first entered.
int _newer(
  DateTime date,
  DateTime? entered,
  DateTime otherDate,
  DateTime? otherEntered,
) {
  final byDay = _day(otherDate).compareTo(_day(date));
  if (byDay != 0) return byDay;
  final never = DateTime(0);
  return (otherEntered ?? never).compareTo(entered ?? never);
}

List<TransactionEntry> newestEntries(Iterable<TransactionEntry> entries) =>
    [...entries]..sort((a, b) {
      final order = _newer(a.date, a.enteredAt, b.date, b.enteredAt);
      return order != 0 ? order : b.id.compareTo(a.id);
    });

/// The transactions and the investment money of [investments] in the order of
/// [newestEntries]; where that does not tell, transactions come first. [from]
/// is included and [before] is not.
List<ReportEntry> moneyLog(
  List<TransactionEntry> entries,
  List<ReportEntry> investments, {
  DateTime? from,
  DateTime? before,
}) {
  final rows = [
    for (final row in [
      for (final e in newestEntries(entries)) TransactionReportEntry(e),
      ...investments,
    ])
      if ((from == null || !row.date.isBefore(from)) &&
          (before == null || row.date.isBefore(before)))
        row,
  ];
  // List.sort is not stable.
  final order = [for (var i = 0; i < rows.length; i++) (i, rows[i])]
    ..sort((a, b) {
      final order = _newer(
        a.$2.date,
        a.$2.enteredAt,
        b.$2.date,
        b.$2.enteredAt,
      );
      return order != 0 ? order : a.$1 - b.$1;
    });
  return [for (final (_, row) in order) row];
}

/// Where the money of some rows went. [left] is income and what sales brought,
/// less spending and what was invested; it is no account balance.
typedef MoneyTotals = ({
  int income,
  int expense,
  int invested,
  int sold,
  int left,
});

/// Transfers count nowhere.
MoneyTotals moneyTotals(Iterable<ReportEntry> rows) {
  var income = 0, expense = 0, invested = 0, sold = 0;
  for (final row in rows) {
    switch (row) {
      case TransactionReportEntry(type: TransactionType.income):
        income += row.amount;
      case TransactionReportEntry(type: TransactionType.expense):
        expense += row.amount;
      case TransactionReportEntry():
        break;
      case SaleReportEntry():
        sold += row.amount;
      case PurchaseReportEntry() ||
          InstallmentReportEntry() ||
          TopUpReportEntry():
        invested += row.amount;
    }
  }
  return (
    income: income,
    expense: expense,
    invested: invested,
    sold: sold,
    left: income + sold - expense - invested,
  );
}
