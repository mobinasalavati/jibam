import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database.dart';
import '../../../../core/time/now_provider.dart';
import '../../../categories/presentation/providers/categories_provider.dart';
import '../../../reports/domain/period_report.dart';
import '../../../reports/domain/report_period.dart';
import '../../../transactions/presentation/providers/transactions_provider.dart';

class HomeDashboard {
  const HomeDashboard({
    required this.month,
    required this.today,
    required this.week,
    required this.recentTransactions,
  });

  /// This month's expenses.
  final PeriodReport month;
  final int today;
  final int week;
  final List<TransactionEntry> recentTransactions;
}

final homeDashboardProvider = Provider<AsyncValue<HomeDashboard>>((ref) {
  final transactionsAsync = ref.watch(allTransactionsProvider);
  final categories =
      ref.watch(allCategoriesProvider).value ?? const <Category>[];
  final now = ref.watch(nowProvider);

  return transactionsAsync.whenData((transactions) {
    PeriodReport expensesOf(PeriodKind kind) => buildPeriodReport(
      period: ReportPeriod.of(kind, now),
      now: now,
      transactions: transactions,
      categories: categories,
    );

    final newestFirst = [...transactions]
      ..sort((a, b) => b.date.compareTo(a.date));
    return HomeDashboard(
      month: expensesOf(PeriodKind.month),
      today: expensesOf(PeriodKind.day).expense,
      week: expensesOf(PeriodKind.week).expense,
      recentTransactions: newestFirst.take(5).toList(),
    );
  });
});
