import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/database/database.dart';
import 'core/database/database_provider.dart';
import 'features/recurring/data/recurring_repository.dart';
import 'features/recurring/domain/recurring_generation_service.dart';
import 'features/transactions/data/transaction_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase();
  try {
    await RecurringGenerationService(
      db,
      RecurringRepository(db),
      TransactionRepository(db),
    ).generateDueTransactions();
  } catch (_) {
    // Recurring generation is a secondary feature; a failure here (e.g. a
    // corrupted DB file or a locked file from a prior crash) shouldn't
    // prevent the app from opening. It will be retried on the next launch.
  }

  runApp(
    ProviderScope(
      overrides: [databaseProviderOverride(db)],
      child: const FinanceApp(),
    ),
  );
}
