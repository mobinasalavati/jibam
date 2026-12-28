import 'dart:io';

import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('upgrades a version 10 database keeping its gifts', () async {
    final dir = Directory.systemTemp.createTempSync('jibam');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/db.sqlite');

    final old = AppDatabase(NativeDatabase(file));
    await old
        .into(old.gifts)
        .insert(
          GiftsCompanion.insert(
            person: 'مریم',
            title: 'عطر',
            source: GiftSource.earlier,
          ),
        );
    for (final column in ['occasion', 'to_investments']) {
      await old.customStatement('ALTER TABLE gifts DROP COLUMN $column');
    }
    await old.customStatement('PRAGMA user_version = 10');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final gift = (await db.select(db.gifts).get()).single;
    expect((gift.title, gift.occasion, gift.toInvestments), ('عطر', '', false));
    expect(db.schemaVersion, 11);
  });
}
