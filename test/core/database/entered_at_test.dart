import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/backup/data/backup_repository.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';
import 'package:financial_management/features/investments/data/investment_repository.dart';
import 'package:financial_management/features/transactions/data/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';

final entered = DateTime(2026, 12, 1, 10, 30);

Future<void> addRows(AppDatabase db, {DateTime? at}) async {
  final stamp = at == null ? const Value<DateTime?>.absent() : Value(at);
  final account = await db
      .into(db.accounts)
      .insert(
        AccountsCompanion.insert(
          name: 'a',
          type: AccountType.cash,
          openingBalance: const Value(0),
        ),
      );
  await db
      .into(db.transactionEntries)
      .insert(
        TransactionEntriesCompanion.insert(
          amount: 5,
          date: DateTime(2026, 12),
          accountId: account,
          type: TransactionType.expense,
          enteredAt: stamp,
        ),
      );
  await db
      .into(db.investments)
      .insert(
        InvestmentsCompanion.insert(
          amount: 7,
          date: DateTime(2026, 12),
          kind: InvestmentKind.goldMelted,
          quantity: const Value(1),
          enteredAt: stamp,
        ),
      );
}

void main() {
  test('a new row keeps when it was entered', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final before = DateTime.now().subtract(const Duration(seconds: 2));
    await addRows(db);

    final entry = (await db.select(db.transactionEntries).get()).single;
    final purchase = (await db.select(db.investments).get()).single;
    expect(entry.enteredAt!.isAfter(before), isTrue);
    expect(purchase.enteredAt!.isAfter(before), isTrue);
  });

  test('editing keeps when it was entered', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await addRows(db, at: entered);
    final entry = (await db.select(db.transactionEntries).get()).single;
    final purchase = (await db.select(db.investments).get()).single;

    // The forms build their rows without it.
    await TransactionRepository(db).update(
      TransactionEntry(
        id: entry.id,
        amount: 9,
        date: entry.date,
        accountId: entry.accountId,
        note: '',
        type: entry.type,
      ),
    );
    await InvestmentRepository(db).savePurchase(
      InvestmentsCompanion(
        id: Value(purchase.id),
        amount: const Value(9),
        date: Value(purchase.date),
        kind: Value(purchase.kind),
        quantity: const Value(1),
      ),
    );

    final edited = (await db.select(db.transactionEntries).get()).single;
    final bought = (await db.select(db.investments).get()).single;
    expect((edited.amount, edited.enteredAt), (9, entered));
    expect((bought.amount, bought.enteredAt), (9, entered));
  });

  test('a backup keeps it, and rows without it stay without', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await addRows(db, at: entered);
    final repository = BackupRepository(db);
    final text = encodeBackup(await repository.read(), createdAt: entered);

    await repository.replaceAll(decodeBackup(text));
    final again = await repository.read();
    expect(again.transactions.single.enteredAt, entered);
    expect(again.investments.single.enteredAt, entered);

    final old = text
        .replaceFirst('"version":$backupVersion', '"version":15')
        .replaceAll(RegExp(r',"enteredAt":\d+'), '');
    await repository.replaceAll(decodeBackup(old));
    final restored = await repository.read();
    expect(restored.transactions.single.enteredAt, isNull);
    expect(restored.investments.single.enteredAt, isNull);
  });

  test('upgrades a version 16 database, leaving old rows without it', () async {
    final dir = Directory.systemTemp.createTempSync('jibam');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/db.sqlite');

    final old = AppDatabase(NativeDatabase(file));
    await addRows(old);
    for (final table in [
      'transaction_entries',
      'investments',
      'investment_top_ups',
      'investment_sales',
      'investment_payments',
    ]) {
      await old.customStatement('ALTER TABLE $table DROP COLUMN entered_at');
    }
    await old.customStatement('PRAGMA user_version = 16');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect(
      (await db.select(db.transactionEntries).get()).single.enteredAt,
      isNull,
    );
    expect((await db.select(db.investments).get()).single.enteredAt, isNull);
    expect(db.schemaVersion, 18);
  });
}
