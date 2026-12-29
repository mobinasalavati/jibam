import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/utils/currency_format.dart';
import 'package:financial_management/features/backup/data/backup_repository.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// A bought goal with its expense, a typed saving, a price and a saving.
  Future<BackupData> sample() async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final account = await db
        .into(db.accounts)
        .insert(AccountsCompanion.insert(name: 'a', type: AccountType.cash));
    Future<int> goal(String name, int saved, {DateTime? doneAt}) => db
        .into(db.goals)
        .insert(
          GoalsCompanion.insert(
            name: name,
            targetAmount: 1000,
            savedAmount: Value(saved),
            targetDate: DateTime(2027),
            doneAt: Value(doneAt),
            salePending: Value(doneAt != null),
          ),
        );
    final car = await goal('car', 0, doneAt: DateTime(2026, 5, 1));
    await goal('trip', 300);
    await db
        .into(db.transactionEntries)
        .insert(
          TransactionEntriesCompanion.insert(
            amount: 900,
            date: DateTime(2026, 5, 2),
            accountId: account,
            type: TransactionType.expense,
            goalId: Value(car),
          ),
        );
    await db
        .into(db.itemPrices)
        .insert(
          ItemPricesCompanion.insert(
            key: '0|-1|0|',
            price: 50,
            date: DateTime(2026, 6, 1),
          ),
        );
    await db
        .into(db.savingPlans)
        .insert(
          SavingPlansCompanion.insert(id: const Value(1), monthly: 70),
        );
    return BackupRepository(db).read();
  }

  Map<String, dynamic> encoded(BackupData data) =>
      jsonDecode(encodeBackup(data, createdAt: DateTime(2026, 6)))
          as Map<String, dynamic>;

  /// [data] as a version 13 file would have held it.
  Map<String, dynamic> version13(BackupData data) {
    final json = encoded(data)
      ..['version'] = 13
      ..remove('prices')
      ..remove('monthlySaving');
    for (final goal in json['goals'] as List) {
      (goal as Map<String, dynamic>)
        ..remove('doneAt')
        ..remove('salePending');
    }
    for (final entry in json['transactions'] as List) {
      (entry as Map<String, dynamic>).remove('goalId');
    }
    return json;
  }

  test('prices, the saving and bought goals come back', () async {
    final data = decodeBackup(jsonEncode(encoded(await sample())));
    expect(data.prices.single.price, 50);
    expect(data.monthlySaving, 70);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = BackupRepository(db);
    await repository.replaceAll(data);
    // Over data already there, too.
    await repository.replaceAll(data);
    expect(await db.select(db.itemPrices).get(), data.prices);
    expect((await db.select(db.savingPlans).get()).single.monthly, 70);
    expect(await db.select(db.goals).get(), data.goals);
    expect(data.goals.first.doneAt, DateTime(2026, 5, 1));
    expect(data.goals.first.salePending, isTrue);
    expect(data.transactions.single.goalId, data.goals.first.id);
  });

  test('a version 13 file has no prices and counts for empty goals', () async {
    final data = decodeBackup(jsonEncode(version13(await sample())));
    expect(data.prices, isEmpty);
    expect(data.monthlySaving, null);
    expect(
      [for (final g in data.goals) (g.countsInvestments, g.doneAt)],
      [(true, null), (false, null)],
    );
    expect(data.transactions.single.goalId, null);

    // Restoring it removes the prices and saving that were there.
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = BackupRepository(db);
    await repository.replaceAll(await sample());
    await repository.replaceAll(data);
    expect(await db.select(db.itemPrices).get(), isEmpty);
    expect(await db.select(db.savingPlans).get(), isEmpty);
  });

  test('a version 10 file is still scaled to hundredths', () async {
    final json = version13(await sample())..['version'] = 10;
    moneyScale = 100;
    addTearDown(() => moneyScale = 1);
    final data = decodeBackup(jsonEncode(json));
    expect(data.goals.last.targetAmount, 100000);
    expect(data.goals.last.savedAmount, 30000);
  });

  test('bad values are refused', () async {
    final good = jsonEncode(encoded(await sample()));
    void refused(void Function(Map<String, dynamic> json) breakIt) {
      final json = jsonDecode(good) as Map<String, dynamic>;
      breakIt(json);
      expect(
        () => decodeBackup(jsonEncode(json)),
        throwsA(isA<BackupFormatException>()),
      );
    }

    refused((j) => j['prices'][0]['price'] = 0);
    refused((j) => j['prices'].add(Map<String, dynamic>.of(j['prices'][0])));
    refused((j) => j['monthlySaving'] = 0);
    refused((j) => j['transactions'][0]['goalId'] = 99);
  });
}
