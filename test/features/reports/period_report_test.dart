import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/reports/domain/period_report.dart';
import 'package:financial_management/features/reports/domain/report_period.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionEntry _entry(
  int id,
  int amount,
  DateTime date, {
  int category = 1,
  TransactionType type = TransactionType.expense,
  DateTime? enteredAt,
}) => TransactionEntry(
  id: id,
  amount: amount,
  date: date,
  accountId: 1,
  categoryId: category,
  note: '',
  type: type,
  enteredAt: enteredAt,
);

const _categories = [
  Category(
    id: 1,
    name: 'خوراک',
    icon: 'food',
    kind: CategoryKind.expense,
    isDefault: true,
  ),
  Category(
    id: 2,
    name: 'مسکن',
    icon: 'housing',
    kind: CategoryKind.expense,
    isDefault: true,
  ),
];

void main() {
  // Saturday 5 Dey 1405.
  final today = DateTime(2026, 12, 26);

  test('periods follow the Jalali calendar and a Saturday week', () {
    ReportPeriod of(PeriodKind kind) => ReportPeriod.of(kind, today);

    expect(of(PeriodKind.day).days, 1);
    expect(of(PeriodKind.week).start, today);
    expect(
      ReportPeriod.of(PeriodKind.week, DateTime(2026, 12, 25)).start,
      DateTime(2026, 12, 19),
    );
    expect(of(PeriodKind.month).label, 'دی 1405');
    expect(of(PeriodKind.season).label, 'زمستان 1405');
    expect(of(PeriodKind.season).buckets, hasLength(3));
    expect(of(PeriodKind.year).label, 'سال 1405');
    expect(of(PeriodKind.year).buckets, hasLength(12));
    expect(of(PeriodKind.month).previous.label, 'آذر 1405');
    expect(of(PeriodKind.month).previous.next, of(PeriodKind.month));
  });

  test('newest first: within a day the last entered is on top', () {
    final report = buildPeriodReport(
      period: ReportPeriod.of(PeriodKind.month, today),
      now: today,
      categories: _categories,
      transactions: [
        // One picked from the calendar is at midnight, entered last.
        _entry(1, 100, today, enteredAt: DateTime(2026, 12, 26, 9)),
        _entry(
          2,
          200,
          DateTime(2026, 12, 26, 9, 30),
          enteredAt: DateTime(2026, 12, 26, 9, 30),
        ),
        _entry(3, 300, today, enteredAt: DateTime(2026, 12, 26, 10)),
        _entry(4, 400, DateTime(2026, 12, 25)),
        // Two from before the entry time was kept.
        _entry(5, 500, DateTime(2026, 12, 24)),
        _entry(6, 600, DateTime(2026, 12, 24)),
      ],
    );

    expect([for (final e in report.entries) e.amount], [
      300,
      200,
      100,
      400,
      600,
      500,
    ]);
  });

  test('totals, buckets and the same stretch of the period before', () {
    final report = buildPeriodReport(
      period: ReportPeriod.of(PeriodKind.month, today),
      now: today,
      categories: _categories,
      transactions: [
        _entry(1, 100, DateTime(2026, 12, 22)), // 1 Dey
        _entry(2, 300, DateTime(2026, 12, 26), category: 2), // 5 Dey
        _entry(3, 50, DateTime(2026, 11, 22)), // 1 Azar
        _entry(4, 70, DateTime(2026, 12, 10)), // 19 Azar: after the 5th
        _entry(5, 900, today, type: TransactionType.income),
      ],
    );

    expect((report.total, report.income, report.expense), (400, 900, 400));
    expect(report.previousTotal, 50);
    expect(report.dailyAverage, 80);
    expect(report.categories.first.name, 'مسکن');
    expect(report.buckets.first.amount, 100);
    expect(report.largest.first.amount, 300);
    expect(report.hasInvestments, isFalse);
  });

  group('an installment coin', () {
    final coin = Investment(
      id: 1,
      amount: 60,
      date: DateTime(2026, 11, 22), // 1 Azar
      kind: InvestmentKind.coin,
      name: '',
      note: '',
    );
    InvestmentPayment payment(int id, DateTime date) =>
        InvestmentPayment(id: id, debtId: 2, amount: 15, date: date, note: '');
    PeriodReport report(
      DateTime day, {
      int paidBefore = 0,
      bool withInvestments = true,
      List<InvestmentPayment>? payments,
    }) => buildPeriodReport(
      period: ReportPeriod.of(PeriodKind.month, day),
      now: today,
      categories: _categories,
      transactions: const [],
      investments: [coin],
      debts: [
        Debt(
          cashPart: 0,
          id: 2,
          kind: DebtKind.investment,
          name: '',
          paidBefore: paidBefore,
          investmentId: 1,
        ),
      ],
      investmentPayments:
          payments ?? [payment(1, DateTime(2026, 11, 25)), payment(2, today)],
      withInvestments: withInvestments,
    );
    final azar = DateTime(2026, 11, 25);

    test('counts each payment in its own month, never the price', () {
      expect(report(azar).expense, 15);
      expect(report(today).expense, 15);
      expect(report(today).categories.single.key, InvestmentKind.coin);
    });

    test('counts what was paid before on the day it was bought', () {
      expect(report(azar, paidBefore: 10).expense, 25);
      expect(report(today, paidBefore: 10).expense, 15);
    });

    test('is not counted without investments', () {
      expect(report(today, withInvestments: false).expense, 0);
    });

    test('a month with only a payment still has investments', () {
      expect(report(today, withInvestments: false).hasInvestments, isTrue);
    });
  });

  group('investments', () {
    Investment purchase(int amount, DateTime date) => Investment(
      id: 1,
      amount: amount,
      date: date,
      kind: InvestmentKind.goldMelted,
      name: '',
      note: '',
    );
    final sale = InvestmentSale(
      id: 1,
      amount: 70,
      date: today,
      kind: InvestmentKind.goldMelted,
      name: '',
      quantity: 1,
      note: '',
    );
    PeriodReport report({
      bool withInvestments = false,
      TransactionType type = TransactionType.expense,
    }) => buildPeriodReport(
      period: ReportPeriod.of(PeriodKind.month, today),
      now: today,
      categories: _categories,
      type: type,
      transactions: [_entry(1, 100, today)],
      investments: [
        purchase(300, today),
        purchase(40, DateTime(2026, 11, 22)), // 1 Azar
      ],
      sales: [sale],
      withInvestments: withInvestments,
    );

    test('are left out unless asked for', () {
      final off = report();

      expect((off.expense, off.income, off.previousTotal), (100, 0, 0));
      expect(off.entries, hasLength(1));
      expect(off.hasInvestments, isTrue);
    });

    test('count as expense and income when asked for', () {
      final on = report(withInvestments: true);

      expect((on.expense, on.income, on.previousTotal), (400, 70, 40));
      expect(on.buckets.fold(0, (sum, b) => sum + b.amount), 400);
      // Purchase 1 and category 1 stay apart.
      expect(
        [for (final c in on.categories) (c.key, c.name, c.amount)],
        [(InvestmentKind.goldMelted, 'طلای آب‌شده', 300), (1, 'خوراک', 100)],
      );
      expect(
        report(withInvestments: true, type: TransactionType.income).total,
        70,
      );
    });
  });
}
