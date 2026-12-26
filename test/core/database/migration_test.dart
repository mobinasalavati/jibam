import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:flutter_test/flutter_test.dart';

import 'v1_schema.dart';

void main() {
  test('upgrading v1 keeps data and adds empty budgets and goals', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final statement in v1Schema) {
            raw.execute(statement);
          }
          raw
            ..execute("INSERT INTO accounts VALUES (1, 'نقد', 0, 100)")
            ..execute("INSERT INTO categories VALUES (5, 'غذا', 'food', 1, 0)")
            ..execute(
              'INSERT INTO transaction_entries VALUES '
              "(9, 50, 1700000000, 1, 5, 'x', 1, NULL)",
            )
            ..execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(db.close);

    expect((await db.select(db.accounts).get()).single.openingBalance, 100);
    expect((await db.select(db.categories).get()).single.name, 'غذا');
    expect((await db.select(db.transactionEntries).get()).single.amount, 50);
    expect(await db.select(db.budgets).get(), isEmpty);
    expect(await db.select(db.goals).get(), isEmpty);
    await expectLater(
      db.into(db.budgets).insert(BudgetsCompanion.insert(categoryId: const Value(99))),
      throwsA(anything),
    );
    expect(db.schemaVersion, 2);
  });

  test('a fresh database has budgets and goals', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    expect(await db.select(db.budgets).get(), isEmpty);
    expect(await db.select(db.goals).get(), isEmpty);
  });
}
