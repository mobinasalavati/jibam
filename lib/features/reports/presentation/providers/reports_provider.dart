import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/database/database.dart';
import '../../../../core/time/now_provider.dart';
import '../../../categories/presentation/providers/categories_provider.dart';
import '../../../debts/presentation/providers/debts_provider.dart';
import '../../../investments/presentation/providers/investments_provider.dart';
import '../../../transactions/presentation/providers/transactions_provider.dart';
import '../../domain/period_report.dart';
import '../../domain/report_period.dart';

final reportKindProvider = StateProvider<PeriodKind>((ref) => PeriodKind.month);

/// A day inside the period shown; null follows today.
final reportDayProvider = StateProvider<DateTime?>((ref) => null);

final reportTypeProvider = StateProvider<TransactionType>(
  (ref) => TransactionType.expense,
);

final reportWithInvestmentsProvider = StateProvider<bool>((ref) => false);

final periodReportProvider = Provider<AsyncValue<PeriodReport>>((ref) {
  final transactionsAsync = ref.watch(allTransactionsProvider);
  final categoriesAsync = ref.watch(allCategoriesProvider);
  final kind = ref.watch(reportKindProvider);
  final day = ref.watch(reportDayProvider);
  final type = ref.watch(reportTypeProvider);
  final withInvestments = ref.watch(reportWithInvestmentsProvider);
  final investments = ref.watch(investmentsProvider).value ?? const [];
  final sales = ref.watch(investmentSalesProvider).value ?? const [];
  final debts = ref.watch(debtsProvider).value ?? const [];
  final payments = ref.watch(investmentPaymentsProvider).value ?? const [];
  final topUps = ref.watch(investmentTopUpsProvider).value ?? const [];
  final now = ref.watch(nowProvider);

  if (categoriesAsync.hasError) {
    return AsyncValue.error(
      categoriesAsync.error!,
      categoriesAsync.stackTrace!,
    );
  }
  final categories = categoriesAsync.value;
  if (categories == null) return const AsyncValue.loading();

  return transactionsAsync.whenData(
    (transactions) => buildPeriodReport(
      period: ReportPeriod.of(kind, day ?? now),
      now: now,
      transactions: transactions,
      categories: categories,
      type: type,
      investments: investments,
      sales: sales,
      debts: debts,
      investmentPayments: payments,
      investmentTopUps: topUps,
      withInvestments: withInvestments,
    ),
  );
});
