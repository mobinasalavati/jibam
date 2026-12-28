import 'dart:io';

import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a version 8 database gets the gifts and keeps its entries', () async {
    final dir = Directory.systemTemp.createTempSync('jibam');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/db.sqlite');

    final old = AppDatabase(NativeDatabase(file));
    final account = await old
        .into(old.accounts)
        .insert(AccountsCompanion.insert(name: 'نقد', type: AccountType.cash));
    await old
        .into(old.transactionEntries)
        .insert(
          TransactionEntriesCompanion.insert(
            amount: 50,
            date: DateTime(2026, 5, 1),
            accountId: account,
            type: TransactionType.expense,
          ),
        );
    await old.customStatement(
      'ALTER TABLE transaction_entries DROP COLUMN gift_id',
    );
    await old.customStatement('DROP TABLE gifts');
    await old.customStatement('PRAGMA user_version = 8');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final entry = (await db.select(db.transactionEntries).get()).single;
    expect((entry.amount, entry.giftId), (50, null));
    expect(await db.select(db.gifts).get(), isEmpty);
    expect(db.schemaVersion, 13);
  });
}
