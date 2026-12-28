import 'dart:convert';

import 'package:financial_management/features/security/data/pin_storage.dart';
import 'package:financial_management/features/security/presentation/lock_gate.dart';
import 'package:financial_management/features/security/presentation/providers/security_provider.dart';
import 'package:financial_management/features/telegram/data/telegram_client.dart';
import 'package:financial_management/features/telegram/data/telegram_settings_store.dart';
import 'package:financial_management/features/telegram/presentation/providers/telegram_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

PinStorage storage() =>
    PinStorage(const FlutterSecureStorage(), SharedPreferencesAsync());

final sent = <String>[];
var online = true;

Future<void> connect() => TelegramSettingsStore(
  const FlutterSecureStorage(),
  SharedPreferencesAsync(),
).connect('1:token', const TelegramChat(7, 'me'), DateTime.now());

Future<void> pumpGate(WidgetTester tester) async {
  final client = MockClient((request) async {
    if (!online) throw http.ClientException('offline');
    sent.add(request.bodyFields['text']!);
    return http.Response(jsonEncode({'ok': true, 'result': {}}), 200);
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        pinStorageProvider.overrideWithValue(storage()),
        biometricsAvailableProvider.overrideWith((ref) async => false),
        telegramClientProvider.overrideWithValue(TelegramClient(client)),
      ],
      child: MaterialApp(
        builder: (context, child) => LockGate(child: child!),
        home: const Scaffold(body: Text('first')),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> forgot(WidgetTester tester) async {
  await tester.tap(find.text('رمز را فراموش کرده‌ام'));
  await tester.pumpAndSettle();
}

Future<void> enterCode(WidgetTester tester, String code) async {
  await tester.enterText(
    find.widgetWithText(TextField, 'کد پیام تلگرام'),
    code,
  );
  await tester.tap(find.text('برداشتن قفل'));
  await tester.pumpAndSettle();
}

String codeIn(String message) => RegExp(r'\d{6}').firstMatch(message)![0]!;

String wrong(String code) => code == '000000' ? '111111' : '000000';

void main() {
  setUp(() {
    sent.clear();
    online = true;
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('without Telegram there is no recovery', (tester) async {
    await storage().setPin('1234');
    await pumpGate(tester);

    expect(find.text('رمز را فراموش کرده‌ام'), findsNothing);
  });

  testWidgets('the code sent to Telegram removes the lock', (tester) async {
    await storage().setPin('1234');
    await connect();
    await pumpGate(tester);

    await forgot(tester);
    await enterCode(tester, codeIn(sent.single));

    expect(find.text('first'), findsOneWidget);
    expect(await storage().isPinSet(), isFalse);
  });

  testWidgets('a wrong code keeps the lock, and five of them spend the code', (
    tester,
  ) async {
    await storage().setPin('1234');
    await connect();
    await pumpGate(tester);
    await forgot(tester);
    final code = codeIn(sent.single);

    await enterCode(tester, wrong(code));
    expect(find.text('کد نادرست است'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await enterCode(tester, wrong(code));
    }
    await enterCode(tester, code);

    expect(find.text('first'), findsNothing);
    expect(await storage().isPinSet(), isTrue);
  });

  testWidgets('a failed send says so', (tester) async {
    await storage().setPin('1234');
    await connect();
    online = false;
    await pumpGate(tester);

    await forgot(tester);

    expect(find.textContaining('اتصال اینترنت'), findsOneWidget);
  });
}
