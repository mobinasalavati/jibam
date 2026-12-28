import 'package:financial_management/core/calendar/jalali_month.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/debts/domain/debt_math.dart';
import 'package:financial_management/features/payments/domain/month_payments.dart';
import 'package:financial_management/features/recurring/domain/recurring_schedule.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shamsi_date/shamsi_date.dart';

DateTime day(int month, int d) => Jalali(1405, month, d).toDateTime();

RecurringTransaction rule(int id, RecurrenceFrequency frequency) =>
    RecurringTransaction(
      id: id,
      amount: 10,
      accountId: 1,
      note: 'x',
      type: TransactionType.expense,
      frequency: frequency,
      startDate: day(1, 1),
      lastGeneratedDate: day(1, 1),
      startIsDue: true,
    );

void main() {
  final monthly = rule(1, RecurrenceFrequency.monthly);
  final daily = rule(2, RecurrenceFrequency.daily);

  DebtState debt() => DebtState(
    debt: const Debt(id: 7, kind: DebtKind.loan, name: 'وام', paidBefore: 0),
    investment: null,
    name: 'وام',
    total: 300,
    date: day(1, 1),
    payments: const [],
    nextDue: day(2, 12),
    nextDueAmount: 100,
    dueByMonthEnd: 100,
    overdue: 0,
    upcoming: [
      (date: day(2, 12), amount: 100),
      (date: day(3, 12), amount: 100),
    ],
  );

  test('this month holds the late ones, and only the next can be paid', () {
    final months = paymentMonths(
      states: [debt()],
      unpaid: [UnpaidDue(monthly, day(1, 5), 10), UnpaidDue(monthly, day(2, 5), 10)],
      now: day(2, 8),
    );

    expect(months.length, 12);
    expect(months.first.month, JalaliMonth.of(day(2, 8)));
    expect(months.first.total, 120);
    expect(months.first.lines.map((l) => l.date), [day(1, 5), day(2, 5), day(2, 12)]);
    expect((months.first.lines.last as InstallmentLine).isNext, isTrue);
    expect((months[1].lines.single as InstallmentLine).isNext, isFalse);
  });

  test('a daily cost is one line of its month', () {
    final months = paymentMonths(
      states: const [],
      unpaid: [for (var d = 1; d <= 3; d++) UnpaidDue(daily, day(2, d), 10)],
      now: day(2, 2),
    );

    final line = months.first.lines.single as RecurringLine;
    expect((line.amount, line.dueBy(day(2, 2)).length), (30, 2));
  });

  test('a monthly cost is reminded of 5 days before, a daily one on the day', () {
    final soon = [UnpaidDue(monthly, day(2, 10), 10), UnpaidDue(daily, day(2, 6), 10)];
    expect(recurringReminders(soon, day(2, 4)), isEmpty);
    expect(recurringReminders(soon, day(2, 5)).map((r) => r.first.rule.id), [1]);
    expect(recurringReminders(soon, day(2, 6)).map((r) => (r.first.rule.id, r.dueCount)), [(2, 1), (1, 0)]);
  });

  test('paid this month lists recurring and installment payments only', () {
    TransactionEntry entry(int id, {int? dueId, int? debtId, DateTime? date}) =>
        TransactionEntry(
          id: id,
          amount: id,
          date: date ?? day(2, 3),
          accountId: 1,
          note: 'x',
          type: TransactionType.expense,
          dueId: dueId,
          debtId: debtId,
        );
    final paid = paidThisMonth(
      transactions: [
        entry(1, dueId: 1),
        entry(2, debtId: 7),
        entry(3),
        entry(4, dueId: 2, date: day(1, 3)),
      ],
      investmentPayments: const [],
      states: [debt()],
      categoryNames: const {},
      now: day(2, 8),
    );

    expect(paid.map((p) => (p.name, p.amount)).toSet(), {('x', 1), ('وام', 2)});
  });
}
