import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../core/finance/finance_calculator.dart';
import '../../data/account_repository.dart';

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return AccountRepository(ref.watch(databaseProvider));
});

final accountsProvider = StreamProvider<List<Account>>((ref) {
  return ref.watch(accountRepositoryProvider).watchAll();
});

final accountBalanceProvider = StreamProvider.autoDispose.family<int, Account>((
  ref,
  account,
) {
  return ref
      .watch(accountRepositoryProvider)
      .watchAccountTransactions(account.id)
      .map(
        (transactions) => calculateAccountBalance(
          openingBalance: account.openingBalance,
          accountId: account.id,
          transactions: transactions,
        ),
      );
});
