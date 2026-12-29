import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/utils/currency_format.dart';
import 'package:financial_management/features/backup/data/backup_repository.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';
import 'package:financial_management/features/debts/domain/installment_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// A service with a split purchase, and a fixed-monthly and an unscheduled
  /// purchase joined to it.
  Future<BackupData> sample() async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final service = await db
        .into(db.creditServices)
        .insert(
          CreditServicesCompanion.insert(name: 'اسنپ‌پی', creditLimit: 3000),
        );
    Future<void> debt(DebtsCompanion row) => db
        .into(db.debts)
        .insert(
          row.copyWith(
            date: Value(DateTime(2026, 5)),
            serviceId: Value(service),
          ),
        );
    await debt(
      DebtsCompanion.insert(
        kind: DebtKind.purchase,
        name: const Value('کفش'),
        total: const Value(400),
        paidBefore: const Value(100),
        cashPart: const Value(300),
        installments: Value(
          encodePlan([
            (date: DateTime(2026, 5), amount: 325),
            (date: DateTime(2026, 6), amount: 25),
            (date: DateTime(2026, 7), amount: 25),
            (date: DateTime(2026, 8), amount: 25),
          ]),
        ),
      ),
    );
    await debt(
      DebtsCompanion.insert(
        kind: DebtKind.purchase,
        name: const Value('گوشی'),
        total: const Value(900),
        monthly: const Value(300),
        firstDue: Value(DateTime(2026, 6)),
      ),
    );
    await debt(
      DebtsCompanion.insert(
        kind: DebtKind.purchase,
        name: const Value('میز'),
        total: const Value(500),
      ),
    );
    return BackupRepository(db).read();
  }

  Map<String, dynamic> encoded(BackupData data) =>
      jsonDecode(encodeBackup(data, createdAt: DateTime(2026, 6)))
          as Map<String, dynamic>;

  Map<String, dynamic> version14(BackupData data) {
    final json = encoded(data)
      ..['version'] = 14
      ..remove('creditServices');
    for (final debt in json['debts'] as List) {
      (debt as Map<String, dynamic>)
        ..remove('serviceId')
        ..remove('cashPart')
        ..['paidBefore'] = 0;
    }
    return json;
  }

  test('services and their purchases come back', () async {
    final data = decodeBackup(jsonEncode(encoded(await sample())));
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = BackupRepository(db);
    await repository.replaceAll(data);
    // Over data already there, too.
    await repository.replaceAll(data);
    final services = await db.select(db.creditServices).get();
    expect(services, data.creditServices);
    expect(services.single.creditLimit, 3000);
    expect(await db.select(db.debts).get(), data.debts);
    expect(
      [for (final d in data.debts) (d.serviceId, d.cashPart)],
      [(1, 300), (1, 0), (1, 0)],
    );
  });

  test('a version 14 file has no services', () async {
    final data = decodeBackup(jsonEncode(version14(await sample())));
    expect(data.creditServices, isEmpty);
    expect([for (final d in data.debts) d.serviceId], [null, null, null]);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = BackupRepository(db);
    await repository.replaceAll(await sample());
    await repository.replaceAll(data);
    expect(await db.select(db.creditServices).get(), isEmpty);
  });

  test('an older file is scaled to hundredths, services included', () async {
    final data = await sample();
    moneyScale = 100;
    addTearDown(() => moneyScale = 1);
    // Version 10 was the last in whole units; it had no services.
    final json = version14(data)..['version'] = 10;
    expect(decodeBackup(jsonEncode(json)).debts.first.total, 40000);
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

    refused((j) => j['debts'][0]['serviceId'] = 99);
    refused((j) => j['debts'][0]['cashPart'] = -1);
    refused((j) => j['creditServices'][0]['creditLimit'] = -1);
    refused(
      (j) => j['creditServices'].add(
        Map<String, dynamic>.of(j['creditServices'][0]),
      ),
    );
    // More paid before than the whole purchase.
    refused((j) => j['debts'][0]['paidBefore'] = 500);
    refused((j) => j['debts'][0]['total'] = 500);
    refused((j) {
      j['debts'][0]
        ..['kind'] = DebtKind.loan.index
        ..['installments'] = null;
    });
  });
}
