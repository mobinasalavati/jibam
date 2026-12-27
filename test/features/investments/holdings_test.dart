import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/investments/domain/holdings.dart';
import 'package:flutter_test/flutter_test.dart';

var _id = 0;

DateTime day(int d) => DateTime(2026, 1, d);

Investment buy(
  int d,
  double? quantity,
  int amount, {
  InvestmentKind kind = InvestmentKind.goldMelted,
  CoinType? coinType,
  int? coinSoot,
  String name = '',
}) => Investment(
  id: ++_id,
  amount: amount,
  date: day(d),
  kind: kind,
  coinType: coinType,
  coinSoot: coinSoot,
  name: name,
  quantity: quantity,
  note: '',
);

InvestmentSale sell(
  int d,
  double quantity,
  int amount, {
  InvestmentKind kind = InvestmentKind.goldMelted,
  CoinType? coinType,
  int? coinSoot,
  String name = '',
}) => InvestmentSale(
  id: ++_id,
  amount: amount,
  date: day(d),
  kind: kind,
  coinType: coinType,
  coinSoot: coinSoot,
  name: name,
  quantity: quantity,
  note: '',
);

void main() {
  test('average cost', () {
    final purchases = [buy(1, 10000, 100000000), buy(2, 10000, 140000000)];
    final sales = [sell(3, 10000, 999)];
    expect(portfolioAsOf(purchases, sales).totalCost, 120000000);

    purchases.add(buy(4, 10000, 200000000));
    expect(portfolioAsOf(purchases, sales).totalCost, 320000000);
  });

  test('three uneven sales leave nothing', () {
    final portfolio = portfolioAsOf(
      [buy(1, 10, 100)],
      [sell(2, 3, 1), sell(3, 3, 1), sell(4, 4, 1)],
    );
    expect(portfolio.totalCost, 0);
    expect(portfolio.holdings, isEmpty);
  });

  test('a sale before its purchase is refused', () {
    final purchases = [buy(5, 10, 100)];
    expect(holdingsStayNonNegative(purchases, [sell(4, 10, 1)]), isFalse);
    expect(holdingsStayNonNegative(purchases, [sell(5, 10, 1)]), isTrue);
  });

  test('names fold', () {
    final portfolio = portfolioAsOf([
      buy(1, 100, 1, kind: InvestmentKind.currency, name: 'دلار'),
      buy(1, 200, 1, kind: InvestmentKind.currency, name: 'دلار '),
      buy(1, 1, 1, kind: InvestmentKind.crypto, name: 'BTC'),
      buy(1, 1, 1, kind: InvestmentKind.crypto, name: 'btc'),
    ], []);
    expect([for (final h in portfolio.holdings) h.quantity]..sort(), [
      2.0,
      300.0,
    ]);
  });

  test('parsian weights stay apart', () {
    final portfolio = portfolioAsOf([
      for (final soot in [300, 500])
        buy(
          1,
          1,
          1,
          kind: InvestmentKind.coin,
          coinType: CoinType.parsian,
          coinSoot: soot,
        ),
    ], []);
    expect(portfolio.holdings, hasLength(2));
  });

  test('decimals do not leave crumbs', () {
    const kind = InvestmentKind.crypto;
    final purchases = [
      buy(1, 0.7, 70, kind: kind, name: 'BTC'),
      buy(2, 0.1, 10, kind: kind, name: 'BTC'),
    ];
    final sales = [sell(3, 0.8, 1, kind: kind, name: 'BTC')];
    expect(holdingsStayNonNegative(purchases, sales), isTrue);
    final portfolio = portfolioAsOf(purchases, sales);
    expect(portfolio.holdings, isEmpty);
    expect(portfolio.totalCost, 0);
  });

  test('unquantified', () {
    final portfolio = portfolioAsOf([buy(1, null, 500)], []);
    expect(portfolio.totalCost, 500);
    expect(portfolio.unquantifiedCount, 1);
    expect(portfolio.unquantifiedCost, 500);
    expect(portfolio.holdings, isEmpty);
    expect(portfolio.unquantified, {
      itemKey(InvestmentKind.goldMelted, null, null, ''),
    });
  });

  test('before', () {
    final portfolio = portfolioAsOf(
      [buy(1, 1, 100), buy(2, 1, 200)],
      [],
      before: day(2),
    );
    expect(portfolio.totalCost, 100);
  });
}
