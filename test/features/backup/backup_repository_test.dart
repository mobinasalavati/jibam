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

  test('replaceAll removes seeded categories that are not in the file', () async {
    await repository.replaceAll(sampleBackup());

    final data = await repository.read();
    expect(data.categories, sampleBackup().categories);
    expect(data.accounts, sampleBackup().accounts);
    expect(data.transactions, sampleBackup().transactions);
    expect(data.recurring, sampleBackup().recurring);
  });

  test('replaceAll works over existing rows that reference each other', () async {
    await repository.replaceAll(sampleBackup());
    await repository.replaceAll(sampleBackup());

    expect((await repository.read()).transactions, hasLength(2));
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

    await expectLater(
      repository.replaceAll(badReference),
      throwsA(anything),
    );
    expect((await repository.read()).accounts, sample.accounts);
  });
}
