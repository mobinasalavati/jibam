import 'dart:io';

import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:flutter_test/flutter_test.dart';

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
  await db
      .into(db.transactionEntries)
      .insert(
        TransactionEntriesCompanion.insert(
          amount: 50,
          date: date,
          accountId: account,
          type: TransactionType.expense,
        ),
      );
  await db.into(db.debts).insert(DebtsCompanion.insert(kind: DebtKind.loan));
}

Future<void> expectKeptAndUsable(AppDatabase db) async {
  expect((await db.select(db.transactionEntries).get()).single.amount, 50);
  expect(await db.select(db.debts).get(), hasLength(1));
  final claim = await db
      .into(db.claims)
      .insert(
        ClaimsCompanion.insert(
          person: 'علی',
          direction: ClaimDirection.theyOwe,
          amount: 300,
          date: date,
        ),
      );
  await db
      .into(db.claimPayments)
      .insert(
        ClaimPaymentsCompanion.insert(claimId: claim, amount: 100, date: date),
      );
  expect((await db.select(db.claims).get()).single.note, '');
}

void main() {
  test(
    'a version 5 database gets the claim tables and keeps its rows',
    () async {
      final file = await databaseFile();
      final old = AppDatabase(NativeDatabase(file));
      await fill(old);
      await old.customStatement('DROP TABLE claim_payments');
      await old.customStatement('DROP TABLE claims');
      await old.customStatement('PRAGMA user_version = 5');
      await old.close();

      final db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);
      await expectKeptAndUsable(db);
    },
  );

  test('an interrupted upgrade can run again', () async {
    final file = await databaseFile();
    final old = AppDatabase(NativeDatabase(file));
    await fill(old);
    await old.customStatement('PRAGMA user_version = 5');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    await expectKeptAndUsable(db);
  });
}
