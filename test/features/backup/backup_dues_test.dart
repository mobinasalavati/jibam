import 'dart:convert';

import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/backup/data/backup_repository.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';
import 'package:financial_management/features/recurring/data/recurring_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// One rule with a paid month and a skipped one.
  Future<BackupData> sample() async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final account = await db
        .into(db.accounts)
        .insert(AccountsCompanion.insert(name: 'a', type: AccountType.cash));
    final repository = RecurringRepository(db);
    final rule = await repository.add(
      amount: 900,
      accountId: account,
      type: TransactionType.expense,
      frequency: RecurrenceFrequency.monthly,
      startDate: DateTime(2026, 4, 10),
      startIsDue: true,
    );
    await repository.pay(rule, DateTime(2026, 4, 10), date: DateTime(2026, 4, 11));
    await repository.skip(rule, DateTime(2026, 5, 10));
    return BackupRepository(db).read();
  }

  Map<String, dynamic> encoded(BackupData data) =>
      jsonDecode(encodeBackup(data, createdAt: DateTime(2026, 6)))
          as Map<String, dynamic>;

  test('dues and their payments come back', () async {
    final data = decodeBackup(jsonEncode(encoded(await sample())));
    expect(data.recurring.single.startIsDue, isTrue);
    expect([for (final d in data.recurringDues) d.skipped], [false, true]);
    expect(data.transactions.single.dueId, data.recurringDues.first.id);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = BackupRepository(db);
    await repository.replaceAll(data);
    // Over data already there, too.
    await repository.replaceAll(data);
    expect(await db.select(db.recurringDues).get(), data.recurringDues);
  });

  test('a version 12 file has no dues', () async {
    final json = encoded(await sample())
      ..['version'] = 12
      ..remove('recurringDues');
    final data = decodeBackup(jsonEncode(json));
    expect(data.recurringDues, isEmpty);
    expect(data.recurring.single.startIsDue, isFalse);
    expect(data.transactions.single.dueId, null);
  });

  test('broken links are refused', () async {
    final good = jsonEncode(encoded(await sample()));
    void refused(void Function(Map<String, dynamic> json) breakIt) {
      final json = jsonDecode(good) as Map<String, dynamic>;
      breakIt(json);
      expect(
        () => decodeBackup(jsonEncode(json)),
        throwsA(isA<BackupFormatException>()),
      );
    }

    refused((j) => j['recurringDues'][0]['recurringId'] = 99);
    refused((j) => j['recurringDues'][0]['day'] = 20261399);
    refused((j) => j['recurringDues'][0]['amount'] = 0);
    refused((j) => j['recurringDues'][1]['day'] = j['recurringDues'][0]['day']);
    refused((j) => j['transactions'][0]['dueId'] = 99);
    refused((j) => j['transactions'][0]['type'] = TransactionType.income.index);
    refused((j) {
      final copy = Map<String, dynamic>.of(j['transactions'][0] as Map<String, dynamic>)
        ..['id'] = 500;
      (j['transactions'] as List).add(copy);
    });
  });
}
