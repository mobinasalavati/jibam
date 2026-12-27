import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/gold_migration.dart';
import 'package:financial_management/core/database/history_account.dart';
import 'package:flutter_test/flutter_test.dart';

final date = DateTime(2026, 5, 1);

Future<int> category(
  AppDatabase db,
  String name, {
  String icon = 'gold',
  bool isDefault = true,
}) => db
    .into(db.categories)
    .insert(
      CategoriesCompanion.insert(
        name: name,
        icon: icon,
        kind: CategoryKind.expense,
        isDefault: Value(isDefault),
      ),
    );

Future<int> history(AppDatabase db) => db
    .into(db.accounts)
    .insert(
      AccountsCompanion.insert(
        name: historyAccountName,
        type: AccountType.cash,
        openingBalance: const Value(1000),
      ),
    );

Future<void> entry(
  AppDatabase db,
  int account,
  int categoryId,
  int amount, {
  String note = '',
  TransactionType type = TransactionType.expense,
}) => db
    .into(db.transactionEntries)
    .insert(
      TransactionEntriesCompanion.insert(
        amount: amount,
        date: date,
        accountId: account,
        categoryId: Value(categoryId),
        note: Value(note),
        type: type,
      ),
    );

Future<void> rule(AppDatabase db, int account, int categoryId) => db
    .into(db.recurringTransactions)
    .insert(
      RecurringTransactionsCompanion.insert(
        amount: 5,
        accountId: account,
        categoryId: Value(categoryId),
        type: TransactionType.expense,
        frequency: RecurrenceFrequency.monthly,
        startDate: date,
        lastGeneratedDate: date,
      ),
    );

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('gold expenses become investments, once', () async {
    final gold = await category(db, 'طلا و زیورآلات');
    final account = await history(db);
    await entry(db, account, gold, 300, note: 'دستبند');
    await entry(db, account, gold, 300, note: 'دستبند');
    await entry(db, account, gold, 100, note: 'انگشتر');

    await moveGoldToInvestments(db);
    await moveGoldToInvestments(db);

    final moved = await db.select(db.investments).get();
    expect(moved, hasLength(3));
    expect(moved.fold(0, (sum, i) => sum + i.amount), 700);
    expect(moved.first.note, 'دستبند');
    expect(moved.first.date, date);
    expect(moved.first.quantity, isNull);
    expect(await db.select(db.transactionEntries).get(), isEmpty);
    expect((await db.select(db.accounts).get()).single.openingBalance, 300);
    expect(
      (await db.select(db.categories).get()).where((c) => c.icon == 'gold'),
      isEmpty,
    );
    expect(await db.select(db.notices).get(), isEmpty);
  });

  test('the note tells the kind', () {
    expect(goldKindFromNote('سکه پارسیان ۲۰۰ سوتی'), (
      kind: InvestmentKind.coin,
      coinType: CoinType.parsian,
    ));
    expect(goldKindFromNote('سكه'), (
      kind: InvestmentKind.coin,
      coinType: null,
    ));
    expect(goldKindFromNote('طلای آب‌شده'), (
      kind: InvestmentKind.goldMelted,
      coinType: null,
    ));
    expect(goldKindFromNote('انگشتر'), (
      kind: InvestmentKind.goldJewelry,
      coinType: null,
    ));
  });

  test("a user's own category with the gold icon stays", () async {
    final own = await category(db, 'بدلیجات', isDefault: false);
    await entry(db, await history(db), own, 50);

    await moveGoldToInvestments(db);

    expect(await db.select(db.investments).get(), isEmpty);
    expect(await db.select(db.transactionEntries).get(), hasLength(1));
  });

  test('a default gold category given to something else stays', () async {
    final books = await category(db, 'کتاب');
    await entry(db, await history(db), books, 50);
    final renamed = await category(db, 'طلا');
    await entry(
      db,
      (await db.select(db.accounts).get()).single.id,
      renamed,
      70,
    );

    await moveGoldToInvestments(db);

    expect((await db.select(db.investments).get()).single.amount, 70);
    expect((await db.select(db.transactionEntries).get()).single.amount, 50);
  });

  test('a recurring gold rule is removed and noted', () async {
    final gold = await category(db, 'طلا و زیورآلات');
    await rule(db, await history(db), gold);
    await db
        .into(db.notices)
        .insert(NoticesCompanion.insert(key: goldRuleNotice));

    await moveGoldToInvestments(db);

    expect(await db.select(db.recurringTransactions).get(), isEmpty);
    expect((await db.select(db.notices).get()).single.key, goldRuleNotice);
  });

  test('a gold category with an income entry is kept', () async {
    final gold = await category(db, 'طلا و زیورآلات');
    await entry(db, await history(db), gold, 50, type: TransactionType.income);
    await db
        .into(db.budgets)
        .insert(BudgetsCompanion.insert(categoryId: Value(gold)));

    await moveGoldToInvestments(db);

    expect(await db.select(db.budgets).get(), isEmpty);
    expect(
      (await db.select(db.categories).get()).where((c) => c.id == gold),
      hasLength(1),
    );
  });

  test('migrates from 3', () async {
    final dir = Directory.systemTemp.createTempSync('jibam');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/db.sqlite');

    final old = AppDatabase(NativeDatabase(file));
    for (final table in ['investments', 'investment_sales', 'notices']) {
      await old.customStatement('DROP TABLE $table');
    }
    await old.customStatement('PRAGMA user_version = 3');
    final gold = await category(old, 'طلا و زیورآلات');
    await entry(old, await history(old), gold, 700);
    await old.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    expect(
      (await upgraded.select(upgraded.investments).get()).single.amount,
      700,
    );
    expect(await upgraded.select(upgraded.transactionEntries).get(), isEmpty);
  });

  test('a new install has no gold category', () async {
    final all = await db.select(db.categories).get();
    expect(all.where((c) => c.icon == 'gold'), isEmpty);
  });
}
