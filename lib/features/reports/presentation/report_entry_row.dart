import 'package:flutter/material.dart';

import '../../../core/database/database.dart';
import '../../debts/presentation/debt_detail_screen.dart';
import '../../investments/presentation/investment_tile.dart';
import '../../transactions/presentation/entry_tile.dart';
import '../domain/period_report.dart';

/// A transaction or investment money as a row that opens what it came from.
class ReportEntryRow extends StatelessWidget {
  const ReportEntryRow(
    this.row, {
    super.key,
    required this.categories,
    this.entryDay,
    this.investmentDay,
    this.mark = false,
  });

  final ReportEntry row;
  final Map<int, Category> categories;

  /// Shown first on a transaction.
  final String? entryDay;

  /// In place of the date of an investment row; empty for none.
  final String? investmentDay;

  /// Whether investment rows say that they are.
  final bool mark;

  @override
  Widget build(BuildContext context) => switch (row) {
    TransactionReportEntry(:final entry) => EntryTile(
      entry: entry,
      categories: categories,
      dayLabel: entryDay,
    ),
    PurchaseReportEntry(:final purchase, :final counted) =>
      InvestmentTile.purchase(
        purchase,
        counted: counted,
        dayLabel: investmentDay,
        mark: mark,
      ),
    InstallmentReportEntry(:final payment, :final purchase) =>
      InvestmentTile.installment(
        payment,
        purchase,
        dayLabel: investmentDay,
        mark: mark,
        onPayment: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => DebtDetailScreen(payment.debtId),
          ),
        ),
      ),
    SaleReportEntry(:final sale) => InvestmentTile.sale(
      sale,
      dayLabel: investmentDay,
      mark: mark,
    ),
    TopUpReportEntry(:final topUp, :final purchase) => InvestmentTile.topUp(
      topUp,
      purchase,
      dayLabel: investmentDay,
      mark: mark,
    ),
  };
}
