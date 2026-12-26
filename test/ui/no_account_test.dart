import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/database_provider.dart';
import 'package:financial_management/features/transactions/presentation/transaction_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('an expense is saved with only an amount and a category', (
    tester,
  ) async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);

    for (final amount in ['1000', '2000']) {
      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey(amount),
          overrides: [databaseProviderOverride(db)],
          child: const MaterialApp(home: TransactionFormScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('حساب'), findsNothing);
      expect(find.text('انتقال'), findsNothing);

      await tester.enterText(find.byType(TextFormField).first, amount);
      await tester.tap(find.byType(DropdownButtonFormField<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('خوراک و کافه').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ذخیره'));
      await tester.pumpAndSettle();
    }

    // Both went into the one account made behind the scenes.
    final entries = await db.select(db.transactionEntries).get();
    final accounts = await db.select(db.accounts).get();
    expect([for (final e in entries) e.amount], [1000, 2000]);
    expect({for (final e in entries) e.accountId}, {accounts.single.id});
  });
}
