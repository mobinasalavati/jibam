import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database.dart';
import '../../../debts/presentation/providers/debts_provider.dart';
import '../../../investments/presentation/providers/investments_provider.dart';
import '../../../reports/domain/period_report.dart';
import 'transactions_provider.dart';

typedef MoneyRows = ({
  List<TransactionEntry> entries,
  List<ReportEntry> investments,
});

/// What «تراکنش‌ها» lists; loading until every list has arrived, so that no
/// sum is ever made of a part of them.
final moneyRowsProvider = Provider<AsyncValue<MoneyRows>>((ref) {
  final entries = ref.watch(filteredTransactionsProvider);
  final purchases = ref.watch(investmentsProvider);
  final sales = ref.watch(investmentSalesProvider);
  final topUps = ref.watch(investmentTopUpsProvider);
  final debts = ref.watch(debtsProvider);
  final payments = ref.watch(investmentPaymentsProvider);
  final all = <AsyncValue<Object>>[
    entries,
    purchases,
    sales,
    topUps,
    debts,
    payments,
  ];
  for (final value in all) {
    if (value.hasError) return AsyncError(value.error!, value.stackTrace!);
  }
  if (all.any((value) => !value.hasValue)) return const AsyncLoading();
  return AsyncData((
    entries: entries.requireValue,
    investments: investmentEntriesOf(
      purchases.requireValue,
      sales.requireValue,
      debts.requireValue,
      payments.requireValue,
      topUps: topUps.requireValue,
    ),
  ));
});
