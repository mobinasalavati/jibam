import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('upgrades a version 14 database keeping goals and entries', () async {
    final dir = Directory.systemTemp.createTempSync('jibam');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/db.sqlite');

    final old = AppDatabase(NativeDatabase(file));
    Future<void> goal(String name, int saved, bool counts) => old
        .into(old.goals)
        .insert(
          GoalsCompanion.insert(
            name: name,
            targetAmount: 1000,
            savedAmount: Value(saved),
            targetDate: DateTime(2027),
            countsInvestments: Value(counts),
          ),
        );
    await goal('empty', 0, false);
    await goal('typed', 400, false);
    await goal('counting', 300, true);
    final account = await old
        .into(old.accounts)
        .insert(AccountsCompanion.insert(name: 'a', type: AccountType.cash));
    await old
        .into(old.transactionEntries)
        .insert(
          TransactionEntriesCompanion.insert(
            amount: 900,
            date: DateTime(2026, 12, 15),
            accountId: account,
            type: TransactionType.expense,
          ),
        );
    await old.customStatement(
      'ALTER TABLE transaction_entries DROP COLUMN goal_id',
    );
    await old.customStatement('ALTER TABLE goals DROP COLUMN done_at');
    await old.customStatement('ALTER TABLE goals DROP COLUMN sale_pending');
    await old.customStatement('DROP TABLE item_prices');
    await old.customStatement('DROP TABLE saving_plans');
    await old.customStatement('PRAGMA user_version = 14');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final goals = await db.select(db.goals).get();
    expect(
      [
        for (final g in goals)
          (g.name, g.savedAmount, g.countsInvestments, g.doneAt, g.salePending),
      ],
      [
        ('empty', 0, true, null, false),
        ('typed', 400, false, null, false),
        ('counting', 300, true, null, false),
      ],
    );
    final entry = (await db.select(db.transactionEntries).get()).single;
    expect((entry.amount, entry.goalId), (900, null));
    expect(await db.select(db.itemPrices).get(), isEmpty);
    expect(await db.select(db.savingPlans).get(), isEmpty);
    expect(db.schemaVersion, 16);
  });
}
