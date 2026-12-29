import 'package:flutter_test/flutter_test.dart';
import 'package:financial_management/core/calendar/jalali_month.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/utils/currency_format.dart';
import 'package:financial_management/features/debts/domain/debt_math.dart';
import 'package:financial_management/features/debts/domain/credit_math.dart';
import 'package:shamsi_date/shamsi_date.dart';

DateTime j(int m, int d) {
  final g = Jalali(1405, m, d).toDateTime();
  return DateTime(g.year, g.month, g.day);
}

DateTime last(int y, int m) {
  final month = JalaliMonth(y, m);
  final g = month.start;
  return DateTime(g.year, g.month, g.day + month.length - 1);
}

void main() {
  test('a purchase up to the 15th ends this month and the next two', () {
    final plan = creditSchedule(j(1, 15), price: 4000, credit: 4000);
    expect(plan.map((i) => i.date), [j(1, 15), j(1, 31), j(2, 31), j(3, 31)]);
    expect(plan.map((i) => i.amount), [1000, 1000, 1000, 1000]);
  });

  test('from the 16th they end in the next three months', () {
    expect(
      creditSchedule(j(1, 16), price: 4000, credit: 4000).map((i) => i.date),
      [j(1, 16), j(2, 31), j(3, 31), j(4, 31)],
    );
  });

  test('month ends cross the year', () {
    expect(
      creditSchedule(j(11, 20), price: 4000, credit: 4000).map((i) => i.date),
      [j(11, 20), last(1405, 12), last(1406, 1), last(1406, 2)],
    );
  });

  test('the cash part is added to the first installment', () {
    expect(
      creditSchedule(j(1, 10), price: 7000000, credit: 4000000)
          .map((i) => i.amount),
      [4000000, 1000000, 1000000, 1000000],
    );
  });

  test('the remainder of the division goes to the first', () {
    expect(
      creditSchedule(j(1, 10), price: 10, credit: 10).map((i) => i.amount),
      [4, 2, 2, 2],
    );
  });

  test('a toman purchase is split to hundredths, four alike', () {
    moneyScale = 100;
    addTearDown(() => moneyScale = 1);
    expect(
      creditSchedule(
        j(1, 10),
        price: 100000100,
        credit: 100000100,
      ).map((i) => i.amount),
      [25000025, 25000025, 25000025, 25000025],
    );
  });

  test('a share under four steps is no credit', () {
    expect(creditShare(100, 3), 0);
    expect(creditShare(100, 4), 4);
    expect(creditShare(100, 0, chosen: 60), 60);
    expect(creditShare(100, 500, chosen: 900), 100);
  });

  DebtState purchase(int total, int cash, int paid) => DebtState(
    debt: Debt(
      id: 1,
      kind: DebtKind.purchase,
      name: 'x',
      total: total,
      paidBefore: paid,
      cashPart: cash,
    ),
    investment: null,
    name: 'x',
    total: total,
    date: j(1, 1),
    payments: const [],
    nextDue: null,
    nextDueAmount: 0,
    dueByMonthEnd: 0,
    overdue: 0,
  );

  test('payments free the cash first, then the credit', () {
    expect(
      [for (final paid in [0, 10, 40]) creditUsed(purchase(70, 30, paid))],
      [40, 40, 30],
    );
  });

  test('used credit and what is left never go below zero', () {
    expect(creditUsed(purchase(20, 30, 0)), 0);
    expect(creditAvailable(20, [purchase(70, 30, 0)]), 0);
    expect(creditAvailable(100, [purchase(70, 30, 0)]), 60);
  });
}
