import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/utils/currency_format.dart';
import 'package:financial_management/features/investments/data/price_repository.dart';
import 'package:financial_management/features/investments/domain/holdings.dart';
import 'package:financial_management/features/investments/domain/valuation.dart';
import 'package:flutter_test/flutter_test.dart';

final now = DateTime(2026, 12, 29);

Holding held(
  InvestmentKind kind,
  double quantity,
  int cost, {
  CoinType? coinType,
  String name = '',
}) => Holding(
  item: itemKey(kind, coinType, null, name),
  name: name,
  quantity: quantity,
  cost: cost,
);

Portfolio portfolio(List<Holding> holdings, {int unquantified = 0}) =>
    Portfolio(
      holdings: holdings,
      totalCost:
          holdings.fold(0, (sum, h) => sum + h.cost) + unquantified * 100,
      unquantifiedCount: unquantified,
      unquantifiedCost: unquantified * 100,
      unquantified: const {},
    );

Map<String, ItemPrice> priced(Holding h, int price, {DateTime? date}) => {
  priceKey(h.item): ItemPrice(
    key: priceKey(h.item),
    price: price,
    date: date ?? now,
  ),
};

void main() {
  final gold = held(InvestmentKind.goldMelted, 2500, 15000000);
  final coins = held(
    InvestmentKind.coin,
    3,
    900,
    coinType: CoinType.quarter,
  );

  test('gold is priced by the gram, other things by the unit', () {
    expect(worthOf(gold.item, 2500, 8000000), 20000000);
    expect(worthOf(coins.item, 3, 400), 1200);
  });

  test('a fraction of a unit in hundredths', () {
    moneyScale = 100;
    addTearDown(() => moneyScale = 1);
    final coin = held(InvestmentKind.crypto, 0.005, 0, name: 'btc');
    // 0.005 of 3,000,000,000.00 is 15,000,000.00.
    expect(worthOf(coin.item, 0.005, 300000000000), 1500000000);
  });

  test('what has no price counts at cost', () {
    final value = valueOf(
      portfolio([gold, coins], unquantified: 1),
      priced(gold, 8000000),
      now: now,
    );
    expect(value.total, 20000000 + 900 + 100);
    expect(value.worth, {priceKey(gold.item): 20000000});
    expect(value.unpriced, 2);
    expect(value.stale, isFalse);
  });

  test('a price is stale after 14 days', () {
    bool stale(int day) => valueOf(
      portfolio([gold]),
      priced(gold, 1, date: DateTime(2026, 12, day, 23)),
      now: now,
    ).stale;
    expect(stale(14), isTrue);
    expect(stale(15), isFalse);
  });

  test('money for goals is never below nothing', () {
    const value = Valuation(total: 100, worth: {}, unpriced: 0, stale: false);
    expect(goalMoney(value, const []), 100);
  });

  test('a price far from the cost is questioned', () {
    expect(farFromCost(501, 100), isTrue);
    expect(farFromCost(500, 100), isFalse);
    expect(farFromCost(19, 100), isTrue);
    expect(farFromCost(20, 100), isFalse);
    expect(farFromCost(5, 0), isFalse);
  });

  test('prices are saved, replaced and removed', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final prices = PriceRepository(db);
    await prices.save('a', 10, now);
    await prices.save('a', 20, now);
    expect((await prices.getAll())['a']?.price, 20);
    await expectLater(prices.save('a', 0, now), throwsArgumentError);
    await prices.remove('a');
    expect(await prices.getAll(), isEmpty);
  });
}
