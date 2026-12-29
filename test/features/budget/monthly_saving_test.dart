import 'package:financial_management/core/calendar/jalali_month.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/budget/domain/monthly_saving.dart';
import 'package:financial_management/features/reports/domain/period_report.dart';
import 'package:flutter_test/flutter_test.dart';

// 1405/10/05: Mehr, Aban and Azar are the latest finished months.
final today = DateTime(2026, 12, 26);

/// The middle of the Jalali month [month] of 1405.
DateTime mid(int month) =>
    JalaliMonth(1405, month).start.add(const Duration(days: 14));

Investment bought(int id, int month, int amount) => Investment(
  id: id,
  amount: amount,
  date: mid(month),
  kind: InvestmentKind.goldMelted,
  name: '',
  note: '',
);

({int amount, bool hadSale}) saving(
  List<Investment> purchases, {
  List<InvestmentSale> sales = const [],
  List<Debt> debts = const [],
  List<InvestmentPayment> payments = const [],
}) => automaticSaving(
  investmentEntriesOf(purchases, sales, debts, payments),
  today,
);

void main() {
  test('averages the finished months, an empty one as nothing', () {
    expect(saving([bought(1, 7, 300), bought(2, 9, 600)]).amount, 300);
  });

  test('months before the first purchase are not counted', () {
    expect(saving([bought(1, 9, 600)]).amount, 600);
  });

  test('the running month is not finished', () {
    expect(saving([bought(1, 10, 600)]).amount, 0);
    expect(saving([bought(1, 9, 600), bought(2, 10, 900)]).amount, 600);
  });

  test('no purchase means nothing', () {
    expect(saving(const []).amount, 0);
  });

  test('only the latest three months count', () {
    expect(saving([bought(1, 3, 90000), bought(2, 9, 600)]).amount, 200);
  });

  test('an installment counts when it is paid', () {
    final debt = Debt(
      cashPart: 0,
      id: 1,
      kind: DebtKind.investment,
      name: '',
      paidBefore: 0,
      investmentId: 1,
    );
    final result = saving(
      [bought(1, 9, 900)],
      debts: [debt],
      payments: [
        InvestmentPayment(
          id: 1,
          debtId: 1,
          amount: 90,
          date: mid(9),
          note: '',
        ),
      ],
    );
    expect(result.amount, 90);
  });

  test('a sale in those months is pointed out', () {
    InvestmentSale sold(int month) => InvestmentSale(
      id: 1,
      amount: 5,
      date: mid(month),
      kind: InvestmentKind.goldMelted,
      name: '',
      quantity: 1,
      note: '',
    );
    expect(saving([bought(1, 7, 300)], sales: [sold(8)]).hadSale, isTrue);
    expect(saving([bought(1, 7, 300)], sales: [sold(10)]).hadSale, isFalse);
    expect(saving([bought(1, 7, 300)], sales: [sold(8)]).amount, 100);
  });
}
