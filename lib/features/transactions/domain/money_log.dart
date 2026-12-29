import '../../../core/database/database.dart';
import '../../reports/domain/period_report.dart';

/// The transactions and the investment money of [investments], newest first.
/// Rows of one moment keep the order given, transactions first. [from] is
/// included and [before] is not.
List<ReportEntry> moneyLog(
  List<TransactionEntry> entries,
  List<ReportEntry> investments, {
  DateTime? from,
  DateTime? before,
}) {
  final rows = [
    for (final row in [
      for (final e in entries) TransactionReportEntry(e),
      ...investments,
    ])
      if ((from == null || !row.date.isBefore(from)) &&
          (before == null || row.date.isBefore(before)))
        row,
  ];
  // List.sort is not stable.
  final order = [for (var i = 0; i < rows.length; i++) (i, rows[i])]
    ..sort((a, b) {
      final byDate = b.$2.date.compareTo(a.$2.date);
      return byDate != 0 ? byDate : a.$1 - b.$1;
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
