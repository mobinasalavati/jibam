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
}) => TransactionEntry(
  id: id,
  amount: amount,
  date: date,
  accountId: 1,
  categoryId: category,
  note: '',
  type: type,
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
