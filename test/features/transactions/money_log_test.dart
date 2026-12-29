import 'package:drift/drift.dart' show Value;
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/reports/domain/period_report.dart';
import 'package:financial_management/features/transactions/domain/money_log.dart';
import 'package:flutter_test/flutter_test.dart';

DateTime day(int d) => DateTime(2026, 12, d);

TransactionEntry entry(int id, int amount, TransactionType type, int d) =>
    TransactionEntry(
      id: id,
      amount: amount,
      date: day(d),
      accountId: 1,
      note: '',
      type: type,
    );

Investment purchase(int id, int amount, int d) => Investment(
  id: id,
  amount: amount,
  date: day(d),
  kind: InvestmentKind.goldMelted,
  name: '',
  note: '',
);

InvestmentSale sale(int amount, int d) => InvestmentSale(
  id: 1,
  amount: amount,
  date: day(d),
  kind: InvestmentKind.goldMelted,
  name: '',
  quantity: 1,
  note: '',
);

void main() {
  test('merges newest first', () {
    final rows = moneyLog(
      [entry(1, 1, TransactionType.expense, 3)],
      investmentEntriesOf([purchase(1, 8, 5)], [sale(5, 1)], const [], const []),
    );
    expect(rows.map((r) => r.date), [day(5), day(3), day(1)]);
  });

  test('within a day the last entered is first, whatever its time', () {
    TransactionEntry at(int id, DateTime date) =>
        entry(id, id, TransactionType.expense, 3).copyWith(date: date);
    final rows = moneyLog(
      [
        at(1, DateTime(2026, 12, 3, 18)),
        at(3, day(3)), // picked from the calendar: midnight
        at(2, DateTime(2026, 12, 3, 20)),
        at(4, day(2)),
      ],
      investmentEntriesOf([purchase(1, 99, 3)], const [], const [], const []),
    );
    expect(rows.map((r) => r.amount), [3, 2, 1, 99, 4]);
  });

  test('within a day, rows of both kinds follow the order of entry', () {
    DateTime at(int hour) => DateTime(2026, 12, 20, hour);
    final rows = moneyLog(
      [
        entry(1, 1, TransactionType.expense, 3).copyWith(
          enteredAt: Value(at(9)),
        ),
        entry(2, 2, TransactionType.expense, 3).copyWith(
          enteredAt: Value(at(11)),
        ),
        entry(3, 3, TransactionType.expense, 3),
      ],
      investmentEntriesOf(
        [purchase(1, 99, 3).copyWith(enteredAt: Value(at(10)))],
        const [],
        const [],
        const [],
      ),
    );
    expect(rows.map((r) => r.amount), [2, 99, 1, 3]);
  });

  test('keeps what the dates allow', () {
    final rows = moneyLog(
      [
        for (final d in [1, 2, 4, 5]) entry(d, d, TransactionType.expense, d),
      ],
      investmentEntriesOf([purchase(1, 9, 5)], const [], const [], const []),
      from: day(2),
      before: day(5),
    );
    expect(rows.map((r) => r.date), [day(4), day(2)]);
  });

  test('totals', () {
    final rows = moneyLog(
      [
        entry(1, 40, TransactionType.income, 1),
        entry(2, 22, TransactionType.expense, 1),
        entry(3, 100, TransactionType.transfer, 1),
      ],
      investmentEntriesOf(
        [purchase(1, 8, 1)],
        [sale(5, 1)],
        const [],
        const [],
        topUps: [
          InvestmentTopUp(id: 1, investmentId: 1, amount: 2, date: day(1)),
        ],
      ),
    );
    expect(moneyTotals(rows), (
      income: 40,
      expense: 22,
      invested: 10,
      sold: 5,
      left: 13,
    ));
  });

  test('an installment purchase counts what was paid', () {
    final rows = investmentEntriesOf(
      [purchase(1, 60, 1)],
      const [],
      const [
        Debt(
          cashPart: 0,
          id: 2,
          kind: DebtKind.investment,
          name: '',
          paidBefore: 0,
          investmentId: 1,
        ),
      ],
      [InvestmentPayment(id: 1, debtId: 2, amount: 3, date: day(2), note: '')],
    );
    expect(rows, hasLength(1));
    expect(moneyTotals(rows).invested, 3);
  });
}
