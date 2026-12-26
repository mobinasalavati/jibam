import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/database_provider.dart';
import 'package:financial_management/features/accounts/presentation/account_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });

  tearDown(() => db.close());

  Future<void> pump(WidgetTester tester, Widget home) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProviderOverride(db)],
        child: MaterialApp(home: home),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a new account says what an account is', (tester) async {
    await pump(tester, const AccountFormScreen());

    expect(find.textContaining('جایی که پولتان را نگه می‌دارید'), findsOneWidget);
  });

  testWidgets('the opening balance can be corrected later', (tester) async {
    final id = await db
        .into(db.accounts)
        .insert(
          AccountsCompanion.insert(
            name: 'کیف پول',
            type: AccountType.cash,
            openingBalance: const Value(0),
          ),
        );
    final account = await db.select(db.accounts).getSingle();
    await pump(tester, AccountFormScreen(account: account));

    await tester.enterText(find.byType(TextFormField).last, '۲۵۰۰');
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    final saved = await db.select(db.accounts).getSingle();
    expect(saved.id, id);
    expect(saved.openingBalance, 2500);
  });
}
