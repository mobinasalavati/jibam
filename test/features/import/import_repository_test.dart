import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/backup/data/backup_repository.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';
import 'package:financial_management/features/import/data/import_repository.dart';
import 'package:financial_management/features/import/domain/entry_import.dart';
import 'package:flutter_test/flutter_test.dart';

final date = DateTime(2026, 5, 1);

ImportRow row(int amount, String category, {String note = ''}) => ImportRow(
  date: date,
  amount: amount,
  category: category,
  type: TransactionType.expense,
  note: note,
);

void main() {
  late AppDatabase db;
  late ImportRepository repository;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = ImportRepository(db);
  });
  tearDown(() => db.close());

  Future<int> history() async =>
      (await (db.select(
            db.accounts,
          )..where((a) => a.name.equals(historyAccountName))).getSingle())
          .openingBalance;

  test('a gold row becomes an investment', () async {
    final added = await repository.import([
      row(900, 'طلا و زیورآلات', note: 'سکه پارسیان'),
      row(40, 'قبض'),
    ]);

    expect(added, 2);
    final investment = (await db.select(db.investments).get()).single;
    expect(investment.amount, 900);
    expect(investment.coinType, CoinType.parsian);
    expect((await db.select(db.transactionEntries).get()).single.amount, 40);
    expect(
      (await db.select(db.categories).get()).where(
        (c) => c.name == 'طلا و زیورآلات',
      ),
      isEmpty,
    );
    expect(await history(), 40);
  });

  test('importing again after an edit adds nothing', () async {
    final rows = [row(900, 'طلا و زیورآلات', note: 'انگشتر')];
    await repository.import(rows);
    await db
        .update(db.investments)
        .write(
          const InvestmentsCompanion(
            quantity: Value(2000),
            kind: Value(InvestmentKind.goldMelted),
            note: Value('عوض شد'),
          ),
        );

    expect(await repository.import(rows), 0);
    expect(await db.select(db.investments).get(), hasLength(1));
  });

  test('two equal gold rows give two investments', () async {
    final rows = [row(5, 'طلا و زیورآلات'), row(5, 'طلا و زیورآلات')];

    expect(await repository.import(rows), 2);
    expect(await repository.import(rows), 0);
    expect(await db.select(db.investments).get(), hasLength(2));
  });

  test('a restored old backup and its sheet do not add twice', () async {
    await BackupRepository(db).replaceAll(
      BackupData(
        accounts: const [
          Account(
            id: 1,
            name: historyAccountName,
            type: AccountType.cash,
            openingBalance: 900,
          ),
        ],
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
            amount: 900,
            date: date,
            accountId: 1,
            categoryId: 41,
            note: 'انگشتر',
            type: TransactionType.expense,
          ),
        ],
        recurring: const [],
        version: 2,
      ),
    );

    expect(
      await repository.import([row(900, 'طلا و زیورآلات', note: 'انگشتر')]),
      0,
    );
    expect(await db.select(db.investments).get(), hasLength(1));
    expect(await history(), 0);
  });
}
