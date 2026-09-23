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
  await RecurringGenerationService(
    db,
    RecurringRepository(db),
    TransactionRepository(db),
  ).generateDueTransactions();

  runApp(
    ProviderScope(
      overrides: [databaseProviderOverride(db)],
      child: const FinanceApp(),
    ),
  );
}
