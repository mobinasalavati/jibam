import 'dart:io';

import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a version 7 database gets the new parts and keeps its goals', () async {
    final dir = Directory.systemTemp.createTempSync('jibam');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/db.sqlite');

    final old = AppDatabase(NativeDatabase(file));
    await old
        .into(old.goals)
        .insert(
          GoalsCompanion.insert(
            name: 'خانه',
            targetAmount: 100,
            targetDate: DateTime(2027),
          ),
        );
    await old.customStatement(
      'ALTER TABLE goals DROP COLUMN counts_investments',
    );
    await old.customStatement('DROP TABLE investment_top_ups');
    await old.customStatement('PRAGMA user_version = 7');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final goal = (await db.select(db.goals).get()).single;
    expect(goal.name, 'خانه');
    // Nothing was saved in it, so it now counts the investments.
    expect(goal.countsInvestments, isTrue);
    expect(await db.select(db.investmentTopUps).get(), isEmpty);
  });
}
