import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'app.dart';
import 'core/database/connection/connection.dart';
import 'core/database/database.dart';
import 'core/database/database_provider.dart';
import 'core/database/latin_digits.dart';
import 'core/database/storage_status.dart';
import 'core/theme/app_font.dart';
import 'core/theme/app_palette.dart';
import 'core/utils/currency_format.dart';
import 'core/utils/currency_provider.dart';
import 'core/widgets/text_loupe.dart';
import 'features/recurring/data/recurring_repository.dart';
import 'features/recurring/domain/recurring_generation_service.dart';
import 'features/transactions/data/transaction_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  installTextLoupe();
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

  try {
    await latinizeStoredDigits(db);
  } catch (_) {
    // Only how old text looks; the app opens without it.
  }

  StorageStatus storage;
  try {
    storage = await storageStatus();
  } catch (_) {
    // The database could not be opened, so nothing typed now would be kept.
    storage = StorageStatus.memoryOnly;
  }

  final font = await const FontStore(FlutterSecureStorage()).read();

  final palette = await const PaletteStore(FlutterSecureStorage()).read();

  currencyUnit = await const CurrencyStore().read();

  runApp(
    ProviderScope(
      overrides: [
        databaseProviderOverride(db),
        storageStatusProvider.overrideWithValue(storage),
        initialFontProvider.overrideWithValue(font),
        initialPaletteProvider.overrideWithValue(palette),
      ],
      child: const FinanceApp(),
    ),
  );
}
