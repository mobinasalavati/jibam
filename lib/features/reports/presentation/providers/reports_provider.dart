import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/finance/finance_calculator.dart';
import '../../../transactions/presentation/providers/transactions_provider.dart';

class SelectedReportMonth {
  const SelectedReportMonth({required this.year, required this.month});
  final int year;
  final int month;
}

final selectedReportMonthProvider = StateProvider<SelectedReportMonth>((ref) {
  final now = DateTime.now();
  return SelectedReportMonth(year: now.year, month: now.month);
});

class ReportData {
  const ReportData({required this.summary, required this.categoryTotals});
  final MonthlySummary summary;
  final Map<int, int> categoryTotals;
}

final reportDataProvider = Provider<AsyncValue<ReportData>>((ref) {
  final transactionsAsync = ref.watch(allTransactionsProvider);
  final selectedMonth = ref.watch(selectedReportMonthProvider);

  return transactionsAsync.whenData((transactions) {
    return ReportData(
      summary: calculateMonthlySummary(
        transactions: transactions,
        year: selectedMonth.year,
        month: selectedMonth.month,
      ),
      categoryTotals: calculateCategoryTotals(
        transactions: transactions,
        year: selectedMonth.year,
        month: selectedMonth.month,
      ),
    );
  });
});
