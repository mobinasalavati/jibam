import 'dart:io';

import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/backup/data/backup_repository.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';
import 'package:financial_management/features/budget/data/goal_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('goals of version 17 become big with one star', () async {
    final dir = await Directory.systemTemp.createTemp('stars');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    await GoalRepository(db).add(name: 'خانه', targetAmount: 100);
    await db.customStatement('ALTER TABLE goals DROP COLUMN is_big');
    await db.customStatement('ALTER TABLE goals DROP COLUMN stars');
    await db.customStatement('PRAGMA user_version = 17');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final goal = (await db.select(db.goals).get()).single;
    expect((goal.name, goal.isBig, goal.stars), ('خانه', true, 1));
    expect(db.schemaVersion, 18);
  });

  test('a backup keeps the kind and stars, and an older one has none', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await GoalRepository(
      db,
    ).add(name: 'دوره', targetAmount: 100, isBig: false, stars: 3);
    final repository = BackupRepository(db);
    final text = encodeBackup(
      await repository.read(),
      createdAt: DateTime(2027),
    );

    final goal = decodeBackup(text).goals.single;
    expect((goal.isBig, goal.stars), (false, 3));

    final older = decodeBackup(
      text.replaceFirst('"version":$backupVersion', '"version":16'),
    ).goals.single;
    expect((older.isBig, older.stars), (true, 1));
  });
}
