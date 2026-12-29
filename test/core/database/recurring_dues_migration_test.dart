import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('upgrades a version 13 database keeping rules and entries', () async {
    final dir = Directory.systemTemp.createTempSync('jibam');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/db.sqlite');

    final old = AppDatabase(NativeDatabase(file));
    final account = await old
        .into(old.accounts)
        .insert(AccountsCompanion.insert(name: 'a', type: AccountType.cash));
    await old
        .into(old.recurringTransactions)
        .insert(
          RecurringTransactionsCompanion.insert(
            amount: 900,
            accountId: account,
            type: TransactionType.expense,
            frequency: RecurrenceFrequency.monthly,
            startDate: DateTime(2026, 1, 15),
            lastGeneratedDate: DateTime(2026, 12, 15),
          ),
        );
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
    await old.customStatement('DROP INDEX one_payment_per_due');
    await old.customStatement(
      'ALTER TABLE transaction_entries DROP COLUMN due_id',
    );
    await old.customStatement(
      'ALTER TABLE recurring_transactions DROP COLUMN start_is_due',
    );
    await old.customStatement('DROP TABLE recurring_dues');
    await old.customStatement('PRAGMA user_version = 13');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final rule = (await db.select(db.recurringTransactions).get()).single;
    expect((rule.amount, rule.startIsDue), (900, false));
    final entry = (await db.select(db.transactionEntries).get()).single;
    expect(entry.dueId, null);
    expect(db.schemaVersion, 15);

    final due = await db
        .into(db.recurringDues)
        .insert(
          RecurringDuesCompanion.insert(
            recurringId: rule.id,
            day: 20270115,
            amount: 900,
          ),
        );
    Future<void> paid() => db
        .into(db.transactionEntries)
        .insert(
          TransactionEntriesCompanion.insert(
            amount: 900,
            date: DateTime(2027, 1, 15),
            accountId: account,
            type: TransactionType.expense,
            dueId: Value(due),
          ),
        );
    await paid();
    await expectLater(paid(), throwsA(anything));
  });
}
