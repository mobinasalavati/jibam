import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/accounts/data/account_repository.dart';
import 'package:financial_management/features/gifts/data/gift_repository.dart';
import 'package:financial_management/features/investments/data/investment_repository.dart';
import 'package:financial_management/features/investments/domain/holdings.dart';
import 'package:financial_management/features/transactions/data/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';

final day = DateTime(2026, 11, 1);

void main() {
  late AppDatabase db;
  late GiftRepository gifts;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    gifts = GiftRepository(db);
  });
  tearDown(() => db.close());

  GiftsCompanion bought({int? amount = 800, String what = 'روسری'}) =>
      GiftsCompanion.insert(
        person: 'مریم',
        title: what,
        source: GiftSource.bought,
        date: Value(day),
        amount: Value(amount),
      );

  GiftsCompanion coin(double quantity) => GiftsCompanion.insert(
    person: 'مریم',
    title: 'ربع سکه',
    source: GiftSource.investment,
    date: Value(day),
    kind: const Value(InvestmentKind.coin),
    coinType: const Value(CoinType.quarter),
    quantity: Value(quantity),
  );

  Future<void> buyCoins() => InvestmentRepository(db).savePurchase(
    InvestmentsCompanion.insert(
      amount: 1000,
      date: DateTime(2026, 10, 1),
      kind: InvestmentKind.coin,
      coinType: const Value(CoinType.quarter),
      quantity: const Value(2),
    ),
  );

  Future<List<TransactionEntry>> entries() =>
      db.select(db.transactionEntries).get();
  Future<Gift> only() async => (await db.select(db.gifts).get()).single;

  test('a bought gift is an expense that follows the gift', () async {
    await gifts.save(bought());

    final entry = (await entries()).single;
    expect((entry.amount, entry.type), (800, TransactionType.expense));
    expect(entry.note, 'هدیه‌ی مریم: روسری');
    expect(entry.giftId, (await only()).id);
    final category = (await db.select(db.categories).get()).firstWhere(
      (c) => c.id == entry.categoryId,
    );
    expect(category.name, 'هدیه');

    await gifts.save(
      (await only()).copyWith(amount: const Value(900)).toCompanion(true),
    );
    expect((await entries()).single.amount, 900);

    await gifts.delete((await only()).id);
    expect(await entries(), isEmpty);
    expect(await db.select(db.gifts).get(), isEmpty);
  });

  test('the expense of a gift changes only through the gift', () async {
    await gifts.save(bought());
    final entry = (await entries()).single;
    final transactions = TransactionRepository(db);

    await expectLater(transactions.delete(entry.id), throwsStateError);
    await expectLater(
      transactions.update(entry.copyWith(amount: 1)),
      throwsStateError,
    );
  });

  group('a gift picked from the expenses', () {
    late TransactionRepository transactions;

    setUp(() => transactions = TransactionRepository(db));

    Future<int> spend({
      int amount = 700,
      TransactionType type = TransactionType.expense,
    }) async => transactions.add(
      amount: amount,
      date: day,
      accountId: await AccountRepository(db).mainAccountId(),
      note: 'عطر گرفتم',
      type: type,
    );

    GiftsCompanion picked() => GiftsCompanion.insert(
      person: 'مریم',
      title: 'عطر',
      source: GiftSource.picked,
    );

    Future<TransactionEntry> entry(int id) async =>
        (await entries()).singleWhere((e) => e.id == id);

    test('takes its amount and day, and the expense stays mine', () async {
      final id = await spend();
      await gifts.save(picked(), expenseId: id);

      final gift = await only();
      expect((gift.amount, gift.date), (700, day));
      expect((await entries()), hasLength(1));
      expect((await entry(id)).note, 'عطر گرفتم');
      expect((await entry(id)).giftId, gift.id);

      await transactions.update((await entry(id)).copyWith(amount: 750));
      expect((await only()).amount, 750);
      expect((await entry(id)).giftId, gift.id);

      await gifts.delete(gift.id);
      expect((await entry(id)).giftId, isNull);
    });

    test('is kept when its expense is deleted, and can be edited', () async {
      final id = await spend();
      await gifts.save(picked(), expenseId: id);

      await transactions.delete(id);
      expect((await only()).amount, 700);

      await gifts.save(
        (await only()).copyWith(title: 'ادکلن').toCompanion(true),
      );
      expect(((await only()).title, (await only()).amount), ('ادکلن', 700));
    });

    test('lets go of its expense when that is no longer one', () async {
      final id = await spend();
      await gifts.save(picked(), expenseId: id);

      await transactions.update(
        (await entry(id)).copyWith(type: TransactionType.income),
      );
      expect((await entry(id)).giftId, isNull);
    });

    test('can be moved to another expense', () async {
      final first = await spend();
      final second = await spend(amount: 900);
      await gifts.save(picked(), expenseId: first);
      await gifts.save(
        (await only()).toCompanion(true),
        expenseId: second,
      );

      expect((await entry(first)).giftId, isNull);
      expect((await entry(second)).giftId, (await only()).id);
      expect((await only()).amount, 900);
    });

    test('needs a free expense', () async {
      await expectLater(gifts.save(picked()), throwsArgumentError);
      final income = await spend(type: TransactionType.income);
      await expectLater(
        gifts.save(picked(), expenseId: income),
        throwsStateError,
      );
      final taken = await spend();
      await gifts.save(picked(), expenseId: taken);
      await expectLater(
        gifts.save(picked(), expenseId: taken),
        throwsStateError,
      );
      expect(await db.select(db.gifts).get(), hasLength(1));
    });
  });

  test('a gift from the investments leaves them, without income', () async {
    await buyCoins();
    await gifts.save(coin(1));

    final held = portfolioAsOf(
      await db.select(db.investments).get(),
      const [],
      gifts: await db.select(db.gifts).get(),
    );
    expect((held.holdings.single.quantity, held.totalCost), (1, 500));
    expect(await entries(), isEmpty);
    expect(await db.select(db.investmentSales).get(), isEmpty);
  });

  test('what is not held cannot be given, or sold after it was', () async {
    await buyCoins();
    await expectLater(gifts.save(coin(3)), throwsStateError);
    expect(await db.select(db.gifts).get(), isEmpty);

    await gifts.save(coin(2));
    await expectLater(
      InvestmentRepository(db).saveSale(
        InvestmentSalesCompanion.insert(
          amount: 1,
          date: DateTime(2026, 12, 1),
          kind: InvestmentKind.coin,
          coinType: const Value(CoinType.quarter),
          quantity: 1,
        ),
      ),
      throwsStateError,
    );
  });

  test('an earlier gift needs no amount or date and adds no expense', () async {
    await gifts.save(
      GiftsCompanion.insert(
        person: 'علی',
        title: 'عطر',
        source: GiftSource.earlier,
      ),
    );

    expect((await only()).amount, isNull);
    expect((await only()).date, isNull);
    expect(await entries(), isEmpty);
  });

  test('a bought gift needs its amount, and a source stays', () async {
    await expectLater(gifts.save(bought(amount: null)), throwsArgumentError);
    await gifts.save(bought());

    await expectLater(
      gifts.save(
        (await only())
            .copyWith(source: GiftSource.earlier)
            .toCompanion(true),
      ),
      throwsStateError,
    );
  });
}
