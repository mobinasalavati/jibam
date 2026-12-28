import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/backup/data/backup_repository.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sample_backup.dart';

void main() {
  late AppDatabase db;
  late BackupRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = BackupRepository(db);
  });

  tearDown(() => db.close());

  test(
    'replaceAll removes seeded categories that are not in the file',
    () async {
      await repository.replaceAll(sampleBackup());

      final data = await repository.read();
      expect(data.categories, sampleBackup().categories);
      expect(data.accounts, sampleBackup().accounts);
      expect(data.transactions, sampleBackup().transactions);
      expect(data.recurring, sampleBackup().recurring);
    },
  );

  test(
    'replaceAll works over existing rows that reference each other',
    () async {
      await repository.replaceAll(sampleBackup());
      await repository.replaceAll(sampleBackup());

      expect((await repository.read()).transactions, hasLength(2));
    },
  );

  BackupData oldFile({bool recurringGold = false}) => BackupData(
    accounts: sampleBackup().accounts,
    categories: const [
      Category(
        id: 41,
        name: 'طلا و زیورآلات',
        icon: 'gold',
        kind: CategoryKind.expense,
        isDefault: true,
      ),
    ],
    transactions: [
      TransactionEntry(
        id: 1,
        amount: 80,
        date: DateTime(2026, 5, 1),
        accountId: 1,
        categoryId: 41,
        note: 'انگشتر',
        type: TransactionType.expense,
      ),
    ],
    recurring: [
      if (recurringGold)
        sampleBackup().recurring.single.copyWith(categoryId: const Value(41)),
    ],
    version: 2,
  );

  test('an old file moves its gold and clears investments', () async {
    await repository.replaceAll(sampleBackup());
    await repository.replaceAll(oldFile());

    final data = await repository.read();
    expect(data.investments.single.amount, 80);
    expect(data.investments.single.note, 'انگشتر');
    expect(data.sales, isEmpty);
    expect(data.transactions, isEmpty);
  });

  test('an old gold rule restores while the notice is already there', () async {
    await repository.replaceAll(oldFile(recurringGold: true));
    await repository.replaceAll(oldFile(recurringGold: true));

    expect((await repository.read()).recurring, isEmpty);
    expect(await db.select(db.notices).get(), hasLength(1));
  });

  test('a full round trip keeps investments and sales', () async {
    await repository.replaceAll(sampleBackup());

    final data = decodeBackup(
      encodeBackup(await repository.read(), createdAt: DateTime(2026)),
    );

    expect(data.investments, sampleBackup().investments);
    expect(data.sales, sampleBackup().sales);
  });

  test('a full round trip keeps all six tables', () async {
    await repository.replaceAll(sampleBackup());

    final data = decodeBackup(
      encodeBackup(await repository.read(), createdAt: DateTime(2026)),
    );

    expect(data.budgets, sampleBackup().budgets);
    expect(data.goals, sampleBackup().goals);
  });

  test('a restore replaces the gifts', () async {
    await repository.replaceAll(sampleBackup());
    await repository.replaceAll(sampleBackup());

    expect((await repository.read()).gifts, sampleBackup().gifts);
  });

  test('a restore replaces the money added to purchases', () async {
    await repository.replaceAll(sampleBackup());
    await repository.replaceAll(sampleBackup());

    final data = await repository.read();
    expect(data.investmentTopUps, sampleBackup().investmentTopUps);
  });

  test('a full round trip keeps debts and payments', () async {
    await repository.replaceAll(sampleBackup());
    await repository.replaceAll(sampleBackup());

    final data = decodeBackup(
      encodeBackup(await repository.read(), createdAt: DateTime(2026)),
    );

    expect(data.debts, sampleBackup().debts);
    expect(data.investmentPayments, sampleBackup().investmentPayments);
    expect(data.transactions, sampleBackup().transactions);
  });

  test('restoring a version 3 file empties debts', () async {
    await repository.replaceAll(sampleBackup());
    final sample = sampleBackup();
    await repository.replaceAll(
      BackupData(
        accounts: sample.accounts,
        categories: sample.categories,
        transactions: const [],
        recurring: sample.recurring,
        investments: sample.investments,
        sales: sample.sales,
        version: 3,
      ),
    );

    final data = await repository.read();
    expect(data.debts, isEmpty);
    expect(data.investmentPayments, isEmpty);
    expect(data.investments, sample.investments);
  });

  test('restore replaces claims and their payments', () async {
    await repository.replaceAll(sampleBackup());
    await repository.replaceAll(sampleBackup());

    var data = await repository.read();
    expect(data.claims, sampleBackup().claims);
    expect(data.claimPayments, sampleBackup().claimPayments);

    final sample = sampleBackup();
    await repository.replaceAll(
      BackupData(
        accounts: sample.accounts,
        categories: sample.categories,
        transactions: const [],
        recurring: sample.recurring,
        version: 4,
      ),
    );
    data = await repository.read();
    expect(data.claims, isEmpty);
    expect(data.claimPayments, isEmpty);
  });

  test('a version 1 restore leaves budgets and goals empty', () async {
    await repository.replaceAll(sampleBackup());
    final sample = sampleBackup();
    await repository.replaceAll(
      BackupData(
        accounts: sample.accounts,
        categories: sample.categories,
        // A file that old has no debts to link to.
        transactions: [sample.transactions[1]],
        recurring: sample.recurring,
        version: 1,
      ),
    );

    final data = await repository.read();
    expect(data.budgets, isEmpty);
    expect(data.goals, isEmpty);
  });

  test('a failed insert leaves the old data', () async {
    await repository.replaceAll(sampleBackup());
    final sample = sampleBackup();
    final badReference = BackupData(
      accounts: const [],
      categories: sample.categories,
      transactions: sample.transactions,
      recurring: const [],
    );

    await expectLater(repository.replaceAll(badReference), throwsA(anything));
    expect((await repository.read()).accounts, sample.accounts);
  });
}
