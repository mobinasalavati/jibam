import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/gifts/data/gift_repository.dart';
import 'package:financial_management/features/investments/data/investment_repository.dart';
import 'package:financial_management/features/investments/domain/holdings.dart';
import 'package:financial_management/features/investments/domain/valuation.dart';
import 'package:flutter_test/flutter_test.dart';

final day = DateTime(2026, 11, 1);

Gift received({int id = 1, int? amount, bool toInvestments = true}) => Gift(
  id: id,
  person: 'مریم',
  title: 'ربع سکه',
  source: GiftSource.received,
  date: day,
  amount: amount,
  kind: InvestmentKind.coin,
  coinType: CoinType.quarter,
  name: '',
  quantity: 1,
  occasion: '',
  toInvestments: toInvestments,
);

final bought = Investment(
  id: 1,
  amount: 100000000,
  date: DateTime(2026, 10, 1),
  kind: InvestmentKind.coin,
  coinType: CoinType.quarter,
  name: '',
  quantity: 1,
  note: '',
);

InvestmentSale soldOne() => InvestmentSale(
  id: 1,
  amount: 1,
  date: DateTime(2026, 12, 1),
  kind: InvestmentKind.coin,
  coinType: CoinType.quarter,
  name: '',
  quantity: 1,
  note: '',
);

void main() {
  test('a received coin is held at its value or 0', () {
    final held = portfolioAsOf([bought], const [], gifts: [received()]);
    expect((held.holdings.single.quantity, held.totalCost), (2, 100000000));

    final after = portfolioAsOf([bought], [soldOne()], gifts: [received()]);
    expect(after.totalCost, 50000000);

    final valued = portfolioAsOf(const [], const [], gifts: [
      received(amount: 7),
    ]);
    expect(valued.totalCost, 7);
  });

  test('unweighed gold adds its value but no weight', () {
    final gold = received(amount: 7).copyWith(
      kind: const Value(InvestmentKind.goldJewelry),
      coinType: const Value(null),
      quantity: const Value(null),
    );
    // A purchase with the same id, also unweighed, is counted apart from it.
    final held = portfolioAsOf(
      [
        bought.copyWith(
          kind: InvestmentKind.goldJewelry,
          coinType: const Value(null),
          quantity: const Value(null),
        ),
      ],
      const [],
      gifts: [gold],
    );
    expect(held.holdings, isEmpty);
    expect((held.unquantifiedCount, held.totalCost), (2, 100000007));
  });

  test('switch off is not held', () {
    final held = portfolioAsOf(
      const [],
      const [],
      gifts: [received(toInvestments: false)],
    );
    expect(held.holdings, isEmpty);
  });

  test('a top-up stays with its purchase when a gift has the same id', () {
    final held = portfolioAsOf(
      [bought],
      const [],
      topUps: [
        InvestmentTopUp(id: 1, investmentId: 1, amount: 5, date: day),
      ],
      gifts: [received(amount: 7)],
    );
    expect((held.holdings.single.quantity, held.totalCost), (2, 100000012));
  });

  test('it is not held before its day', () {
    final held = portfolioAsOf(
      const [],
      const [],
      gifts: [received()],
      before: day,
    );
    expect(held.holdings, isEmpty);
  });

  test('the goal that counts the investments includes its value', () {
    final value = valueOf(
      portfolioAsOf(const [], const [], gifts: [received(amount: 7)]),
      const {},
      now: day,
    );
    expect(goalMoney(value, const []), 7);
  });

  group('saved', () {
    late AppDatabase db;
    late GiftRepository gifts;
    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      gifts = GiftRepository(db);
    });
    tearDown(() => db.close());

    GiftsCompanion coin({
      bool toInvestments = true,
      DateTime? date,
      int? id,
    }) => GiftsCompanion.insert(
      id: id == null ? const Value.absent() : Value(id),
      person: 'مریم',
      title: 'ربع سکه',
      source: GiftSource.received,
      date: Value(date ?? day),
      kind: const Value(InvestmentKind.coin),
      coinType: const Value(CoinType.quarter),
      quantity: const Value(1),
      toInvestments: Value(toInvestments),
    );

    InvestmentSalesCompanion sale(DateTime date) =>
        InvestmentSalesCompanion.insert(
          amount: 100,
          date: date,
          kind: InvestmentKind.coin,
          coinType: const Value(CoinType.quarter),
          quantity: 1,
        );

    Future<void> used(Future<void> Function() use) async {
      await gifts.save(coin());
      await use();
      final id = (await db.select(db.gifts).get())
          .firstWhere((g) => g.source == GiftSource.received)
          .id;
      await expectLater(gifts.delete(id), throwsStateError);
      for (final change in [
        coin(id: id, toInvestments: false),
        coin(id: id, date: DateTime(2027, 1, 1)),
      ]) {
        await expectLater(gifts.save(change), throwsStateError);
      }
    }

    test('it can be sold, and then not taken back', () async {
      await used(
        () => InvestmentRepository(db).saveSale(sale(DateTime(2026, 12, 1))),
      );
    });

    test('it can be given, and then not taken back', () async {
      await used(
        () => gifts.save(
          GiftsCompanion.insert(
            person: 'علی',
            title: 'ربع سکه',
            source: GiftSource.investment,
            date: Value(DateTime(2026, 12, 1)),
            kind: const Value(InvestmentKind.coin),
            coinType: const Value(CoinType.quarter),
            quantity: const Value(1),
          ),
        ),
      );
    });

    test('a smaller quantity than was sold is refused', () async {
      await gifts.save(
        coin().copyWith(quantity: const Value(2)),
      );
      await InvestmentRepository(
        db,
      ).saveSale(sale(DateTime(2026, 12, 1)).copyWith(quantity: const Value(2)));
      final id = (await db.select(db.gifts).get()).single.id;
      await expectLater(gifts.save(coin(id: id)), throwsStateError);
    });

    test('it is neither a purchase nor a transaction', () async {
      await gifts.save(coin());
      // The report's «با سرمایه» reads purchases and sales only.
      expect(await db.select(db.investments).get(), isEmpty);
      expect(await db.select(db.transactionEntries).get(), isEmpty);
    });

    test('a sale dated before the gift is refused', () async {
      await gifts.save(coin());
      await expectLater(
        InvestmentRepository(db).saveSale(sale(DateTime(2026, 10, 1))),
        throwsStateError,
      );
    });
  });
}
