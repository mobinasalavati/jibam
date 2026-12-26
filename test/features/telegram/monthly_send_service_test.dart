import 'dart:convert';

import 'package:financial_management/core/calendar/jalali_month.dart';
import 'package:financial_management/features/telegram/data/telegram_client.dart';
import 'package:financial_management/features/telegram/data/telegram_settings_store.dart';
import 'package:financial_management/features/telegram/domain/monthly_send_service.dart';
import 'package:financial_management/features/reports/domain/report_period.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../backup/sample_backup.dart';

class FakeClient implements TelegramClient {
  final sent = <String>[];
  int reportsBeforeFailure = 1 << 30;
  bool filesFail = false;

  @override
  Future<void> sendMessage(String token, int chatId, String text) async =>
      fail('reports are sent as files');

  @override
  Future<void> sendDocument(
    String token,
    int chatId,
    String fileName,
    List<int> bytes,
  ) async {
    if (fileName.endsWith('.pdf')) {
      if (reportsBeforeFailure-- <= 0) {
        throw const TelegramException(TelegramError.network);
      }
      sent.add(utf8.decode(bytes));
    } else {
      if (filesFail) throw const TelegramException(TelegramError.network);
      sent.add('file $fileName');
    }
  }

  @override
  Future<List<TelegramChat>> findChats(String token) async => const [];
}

void main() {
  late FakeClient client;
  late TelegramSettingsStore store;
  late MonthlySendService service;
  // Dey 1405; with the last report in Mehr, Aban and Azar are due.
  final now = DateTime(2026, 12, 26);
  const mehr = JalaliMonth(1405, 7);
  const azar = JalaliMonth(1405, 9);

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    client = FakeClient();
    store = TelegramSettingsStore(
      const FlutterSecureStorage(),
      SharedPreferencesAsync(),
    );
    // Drawing is tested with the report; here its title stands for the file.
    service = MonthlySendService(
      client,
      store,
      () async => sampleBackup(),
      render: ({required period, required data, required now,
              withoutGold = false}) async =>
          utf8.encode('${period.label}${withoutGold ? ' بدون طلا' : ''}'),
    );
    // Connecting in Aban marks Mehr as already sent.
    await store.connect(
      '12:ab',
      const TelegramChat(7, 'سارا'),
      DateTime(2026, 11, 1),
    );
  });

  test('sends each due month and one file', () async {
    await service.sendDue(now);

    expect(client.sent, hasLength(3));
    expect(client.sent[0], 'آبان 1405');
    expect(client.sent[1], 'آذر 1405');
    expect(client.sent[2], 'file Jibam-backup-2026-12-26.json');
    final settings = (await store.read())!;
    expect(settings.sentUntil, azar.endExclusive);
    expect(settings.lastFileMonth, azar);
    expect(settings.lastSuccessAt, now);
  });

  test('does nothing when not connected or nothing is due', () async {
    await store.disconnect();
    await service.sendDue(now);
    await store.connect('12:ab', const TelegramChat(7, 'سارا'), now);
    await service.sendDue(now);

    expect(client.sent, isEmpty);
  });

  test('keeps the months already delivered when a later report fails', () async {
    client.reportsBeforeFailure = 1;

    await expectLater(service.sendDue(now), throwsA(isA<TelegramException>()));

    final settings = (await store.read())!;
    expect(settings.sentUntil, const JalaliMonth(1405, 8).endExclusive);
    expect(settings.lastFileMonth, mehr);
  });

  test('after a failed file, the retry sends only the file', () async {
    client.filesFail = true;
    await expectLater(service.sendDue(now), throwsA(isA<TelegramException>()));
    expect((await store.read())!.lastFileMonth, mehr);
    client.sent.clear();
    client.filesFail = false;

    await service.sendDue(now);

    expect(client.sent, ['file Jibam-backup-2026-12-26.json']);
  });

  test('send now sends this month to date and changes no month', () async {
    await service.sendNow(now);

    expect(client.sent, hasLength(2));
    expect(client.sent[0], 'دی 1405');
    final settings = (await store.read())!;
    expect(settings.sentUntil, mehr.endExclusive);
    expect(settings.lastFileMonth, mehr);
    expect(settings.lastSuccessAt, now);
  });

  test('a weekly schedule starts with the week it was chosen in', () async {
    await store.setFrequency(PeriodKind.week, now);
    await service.sendDue(DateTime(2027, 1, 2));

    expect(client.sent.first, '1405/10/05 تا 1405/10/11');
    expect((await store.read())!.sentUntil, DateTime(2027, 1, 2));
  });

  test('sends a chosen period without moving the schedule', () async {
    await service.sendPeriod(
      ReportPeriod.of(PeriodKind.year, now),
      now,
      withoutGold: true,
    );

    expect(client.sent, ['سال 1405 بدون طلا']);
    expect((await store.read())!.sentUntil, mehr.endExclusive);
  });

  test('an unreadable token asks to connect again', () async {
    FlutterSecureStorage.setMockInitialValues({});

    await expectLater(
      service.sendDue(now),
      throwsA(
        isA<TelegramException>().having(
          (e) => e.kind,
          'kind',
          TelegramError.badToken,
        ),
      ),
    );
  });
}
