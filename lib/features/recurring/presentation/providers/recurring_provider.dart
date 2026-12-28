import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database.dart';
import '../../../../core/database/database_provider.dart';
import '../../data/recurring_repository.dart';

final recurringRepositoryProvider = Provider<RecurringRepository>((ref) {
  return RecurringRepository(ref.watch(databaseProvider));
});

final recurringTransactionsProvider =
    StreamProvider<List<RecurringTransaction>>((ref) {
      return ref.watch(recurringRepositoryProvider).watchAll();
    });

final recurringDuesProvider = StreamProvider<List<RecurringDue>>(
  (ref) => ref.watch(recurringRepositoryProvider).watchDues(),
);
