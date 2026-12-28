import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:financial_management/app.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/database_provider.dart';
import 'package:financial_management/core/database/storage_status.dart';
import 'package:financial_management/core/utils/currency_format.dart';
import 'package:financial_management/core/utils/currency_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

Future<void> pumpApp(WidgetTester tester) async {
  final db = AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(db.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProviderOverride(db),
        storageStatusProvider.overrideWithValue(StorageStatus.persistent),
      ],
      child: const FinanceApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  tearDown(() => currencyUnit = CurrencyUnit.toman);

  test('money is written with the chosen unit', () {
    expect(formatToman(1500), '1,500 تومان');
    currencyUnit = CurrencyUnit.dollar;
    expect(formatToman(1500), '1,500 دلار');
  });

  testWidgets('choosing a unit in the menu changes the whole app', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('تومان'), findsWidgets);

    await tester.tap(find.byTooltip('منو'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('واحد پول'),
      200,
      scrollable: find
          .descendant(of: find.byType(Drawer), matching: find.byType(Scrollable))
          .first,
    );
    await tester.ensureVisible(find.text('واحد پول'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('واحد پول'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('یورو'));
    await tester.pumpAndSettle();

    expect(find.text('تومان'), findsNothing);
    expect(find.text('یورو'), findsWidgets);
    expect(await const CurrencyStore().read(), CurrencyUnit.euro);
  });
}
