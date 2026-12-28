import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/time/now_provider.dart';
import '../../../debts/presentation/providers/debts_provider.dart';
import '../../../recurring/domain/recurring_schedule.dart';
import '../../../recurring/presentation/providers/recurring_provider.dart';
import '../../../transactions/presentation/providers/transactions_provider.dart';
import '../../domain/month_payments.dart';

/// The recurring costs not yet paid, up to the last month the page offers.
final unpaidDuesProvider = Provider<AsyncValue<List<UnpaidDue>>>((ref) {
  final rules = ref.watch(recurringTransactionsProvider);
  final dues = ref.watch(recurringDuesProvider);
  final transactions = ref.watch(allTransactionsProvider);
  final states = ref.watch(debtStatesProvider);
  final now = ref.watch(nowProvider);
  for (final value in <AsyncValue<Object>>[rules, dues, transactions, states]) {
    if (value.hasError) return AsyncError(value.error!, value.stackTrace!);
    if (!value.hasValue) return const AsyncLoading();
  }
  final last = lastPaymentMonth(states.requireValue, now);
  return AsyncData(
    unpaidDues(
      rules: rules.requireValue,
      dues: dues.requireValue,
      paidDueIds: {
        for (final t in transactions.requireValue) ?t.dueId,
      },
      until: last.endExclusive.subtract(const Duration(days: 1)),
    ),
  );
});

/// The months of the page, this one first.
final paymentMonthsProvider = Provider<AsyncValue<List<PaymentMonth>>>((ref) {
  final unpaid = ref.watch(unpaidDuesProvider);
  final states = ref.watch(debtStatesProvider);
  final now = ref.watch(nowProvider);
  return unpaid.whenData(
    (list) => paymentMonths(
      states: states.requireValue,
      unpaid: list,
      now: now,
    ),
  );
});

