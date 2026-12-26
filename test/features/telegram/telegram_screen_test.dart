import 'dart:convert';

import 'package:financial_management/core/calendar/jalali_month.dart';
import 'package:financial_management/features/telegram/data/telegram_client.dart';
import 'package:financial_management/features/telegram/data/telegram_settings_store.dart';
import 'package:financial_management/features/telegram/presentation/providers/telegram_provider.dart';
import 'package:financial_management/features/telegram/presentation/telegram_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

TelegramSettingsStore store() => TelegramSettingsStore(
  const FlutterSecureStorage(),
  SharedPreferencesAsync(),
);

Future<void> pumpScreen(
  WidgetTester tester,
  List<(int, String)> chats,
) async {
  final client = TelegramClient(
    MockClient(
      (_) async => http.Response.bytes(
        utf8.encode(
          jsonEncode({
            'ok': true,
            'result': [
              for (final (id, name) in chats)
                {
                  'message': {
                    'chat': {'id': id, 'type': 'private', 'first_name': name},
                  },
                },
            ],
          }),
        ),
        200,
      ),
    ),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [telegramClientProvider.overrideWithValue(client)],
      child: const MaterialApp(home: TelegramScreen()),
    ),
  );
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), '12:ab');
  await tester.tap(find.text('پیدا کردن گفتگو'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('even a single chat is confirmed before connecting', (
    tester,
  ) async {
    await pumpScreen(tester, [(7, 'سارا')]);
    expect(await store().read(), isNull);

    await tester.tap(find.text('سارا'));
    await tester.pumpAndSettle();

    final settings = (await store().read())!;
    final previous = JalaliMonth.of(DateTime.now()).previous;
    expect(settings.token, '12:ab');
    expect(settings.chatId, 7);
    expect(settings.sentUntil, previous.endExclusive);
    expect(settings.lastFileMonth, previous);
    expect(find.textContaining('سارا'), findsOneWidget);
  });

  testWidgets('several chats require a choice', (tester) async {
    await pumpScreen(tester, [(7, 'سارا'), (8, 'رضا')]);
    expect(await store().read(), isNull);

    await tester.tap(find.text('رضا'));
    await tester.pumpAndSettle();

    expect((await store().read())!.chatId, 8);
  });

  testWidgets('the token that found the chat is the one saved', (tester) async {
    await pumpScreen(tester, [(7, 'سارا')]);
    await tester.enterText(find.byType(TextField), '99:zz');

    await tester.tap(find.text('سارا'));
    await tester.pumpAndSettle();

    expect((await store().read())!.token, '12:ab');
  });

  testWidgets('no chat asks to press Start again', (tester) async {
    await pumpScreen(tester, []);

    expect(find.textContaining('دوباره Start بزنید'), findsOneWidget);
    expect(await store().read(), isNull);
  });

  testWidgets('disconnecting forgets the token', (tester) async {
    await pumpScreen(tester, [(7, 'سارا')]);
    await tester.tap(find.text('سارا'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('قطع اتصال'));
    await tester.pumpAndSettle();

    expect(await store().read(), isNull);
    expect(await const FlutterSecureStorage().readAll(), isEmpty);
  });
}
