import 'package:financial_management/features/security/data/pin_storage.dart';
import 'package:financial_management/features/security/presentation/lock_gate.dart';
import 'package:financial_management/features/security/presentation/pin_setup_screen.dart';
import 'package:financial_management/features/security/presentation/providers/security_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

PinStorage storage() =>
    PinStorage(const FlutterSecureStorage(), SharedPreferencesAsync());

Future<void> pumpGate(WidgetTester tester, {Widget? home}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        pinStorageProvider.overrideWithValue(storage()),
        biometricsAvailableProvider.overrideWith((ref) async => false),
      ],
      child: MaterialApp(
        builder: (context, child) => LockGate(child: child!),
        home: home ?? const Scaffold(body: Text('first')),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> unlock(WidgetTester tester) async {
  await tester.enterText(find.widgetWithText(TextField, 'رمز عبور'), '1234');
  await tester.tap(find.text('ورود'));
  await tester.pumpAndSettle();
}

Future<void> pushSecond(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator)).push(
    MaterialPageRoute<void>(
      builder: (_) => const Scaffold(
        body: Column(children: [Text('second'), TextField()]),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> background(
  WidgetTester tester,
  AppLifecycleState state,
) async {
  // Flutter only allows the transitions a real app goes through.
  final down = [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    if (state == AppLifecycleState.paused) AppLifecycleState.paused,
  ];
  for (final next in [
    ...down,
    ...down.reversed.skip(1),
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(next);
  }
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  for (final state in [AppLifecycleState.paused, AppLifecycleState.hidden]) {
    testWidgets('pushed route is hidden after ${state.name}', (tester) async {
      await storage().setPin('1234');
      await pumpGate(tester);
      await unlock(tester);
      await pushSecond(tester);

      await background(tester, state);

      expect(find.text('second'), findsNothing);
      expect(find.text('ورود'), findsOneWidget);
    });
  }

  testWidgets('form text survives lock and unlock', (tester) async {
    await storage().setPin('1234');
    await pumpGate(tester);
    await unlock(tester);
    await pushSecond(tester);
    await tester.enterText(find.byType(TextField), 'abc');

    await background(tester, AppLifecycleState.paused);
    expect(find.text('abc'), findsNothing);
    await unlock(tester);

    expect(find.text('abc'), findsOneWidget);
  });

  testWidgets('flag set but credential unreadable stays locked', (tester) async {
    await storage().setPin('1234');
    FlutterSecureStorage.setMockInitialValues({});

    await pumpGate(tester);

    expect(find.text('first'), findsNothing);
    expect(find.text('ورود'), findsOneWidget);
  });

  testWidgets('no PIN never locks', (tester) async {
    await pumpGate(tester);
    await background(tester, AppLifecycleState.paused);

    expect(find.text('first'), findsOneWidget);
  });

  testWidgets('clearing the PIN removes the lock flag', (tester) async {
    await storage().setPin('1234');
    await storage().clearPin();

    expect(await storage().isPinSet(), isFalse);
  });

  testWidgets('enabling the PIN does not lock the current session', (
    tester,
  ) async {
    await pumpGate(tester, home: const PinSetupScreen());
    await tester.enterText(find.widgetWithText(TextField, 'رمز جدید'), '1234');
    await tester.enterText(find.widgetWithText(TextField, 'تکرار رمز'), '1234');
    await tester.tap(find.text('فعال کردن قفل'));
    await tester.pumpAndSettle();

    expect(find.text('ورود'), findsNothing);
  });

  Future<void> tryDisable(WidgetTester tester, String pin) async {
    await tester.enterText(find.widgetWithText(TextField, 'رمز فعلی'), pin);
    await tester.tap(find.text('غیرفعال کردن قفل'));
    await tester.pumpAndSettle();
  }

  testWidgets('a wrong PIN does not disable the lock', (tester) async {
    await storage().setPin('1234');
    await pumpGate(tester, home: const PinSetupScreen());
    await unlock(tester);

    await tryDisable(tester, '9999');

    expect(find.text('رمز نادرست است'), findsOneWidget);
    expect(await storage().isPinSet(), isTrue);
  });

  testWidgets('the current PIN disables the lock', (tester) async {
    await storage().setPin('1234');
    await pumpGate(tester, home: const PinSetupScreen());
    await unlock(tester);

    await tryDisable(tester, '۱۲۳۴');

    expect(await storage().isPinSet(), isFalse);
  });
}
