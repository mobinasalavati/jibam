import 'package:financial_management/features/outings/domain/outing_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CostSplit cost(int payer, int amount, Map<int, int?> shares) =>
      CostSplit(payer: payer, amount: amount, shares: shares);

  test('equal shares, the leftover toman to the payer', () {
    expect(costShares([0, 1, 2], cost(0, 100, {0: null, 1: null, 2: null})), {
      0: 34,
      1: 33,
      2: 33,
    });
  });

  test('the leftover never changes a typed share', () {
    expect(
      costShares([
        0,
        1,
        2,
        3,
      ], cost(0, 100000, {0: 30000, 1: null, 2: null, 3: null})),
      {0: 30000, 1: 23334, 2: 23333, 3: 23333},
    );
  });

  test('impossible shares give null', () {
    expect(costShares([0, 1], cost(0, 100, {0: 101, 1: null})), isNull);
    expect(costShares([0, 1], cost(0, 100, {0: 40, 1: 40})), isNull);
    expect(costShares([0, 1], cost(0, 100, {})), isNull);
    expect(costShares([0, 1], cost(0, 100000, {0: -50000, 1: null})), isNull);
    expect(costShares([0, 1], cost(0, 0, {0: null, 1: null})), isNull);
  });

  test('a payer need not take part', () {
    expect(
      outingTransfers(
        [0, 1, 2],
        [
          cost(0, 200, {1: null, 2: null}),
        ],
      ),
      [(from: 1, to: 0, amount: 100), (from: 2, to: 0, amount: 100)],
    );
  });

  test('who pays whom', () {
    const all = <int, int?>{0: null, 1: null, 2: null, 3: null};
    final costs = [cost(0, 800000, all), cost(1, 400000, all)];

    expect(shareTotals([0, 1, 2, 3], costs), {
      0: 300000,
      1: 300000,
      2: 300000,
      3: 300000,
    });
    expect(outingTransfers([0, 1, 2, 3], costs), [
      (from: 2, to: 0, amount: 300000),
      (from: 3, to: 0, amount: 200000),
      (from: 3, to: 1, amount: 100000),
    ]);
  });

  test('settlements only touch the pair', () {
    final transfers = outingTransfers(
      [0, 1, 2],
      [
        cost(0, 240000, {0: null, 1: null, 2: null}),
      ],
    );

    expect(
      remainingWith(transfers, me: 0, x: 1, received: 100000, paidOut: 0),
      -20000,
    );
    expect(
      remainingWith(transfers, me: 0, x: 2, received: 0, paidOut: 0),
      80000,
    );
  });
}
