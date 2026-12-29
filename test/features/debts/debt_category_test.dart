import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/debts/domain/debt_category.dart';
import 'package:financial_management/features/debts/domain/debt_math.dart';
import 'package:flutter_test/flutter_test.dart';

final now = DateTime(2026, 12, 30);

Debt debt(
  int id,
  DebtKind kind, {
  int total = 900,
  int paidBefore = 0,
  int? monthly,
  DateTime? firstDue,
  int? serviceId,
}) => Debt(
  cashPart: 0,
  id: id,
  kind: kind,
  name: 'x$id',
  total: total,
  date: DateTime(2026, 10, 1),
  paidBefore: paidBefore,
  monthly: monthly,
  firstDue: firstDue,
  serviceId: serviceId,
  investmentId: kind == DebtKind.investment ? 1 : null,
);

List<DebtState> states(List<Debt> debts) => debtStates(
  debts: debts,
  investments: [
    Investment(
      id: 1,
      amount: 900,
      date: DateTime(2026, 10, 1),
      kind: InvestmentKind.coin,
      coinType: CoinType.half,
      name: '',
      quantity: 1,
      note: '',
    ),
  ],
  transactions: const [],
  payments: const [],
  now: now,
);

void main() {
  test('each debt is in exactly one category', () {
    final all = states([
      debt(1, DebtKind.loan),
      debt(2, DebtKind.purchase),
      debt(3, DebtKind.purchase, serviceId: 1),
      debt(4, DebtKind.investment),
    ]);
    List<int> ids(DebtCategory c) => [
      for (final s in inCategory(c, all)) s.debt.id,
    ];
    expect(ids(DebtCategory.loans), [1]);
    expect(ids(DebtCategory.services), [3]);
    expect(ids(DebtCategory.purchases), unorderedEquals([2, 4]));
  });

  test('without a schedule there is no month number', () {
    final summary = categorySummary(states([debt(1, DebtKind.loan)]));
    expect(summary.left, 900);
    expect(summary.thisMonth, isNull);
  });

  test('settled debts add nothing', () {
    final summary = categorySummary(
      states([debt(1, DebtKind.loan, paidBefore: 900)]),
    );
    expect((summary.left, summary.thisMonth, summary.overdue), (0, null, 0));
  });

  test('overdue is summed, and the categories add up to the whole', () {
    final all = states([
      debt(1, DebtKind.loan, monthly: 300, firstDue: DateTime(2026, 11, 25)),
      debt(2, DebtKind.purchase, monthly: 100, firstDue: DateTime(2026, 12, 1)),
    ]);
    final whole = categorySummary(all);
    expect(whole.overdue, greaterThan(0));
    var left = 0, month = 0, overdue = 0;
    for (final c in DebtCategory.values) {
      final s = categorySummary(inCategory(c, all));
      left += s.left;
      month += s.thisMonth ?? 0;
      overdue += s.overdue;
    }
    expect((left, month, overdue), (whole.left, whole.thisMonth, whole.overdue));
  });

  test('nearest first keeps the undated last, in their order', () {
    final items = <(String, DateTime?)>[
      ('a', null),
      ('b', DateTime(2027, 2, 1)),
      ('c', null),
      ('d', DateTime(2027, 1, 1)),
    ];
    expect([for (final i in nearestFirst(items, (i) => i.$2)) i.$1], [
      'd',
      'b',
      'a',
      'c',
    ]);
  });
}
