import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/calendar/jalali_month.dart';
import '../../../../core/database/database.dart';
import '../../../../core/finance/finance_calculator.dart';
import '../../../../core/time/now_provider.dart';
import '../../../accounts/presentation/providers/accounts_provider.dart';
import '../../../transactions/presentation/providers/transactions_provider.dart';

class HomeDashboard {
  const HomeDashboard({
    required this.totalBalance,
    required this.monthlySummary,
    required this.recentTransactions,
  });

  final int totalBalance;
  final MonthlySummary monthlySummary;
  final List<TransactionEntry> recentTransactions;
}

final homeDashboardProvider = StreamProvider<HomeDashboard>((ref) async* {
  final accountsAsync = ref.watch(accountsProvider);
  final transactionsAsync = ref.watch(allTransactionsProvider);
  final now = ref.watch(nowProvider);

  if (accountsAsync.hasError) {
    Error.throwWithStackTrace(accountsAsync.error!, accountsAsync.stackTrace!);
  }
  if (transactionsAsync.hasError) {
    Error.throwWithStackTrace(
      transactionsAsync.error!,
      transactionsAsync.stackTrace!,
    );
  }

  final accounts = accountsAsync.value;
  final transactions = transactionsAsync.value;
  if (accounts == null || transactions == null) return;

  final sortedByDateDesc = [...transactions]
    ..sort((a, b) => b.date.compareTo(a.date));

  yield HomeDashboard(
    totalBalance: calculateTotalBalance(
      accounts: accounts,
      transactions: transactions,
    ),
    monthlySummary: calculateMonthlySummary(
      transactions: transactions,
      month: JalaliMonth.of(now),
    ),
    recentTransactions: sortedByDateDesc.take(5).toList(),
  );
});
