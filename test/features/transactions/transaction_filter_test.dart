import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/transactions/data/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late TransactionRepository repository;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repository = TransactionRepository(db);
    final account = await db
        .into(db.accounts)
        .insert(
          AccountsCompanion.insert(
            name: 'نقد',
            type: AccountType.cash,
            openingBalance: const Value(0),
          ),
        );
    for (final (amount, date) in [
      (1, DateTime(2026, 12, 21, 23, 59)),
      (2, DateTime(2026, 12, 22)),
      (3, DateTime(2026, 12, 23)),
    ]) {
      await repository.add(
        amount: amount,
        date: date,
        accountId: account,
        type: TransactionType.expense,
      );
    }
  });
  tearDown(() => db.close());

  Future<List<int>> amounts(TransactionFilter filter) async => [
    for (final t in await repository.watchFiltered(filter).first) t.amount,
  ];

  test(
    'before excludes its own midnight and includes 23:59 of the previous day',
    () async {
      expect(await amounts(TransactionFilter(before: DateTime(2026, 12, 22))), [
        1,
      ]);
    },
  );

  test('from is inclusive', () async {
    expect(await amounts(TransactionFilter(from: DateTime(2026, 12, 22))), [
      3,
      2,
    ]);
  });
}
