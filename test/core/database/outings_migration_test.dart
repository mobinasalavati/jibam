import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/categories/data/category_repository.dart';
import 'package:flutter_test/flutter_test.dart';

final date = DateTime(2026, 5, 1);

/// The two tables that gain a column, as schema version 6 created them.
const _v6Claims =
    'CREATE TABLE "claims" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
    '"person" TEXT NOT NULL, "direction" INTEGER NOT NULL, '
    '"amount" INTEGER NOT NULL, "date" INTEGER NOT NULL, '
    '"note" TEXT NOT NULL DEFAULT \'\')';
const _v6Transactions =
    'CREATE TABLE "transaction_entries" ("id" INTEGER NOT NULL PRIMARY KEY '
    'AUTOINCREMENT, "amount" INTEGER NOT NULL, "date" INTEGER NOT NULL, '
    '"account_id" INTEGER NOT NULL REFERENCES accounts (id), '
    '"category_id" INTEGER NULL REFERENCES categories (id), '
    '"note" TEXT NOT NULL DEFAULT \'\', "type" INTEGER NOT NULL, '
    '"to_account_id" INTEGER NULL REFERENCES accounts (id), '
    '"debt_id" INTEGER NULL REFERENCES debts (id), '
    '"before_schedule" INTEGER NULL CHECK ("before_schedule" IN (0, 1)))';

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
}

Future<void> rebuild(AppDatabase db, String table, String create) async {
  final columns = (await db.customSelect('PRAGMA table_info($table)').get())
      .map((c) => c.read<String>('name'))
      .where(
        (name) =>
            !const {
              'outing_id',
              'outing_person_id',
              'gift_id',
              'due_id',
              'goal_id',
              'entered_at',
            }.contains(name),
      )
      .join(', ');
  await db.customStatement('CREATE TABLE kept AS SELECT $columns FROM $table');
  await db.customStatement('DROP TABLE $table');
  await db.customStatement(create);
  await db.customStatement(
    'INSERT INTO $table ($columns) SELECT $columns FROM kept',
  );
  await db.customStatement('DROP TABLE kept');
}

/// Takes a current database back to what schema version 6 had.
Future<void> toVersion6(AppDatabase db) async {
  await db.customStatement('PRAGMA foreign_keys = OFF');
  await rebuild(db, 'claims', _v6Claims);
  await rebuild(db, 'transaction_entries', _v6Transactions);
  for (final table in [
    'outing_shares',
    'outing_costs',
    'outing_people',
    'outings',
  ]) {
    await db.customStatement('DROP TABLE $table');
  }
  await db.customStatement('PRAGMA user_version = 6');
}

Future<int> addOuting(AppDatabase db) async {
  final category = (await db.select(db.categories).get()).first.id;
  return db
      .into(db.outings)
      .insert(
        OutingsCompanion.insert(title: 'شام', date: date, categoryId: category),
      );
}

Future<void> expectKeptAndUsable(AppDatabase db) async {
  final entry = (await db.select(db.transactionEntries).get()).single;
  expect(entry.amount, 50);
  expect(entry.outingId, isNull);
  final claim = (await db.select(db.claims).get()).single;
  expect(claim.amount, 300);
  expect(claim.outingPersonId, isNull);
  expect((await db.select(db.claimPayments).get()).single.claimId, claim.id);

  final outing = await addOuting(db);
  final person = await db
      .into(db.outingPeople)
      .insert(
        OutingPeopleCompanion.insert(outingId: outing, name: 'من', isMe: true),
      );
  await (db.update(db.claims)..where((c) => c.id.equals(claim.id))).write(
    ClaimsCompanion(outingPersonId: Value(person)),
  );
  await db
      .update(db.transactionEntries)
      .write(TransactionEntriesCompanion(outingId: Value(outing)));
}

void main() {
  Future<AppDatabase> reopened(
    Future<void> Function(AppDatabase old) downgrade,
  ) async {
    final file = await databaseFile();
    final old = AppDatabase(NativeDatabase(file));
    await fill(old);
    await downgrade(old);
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    return db;
  }

  test(
    'a version 6 database gets the outing tables and keeps its rows',
    () async {
      await expectKeptAndUsable(await reopened(toVersion6));
    },
  );

  test('a version 5 database upgrades', () async {
    final db = await reopened((old) async {
      await toVersion6(old);
      await old.customStatement('DROP TABLE claim_payments');
      await old.customStatement('DROP TABLE claims');
      await old.customStatement('PRAGMA user_version = 5');
    });
    expect(
      (await db.select(db.transactionEntries).get()).single.outingId,
      null,
    );
    expect(await db.select(db.claims).get(), isEmpty);
    await addOuting(db);
  });

  test('an interrupted upgrade can run again', () async {
    final db = await reopened(
      (old) => old.customStatement('PRAGMA user_version = 6'),
    );
    await expectKeptAndUsable(db);
  });

  test('a category used by an outing cannot be deleted', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await addOuting(db);
    final category = (await db.select(db.outings).get()).single.categoryId;

    await expectLater(
      CategoryRepository(db).delete(category),
      throwsStateError,
    );
  });
}
