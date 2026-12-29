import 'dart:io';

import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'a version 9 database gets the descriptions and keeps its rows',
    () async {
      final dir = Directory.systemTemp.createTempSync('jibam');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/db.sqlite');

      final old = AppDatabase(NativeDatabase(file));
      await old
          .into(old.investments)
          .insert(
            InvestmentsCompanion.insert(
              amount: 50,
              date: DateTime(2026, 5, 1),
              kind: InvestmentKind.coin,
            ),
          );
      for (final table in ['investments', 'investment_sales']) {
        await old.customStatement('ALTER TABLE $table DROP COLUMN description');
      }
      await old.customStatement('PRAGMA user_version = 9');
      await old.close();

      final db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);
      final row = (await db.select(db.investments).get()).single;
      expect((row.amount, row.description), (50, null));
      expect(await db.select(db.investmentSales).get(), isEmpty);
      expect(db.schemaVersion, 16);
    },
  );
}
