import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../core/time/now_provider.dart';
import '../../../investments/presentation/providers/investments_provider.dart';
import '../../../transactions/presentation/providers/transactions_provider.dart';
import '../../data/credit_repository.dart';
import '../../data/debt_repository.dart';
import '../../domain/debt_math.dart';

final debtRepositoryProvider = Provider<DebtRepository>(
  (ref) => DebtRepository(ref.watch(databaseProvider)),
);

final creditRepositoryProvider = Provider<CreditRepository>(
  (ref) => CreditRepository(ref.watch(databaseProvider)),
);

final creditServicesProvider = StreamProvider<List<CreditService>>(
  (ref) => ref.watch(creditRepositoryProvider).watch(),
);

final debtsProvider = StreamProvider<List<Debt>>(
  (ref) => ref.watch(debtRepositoryProvider).watchDebts(),
);

final investmentPaymentsProvider = StreamProvider<List<InvestmentPayment>>(
  (ref) => ref.watch(debtRepositoryProvider).watchInvestmentPayments(),
);

/// Where every debt stands; loading until all four lists have arrived.
final debtStatesProvider = Provider<AsyncValue<List<DebtState>>>((ref) {
  final debts = ref.watch(debtsProvider);
  final investments = ref.watch(investmentsProvider);
  final transactions = ref.watch(allTransactionsProvider);
  final payments = ref.watch(investmentPaymentsProvider);
  final now = ref.watch(nowProvider);
  for (final value in <AsyncValue<Object>>[
    debts,
    investments,
    transactions,
    payments,
  ]) {
    if (value.hasError) {
      return AsyncError(value.error!, value.stackTrace!);
    }
    if (!value.hasValue) return const AsyncLoading();
  }
  return AsyncData(
    debtStates(
      debts: debts.requireValue,
      investments: investments.requireValue,
      transactions: transactions.requireValue,
      payments: payments.requireValue,
      now: now,
    ),
  );
});
