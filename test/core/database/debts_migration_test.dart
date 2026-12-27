import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:flutter_test/flutter_test.dart';

import 'v1_schema.dart';

final date = DateTime(2026, 5, 1);

Future<File> databaseFile() async {
  final dir = Directory.systemTemp.createTempSync('jibam');
  addTearDown(() => dir.deleteSync(recursive: true));
  return File('${dir.path}/db.sqlite');
}

Future<void> fill(AppDatabase db) async {
  final account = await db
      .into(db.accounts)
      .insert(AccountsCompanion.insert(name: 'نقد', type: AccountType.cash));
  for (final amount in [50, 70]) {
    await db
        .into(db.transactionEntries)
        .insert(
          TransactionEntriesCompanion.insert(
            amount: amount,
            date: date,
            accountId: account,
            type: TransactionType.expense,
          ),
        );
  }
  await db
      .into(db.investments)
      .insert(
        InvestmentsCompanion.insert(
          amount: 900,
          date: date,
          kind: InvestmentKind.coin,
          coinType: const Value(CoinType.half),
        ),
      );
}

Future<void> expectUnchanged(AppDatabase db) async {
  final entries = await db.select(db.transactionEntries).get();
  expect(entries.map((e) => e.amount), [50, 70]);
  expect(entries.map((e) => e.debtId), [null, null]);
  expect((await db.select(db.investments).get()).single.amount, 900);
  expect(await db.select(db.debts).get(), isEmpty);
  expect(await db.select(db.investmentPayments).get(), isEmpty);
}

void main() {
  test('upgrading 4 keeps every row and adds no debts', () async {
    final file = await databaseFile();
    final old = AppDatabase(NativeDatabase(file));
    await fill(old);
    for (final table in [
      'transaction_entries',
      'investment_payments',
      'debts',
    ]) {
      if (table == 'transaction_entries') {
        await old.customStatement(
          'CREATE TABLE kept AS SELECT id, amount, date, account_id, '
          'category_id, note, type, to_account_id FROM transaction_entries',
        );
      }
      await old.customStatement('DROP TABLE $table');
    }
    // The transactions table as schema 4 had it is that of schema 1.
    await old.customStatement(v1Schema[2]);
    await old.customStatement(
      'INSERT INTO transaction_entries SELECT * FROM kept',
    );
    await old.customStatement('DROP TABLE kept');
    await old.customStatement('PRAGMA user_version = 4');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    await expectUnchanged(db);
  });

  test('upgrading 1 still moves gold to investments', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final statement in v1Schema) {
            raw.execute(statement);
          }
          raw
            ..execute("INSERT INTO accounts VALUES (1, 'نقد', 0, 0)")
            ..execute(
              "INSERT INTO categories VALUES (5, 'طلا و زیورآلات', 'gold', 1, 1)",
            )
            ..execute(
              'INSERT INTO transaction_entries VALUES '
              "(9, 50, 1700000000, 1, 5, 'دستبند', 1, NULL)",
            )
            ..execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(db.close);

    expect((await db.select(db.investments).get()).single.amount, 50);
    expect(await db.select(db.transactionEntries).get(), isEmpty);
  });

  test('an interrupted upgrade runs again', () async {
    final file = await databaseFile();
    final old = AppDatabase(NativeDatabase(file));
    await fill(old);
    await old.customStatement('PRAGMA user_version = 4');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    await expectUnchanged(db);
  });
}
