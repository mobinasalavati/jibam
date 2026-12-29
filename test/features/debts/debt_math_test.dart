import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/debts/domain/debt_math.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shamsi_date/shamsi_date.dart';

const m = 1000000;

DateTime day(int month, int d, [int year = 1405]) {
  final date = Jalali(year, month, d).toDateTime();
  return DateTime(date.year, date.month, date.day);
}

final now = day(6, 15).add(const Duration(hours: 18));

Debt debt({int total = 60 * m, int paidBefore = 0, int? monthly, DateTime? firstDue}) => Debt(
  cashPart: 0,
  id: 1,
  kind: DebtKind.loan,
  name: 'وام',
  total: total,
  date: day(1, 1),
  paidBefore: paidBefore,
  monthly: monthly,
  firstDue: firstDue,
);

var _id = 0;
TransactionEntry paid(int amount, {bool before = false, TransactionType type = TransactionType.expense}) => TransactionEntry(
  id: ++_id,
  amount: amount,
  date: day(2, 1),
  accountId: 1,
  note: '',
  type: type,
  debtId: 1,
  beforeSchedule: before ? true : null,
);

DebtState state(Debt d, [List<TransactionEntry> entries = const []]) => debtStates(
  debts: [d],
  investments: const [],
  transactions: entries,
  payments: const [],
  now: now,
).single;

void main() {
  test('a debt of 60m with 15m paid has 45m left and nothing due without a schedule', () {
    final s = state(debt(), [paid(15 * m)]);
    expect(s.remaining, 45 * m);
    expect(s.nextDue, isNull);
    expect((s.nextDueAmount, s.dueByMonthEnd, s.overdue), (0, 0, 0));
  });

  test('monthly 10m, two dates passed, 5m paid: overdue 15m, dueByMonthEnd includes this month', () {
    final s = state(debt(monthly: 10 * m, firstDue: day(4, 20)), [paid(5 * m)]);
    expect(s.overdue, 15 * m);
    expect(s.dueByMonthEnd, 25 * m);
    expect(s.nextDue, day(4, 20));
    expect(s.nextDueAmount, 5 * m);
  });

  test('a due date today is not overdue', () {
    final s = state(debt(monthly: 10 * m, firstDue: day(6, 15)));
    expect(s.overdue, 0);
    expect(s.dueByMonthEnd, 10 * m);
  });

  test('flagged payments do not cover installments', () {
    final s = state(debt(monthly: 10 * m, firstDue: day(7, 1)), [paid(30 * m, before: true)]);
    expect(s.remaining, 30 * m);
    expect(s.nextDue, day(7, 1));
    expect(s.nextDueAmount, 10 * m);
  });

  test('deleting a flagged payment does not create an overdue amount before the first date', () {
    final s = state(debt(monthly: 10 * m, firstDue: day(7, 1)));
    expect((s.overdue, s.dueByMonthEnd), (0, 0));
  });

  test('paying ahead moves nextDue forward', () {
    final s = state(debt(monthly: 10 * m, firstDue: day(7, 1)), [paid(20 * m)]);
    expect(s.nextDue, day(9, 1));
    expect(s.nextDueAmount, 10 * m);
  });

  test('the last installment is what is left', () {
    final s = state(debt(total: 25 * m, monthly: 10 * m, firstDue: day(7, 1)), [paid(20 * m)]);
    expect(s.nextDueAmount, 5 * m);
    expect(state(debt(total: 25 * m, monthly: 10 * m, firstDue: day(1, 1))).overdue, 25 * m);
  });

  test('day 31 clamps in a shorter month', () {
    expect(dueDate(day(6, 31), 1), day(7, 30));
    expect(dueDate(day(6, 31), 7), day(1, 31, 1406));
  });

  test('a settled debt has no nextDue', () {
    final s = state(debt(monthly: 10 * m, firstDue: day(1, 1)), [paid(60 * m)]);
    expect(s.nextDue, isNull);
    expect((s.remaining, s.nextDueAmount, s.dueByMonthEnd, s.overdue), (0, 0, 0, 0));
  });

  test('income transactions with a debtId are not payments', () {
    final s = state(debt(), [paid(5 * m, type: TransactionType.income)]);
    expect((s.paid, s.payments.length), (0, 0));
  });

  test('monthly of 1 toman on a 100m debt returns quickly', () {
    final watch = Stopwatch()..start();
    final s = state(debt(total: 100 * m, monthly: 1, firstDue: day(1, 1)));
    expect(s.overdue, 6);
    expect(watch.elapsedMilliseconds, lessThan(200));
  });

  test('an investment debt takes its name, total and date from the investment', () {
    final s = debtStates(
      debts: [const Debt(cashPart: 0, id: 2, kind: DebtKind.investment, name: '', paidBefore: 10, investmentId: 7)],
      investments: [
        Investment(id: 7, amount: 100, date: day(2, 2), kind: InvestmentKind.coin, coinType: CoinType.half, name: '', note: ''),
      ],
      transactions: const [],
      payments: [InvestmentPayment(id: 1, debtId: 2, amount: 30, date: day(3, 1), note: '')],
      now: now,
    ).single;
    expect((s.name, s.total, s.date), ('نیم سکه', 100, day(2, 2)));
    expect((s.paid, s.remaining), (40, 60));
    expect(s.payments.single.isTransaction, isFalse);
  });
}
