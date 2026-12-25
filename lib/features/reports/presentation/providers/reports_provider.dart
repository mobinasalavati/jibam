import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/calendar/jalali_month.dart';
import '../../../../core/finance/finance_calculator.dart';
import '../../../transactions/presentation/providers/transactions_provider.dart';

final selectedReportMonthProvider = StateProvider<JalaliMonth>((ref) {
  return JalaliMonth.of(DateTime.now());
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
        month: selectedMonth,
      ),
      categoryTotals: calculateCategoryTotals(
        transactions: transactions,
        month: selectedMonth,
      ),
    );
  });
});
