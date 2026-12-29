import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('upgrades a version 12 database keeping its debts as they are', () async {
    final dir = Directory.systemTemp.createTempSync('jibam');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/db.sqlite');

    final old = AppDatabase(NativeDatabase(file));
    await old
        .into(old.debts)
        .insert(
          DebtsCompanion.insert(
            kind: DebtKind.loan,
            name: const Value('بلو'),
            total: const Value(1200),
          ),
        );
    await old.customStatement('ALTER TABLE debts DROP COLUMN installments');
    await old.customStatement('PRAGMA user_version = 12');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final debt = (await db.select(db.debts).get()).single;
    expect((debt.name, debt.total, debt.installments), ('بلو', 1200, null));
    expect(db.schemaVersion, 15);
  });
}
