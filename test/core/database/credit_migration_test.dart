import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('upgrades a version 15 database keeping its purchase', () async {
    final dir = Directory.systemTemp.createTempSync('jibam');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/db.sqlite');

    final old = AppDatabase(NativeDatabase(file));
    await old
        .into(old.debts)
        .insert(
          DebtsCompanion.insert(
            kind: DebtKind.purchase,
            name: const Value('کفش'),
            total: const Value(1200),
          ),
        );
    await old.customStatement('ALTER TABLE debts DROP COLUMN service_id');
    await old.customStatement('ALTER TABLE debts DROP COLUMN cash_part');
    await old.customStatement('DROP TABLE credit_services');
    await old.customStatement('PRAGMA user_version = 15');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final debt = (await db.select(db.debts).get()).single;
    expect(
      (debt.name, debt.total, debt.serviceId, debt.cashPart),
      ('کفش', 1200, null, 0),
    );
    final id = await db
        .into(db.creditServices)
        .insert(
          CreditServicesCompanion.insert(name: 'اسنپ‌پی', creditLimit: 3000),
        );
    expect((await db.select(db.creditServices).get()).single.id, id);
    expect(db.schemaVersion, 16);
  });
}
