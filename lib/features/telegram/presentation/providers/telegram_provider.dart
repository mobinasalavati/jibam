import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/database/database_provider.dart';
import '../../../../core/refresh/refresh_coordinator.dart';
import '../../../backup/presentation/providers/backup_provider.dart';
import '../../../recurring/domain/recurring_generation_service.dart';
import '../../../recurring/presentation/providers/recurring_provider.dart';
import '../../../transactions/presentation/providers/transactions_provider.dart';
import '../../data/telegram_client.dart';
import '../../data/telegram_settings_store.dart';
import '../../domain/monthly_send_service.dart';

final telegramClientProvider = Provider<TelegramClient>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return TelegramClient(client);
});

final telegramStoreProvider = Provider<TelegramSettingsStore>((ref) {
  return TelegramSettingsStore(
    const FlutterSecureStorage(),
    SharedPreferencesAsync(),
  );
});

final telegramSettingsProvider = FutureProvider<TelegramSettings?>(
  (ref) => ref.watch(telegramStoreProvider).read(),
);

final monthlySendServiceProvider = Provider<MonthlySendService>((ref) {
  return MonthlySendService(
    ref.watch(telegramClientProvider),
    ref.watch(telegramStoreProvider),
    ref.watch(backupRepositoryProvider).read,
  );
});

/// Why the last send failed; null when it worked or nothing was tried.
final telegramErrorProvider = StateProvider<TelegramError?>((ref) => null);

final refreshCoordinatorProvider = Provider<RefreshCoordinator>((ref) {
  return RefreshCoordinator(
    generate: () => RecurringGenerationService(
      ref.read(databaseProvider),
      ref.read(recurringRepositoryProvider),
      ref.read(transactionRepositoryProvider),
    ).generateDueTransactions(),
    // Telegram is offered by the web app only.
    send: kIsWeb
        ? () => ref.read(monthlySendServiceProvider).sendDue(DateTime.now())
        : null,
    onSendResult: (error) {
      ref.read(telegramErrorProvider.notifier).state = error;
      ref.invalidate(telegramSettingsProvider);
    },
  );
});

String telegramErrorText(TelegramError error) => switch (error) {
  TelegramError.network =>
    'ارسال به تلگرام انجام نشد؛ اتصال اینترنت را بررسی کنید',
  TelegramError.badToken => 'توکن ربات پذیرفته نشد؛ دوباره متصل شوید',
  TelegramError.webhook => 'این ربات webhook دارد؛ یک ربات تازه بسازید',
  TelegramError.other => 'تلگرام درخواست را نپذیرفت',
};
