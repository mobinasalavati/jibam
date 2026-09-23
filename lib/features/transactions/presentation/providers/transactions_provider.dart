import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/database/database.dart';
import '../../../../core/database/database_provider.dart';
import '../../data/transaction_repository.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(ref.watch(databaseProvider));
});

final transactionFilterProvider = StateProvider<TransactionFilter>((ref) {
  return const TransactionFilter();
});

final filteredTransactionsProvider = StreamProvider<List<TransactionEntry>>((
  ref,
) {
  final filter = ref.watch(transactionFilterProvider);
  return ref.watch(transactionRepositoryProvider).watchFiltered(filter);
});

final allTransactionsProvider = StreamProvider<List<TransactionEntry>>((ref) {
  return ref.watch(transactionRepositoryProvider).watchAll();
});
