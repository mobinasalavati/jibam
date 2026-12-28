import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/database_provider.dart';
import 'package:financial_management/features/backup/data/backup_file_service.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';
import 'package:financial_management/features/backup/presentation/backup_screen.dart';
import 'package:financial_management/features/backup/presentation/providers/backup_provider.dart';
import 'package:financial_management/features/telegram/data/telegram_client.dart';
import 'package:financial_management/features/telegram/domain/monthly_send_service.dart';
import 'package:financial_management/features/telegram/presentation/providers/telegram_provider.dart';
import 'package:financial_management/features/transactions/data/transaction_repository.dart';
import 'package:financial_management/features/transactions/presentation/providers/transactions_provider.dart';
import 'package:financial_management/features/transactions/presentation/transactions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'sample_backup.dart';

class FakeTelegram extends Fake implements MonthlySendService {
  int backups = 0;
  bool connected = false;
  TelegramError? error;

  @override
  Future<bool> sendBackup(DateTime now) async {
    if (error != null) throw TelegramException(error!);
    if (!connected) return false;
    backups++;
    return true;
  }
}

class FakeFiles implements BackupFileService {
  String? picked;
  String? exported;
  String? exportedName;

  ExportResult result = ExportResult.saved;

  @override
  Future<ExportResult> export(String json, String fileName) async {
    exported = json;
    exportedName = fileName;
    return result;
  }

  @override
  Future<String?> pick() async => picked;
}

void main() {
  late AppDatabase db;
  late FakeFiles files;
  late FakeTelegram telegram;
  late ProviderContainer container;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    files = FakeFiles();
    telegram = FakeTelegram();
  });
  tearDown(() => db.close());

  Future<void> pump(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProviderOverride(db),
          backupFileServiceProvider.overrideWithValue(files),
          monthlySendServiceProvider.overrideWithValue(telegram),
        ],
        child: MaterialApp(home: screen),
      ),
    );
    await tester.pumpAndSettle();
    container = ProviderScope.containerOf(
      tester.element(find.byType(screen.runtimeType)),
    );
  }

  Future<List<String>> accountNames() async => [
    for (final a in await db.select(db.accounts).get()) a.name,
  ];

  Future<void> restore(WidgetTester tester, {required String answer}) async {
    await tester.tap(find.text('بازیابی از فایل'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(answer));
    await tester.pumpAndSettle();
  }

  String sampleFile() =>
      encodeBackup(sampleBackup(), createdAt: DateTime(2026, 12, 20));

  testWidgets('a backup also goes to Telegram, and counts if only there', (
    tester,
  ) async {
    telegram.connected = true;
    files.result = ExportResult.dismissed;
    await pump(tester, const BackupScreen());

    await tester.tap(find.text('گرفتن پشتیبان'));
    await tester.pumpAndSettle();

    expect(telegram.backups, 1);
    expect(find.text('پشتیبان به تلگرام هم فرستاده شد'), findsOneWidget);
    expect(find.text('آخرین پشتیبان: امروز'), findsOneWidget);
  });

  testWidgets('a backup is kept when Telegram cannot be reached', (
    tester,
  ) async {
    telegram.error = TelegramError.network;
    await pump(tester, const BackupScreen());

    await tester.tap(find.text('گرفتن پشتیبان'));
    await tester.pumpAndSettle();

    expect(find.textContaining('ارسال به تلگرام انجام نشد'), findsOneWidget);
    expect(find.text('آخرین پشتیبان: امروز'), findsOneWidget);
  });

  testWidgets('export writes a dated file and remembers when', (tester) async {
    await pump(tester, const BackupScreen());
    expect(find.text('هنوز پشتیبان نگرفته‌اید'), findsOneWidget);

    await tester.tap(find.text('گرفتن پشتیبان'));
    await tester.pumpAndSettle();

    expect(files.exportedName, startsWith('Jibam-backup-'));
    expect(files.exportedName, endsWith('.json'));
    expect(decodeBackup(files.exported!).categories, isNotEmpty);
    expect(await SharedPreferencesAsync().getInt('last_backup_at'), isNotNull);
    expect(find.text('هنوز پشتیبان نگرفته‌اید'), findsNothing);
  });

  for (final (answer, recorded) in [('بله', true), ('خیر', false)]) {
    testWidgets('an unconfirmed export asks, answer $answer', (tester) async {
      files.result = ExportResult.unconfirmed;
      await pump(tester, const BackupScreen());

      await tester.tap(find.text('گرفتن پشتیبان'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(answer));
      await tester.pumpAndSettle();

      final stored = await SharedPreferencesAsync().getInt('last_backup_at');
      expect(stored != null, recorded);
    });
  }

  testWidgets('cancel leaves data', (tester) async {
    files.picked = sampleFile();
    await pump(tester, const BackupScreen());

    await restore(tester, answer: 'انصراف');

    expect(await accountNames(), isEmpty);
  });

  testWidgets('confirm replaces data and resets the filter', (tester) async {
    files.picked = sampleFile();
    await pump(tester, const BackupScreen());
    container.read(transactionFilterProvider.notifier).state =
        const TransactionFilter(accountId: 99);

    await restore(tester, answer: 'بازیابی');

    expect(await accountNames(), ['نقدی', 'بانک']);
    expect(container.read(transactionFilterProvider).accountId, isNull);
  });

  testWidgets('a restore runs recurring generation', (tester) async {
    final data = sampleBackup();
    // Income is what is still recorded by itself.
    final rule = data.recurring.single.copyWith(
      type: TransactionType.income,
      frequency: RecurrenceFrequency.daily,
      startDate: DateTime.now().subtract(const Duration(days: 10)),
      lastGeneratedDate: DateTime.now().subtract(const Duration(days: 3)),
    );
    files.picked = encodeBackup(
      BackupData(
        accounts: data.accounts,
        categories: data.categories,
        transactions: const [],
        recurring: [rule],
      ),
      createdAt: DateTime.now(),
    );
    await pump(tester, const BackupScreen());

    await restore(tester, answer: 'بازیابی');

    expect(await db.select(db.transactionEntries).get(), isNotEmpty);
  });

  testWidgets('a version 1 file warns that limits and goals will go', (
    tester,
  ) async {
    files.picked =
        '{"version":1,"accounts":[],"categories":[],"transactions":[],'
        '"recurring":[]}';
    await pump(tester, const BackupScreen());

    await tester.tap(find.text('بازیابی از فایل'));
    await tester.pumpAndSettle();

    expect(find.textContaining('سقف‌ها و هدف‌های فعلی'), findsOneWidget);
  });

  testWidgets('a version 2 file warns that investments will go', (
    tester,
  ) async {
    files.picked =
        '{"version":2,"accounts":[],"categories":[],"transactions":[],'
        '"recurring":[],"budgets":[],"goals":[]}';
    await pump(tester, const BackupScreen());

    await tester.tap(find.text('بازیابی از فایل'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('سرمایه‌ها و فروش‌های فعلی پاک می‌شوند'),
      findsOneWidget,
    );
  });

  testWidgets('a version 4 file warns that claims will go', (tester) async {
    files.picked =
        '{"version":4,"accounts":[],"categories":[],"transactions":[],'
        '"recurring":[],"budgets":[],"goals":[],"investments":[],'
        '"sales":[],"debts":[],"investmentPayments":[]}';
    await pump(tester, const BackupScreen());

    await tester.tap(find.text('بازیابی از فایل'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('طلب و بدهی‌های فعلی پاک می‌شوند.'),
      findsOneWidget,
    );
    expect(find.textContaining('وام و قسط‌های فعلی'), findsNothing);
  });

  testWidgets('invalid file shows a message', (tester) async {
    files.picked = '{';
    await pump(tester, const BackupScreen());

    await tester.tap(find.text('بازیابی از فایل'));
    await tester.pumpAndSettle();

    expect(find.text('این فایل پشتیبان معتبر نیست'), findsOneWidget);
  });

  testWidgets('a filter on a removed account does not crash the list', (
    tester,
  ) async {
    await pump(tester, const TransactionsScreen());
    container.read(transactionFilterProvider.notifier).state =
        const TransactionFilter(accountId: 99);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('a backup older than 30 days shows how old it is', (
    tester,
  ) async {
    await SharedPreferencesAsync().setInt(
      'last_backup_at',
      DateTime.now().subtract(const Duration(days: 45)).millisecondsSinceEpoch,
    );
    await pump(tester, const BackupScreen());

    expect(find.textContaining('45 روز'), findsOneWidget);
  });
}
