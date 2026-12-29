import 'dart:convert';

import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';
import 'package:financial_management/features/reports/domain/report_period.dart';
import 'package:financial_management/features/telegram/domain/report_pdf.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionEntry _entry(
  int id,
  int amount,
  TransactionType type,
  DateTime date, [
  int? categoryId,
]) => TransactionEntry(
  id: id,
  amount: amount,
  date: date,
  accountId: 1,
  categoryId: categoryId,
  note: '',
  type: type,
);

Category _category(int id, String name) => Category(
  id: id,
  name: name,
  icon: 'other',
  kind: CategoryKind.expense,
  isDefault: false,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final data = BackupData(
    accounts: const [
      Account(id: 1, name: 'نقد', type: AccountType.cash, openingBalance: 1000),
    ],
    categories: [_category(1, 'خوراکی'), _category(2, 'مسکن')],
    transactions: [
      _entry(1, 5000, TransactionType.income, DateTime(2026, 12, 23)),
      _entry(3, 1200, TransactionType.expense, DateTime(2027, 1, 5), 2),
      _entry(2, 300, TransactionType.expense, DateTime(2026, 12, 23), 1),
      // The next month: not part of the report.
      _entry(4, 999, TransactionType.expense, DateTime(2027, 1, 21), 1),
    ],
    recurring: const [],
  );
  final now = DateTime(2027, 3, 1);
  final dey = ReportPeriod.of(PeriodKind.month, DateTime(2026, 12, 23));

  ReportDocument document(
    ReportPeriod period,
    BackupData from, {
    DateTime? at,
  }) => ReportDocument(period: period, data: from, now: at ?? now);

  test('the goal that counts the investments includes what is held today', () {
    final from = BackupData(
      accounts: data.accounts,
      categories: data.categories,
      transactions: const [],
      recurring: const [],
      goals: [
        Goal(
          isBig: true,
          stars: 1,
          id: 1,
          name: 'خانه',
          targetAmount: 1000,
          savedAmount: 10,
          targetDate: DateTime(2028),
          countsInvestments: true,
          salePending: false,
        ),
      ],
      investments: [
        for (final (id, date) in [
          (1, DateTime(2026, 12, 23)),
          // Bought after the period: goals are told as they stand today.
          (2, DateTime(2027, 2, 1)),
        ])
          Investment(
            id: id,
            amount: 400,
            date: date,
            kind: InvestmentKind.goldMelted,
            name: '',
            note: '',
          ),
      ],
    );

    expect(
      document(dey, from, at: DateTime(2027, 3, 1)).goals.single.savedAmount,
      810,
    );
  });

  test('money added to a purchase is part of what was bought', () {
    final from = BackupData(
      accounts: data.accounts,
      categories: data.categories,
      transactions: const [],
      recurring: const [],
      investments: [
        Investment(
          id: 1,
          amount: 400,
          date: DateTime(2026, 12, 23),
          kind: InvestmentKind.goldMelted,
          name: '',
          note: '',
        ),
      ],
      investmentTopUps: [
        InvestmentTopUp(
          id: 1,
          investmentId: 1,
          amount: 50,
          date: DateTime(2026, 12, 25),
        ),
      ],
    );
    final report = document(dey, from);

    expect(report.boughtTotal, 450);
    // Still one purchase without a weight, not two.
    expect(report.bought.single.unquantified, 1);
    expect(report.paidForInvestments, 450);
    expect(report.investedAtEnd, 450);
  });

  test('holds the period, its totals and every entry', () {
    final report = document(dey, data);

    expect((report.title, report.subtitle), ('گزارش دی 1405', ''));
    expect((report.report.income, report.report.expense), (5000, 1500));
    expect([for (final e in report.entries) e.amount], [5000, 300, 1200]);
  });

  test('a running period says how far it goes', () {
    final report = document(dey, data, at: DateTime(2026, 12, 26));

    expect(report.subtitle, 'تا 1405/10/05');
  });

  test('a long period runs over several pages', () async {
    final many = BackupData(
      accounts: data.accounts,
      categories: data.categories,
      transactions: [
        for (var i = 1; i <= 100; i++)
          _entry(i, i, TransactionType.expense, DateTime(2026, 12, 23), 1),
      ],
      recurring: const [],
    );

    expect(drawReport(document(dey, many)).length, greaterThan(2));
    final bytes = await buildReportPdf(period: dey, data: data, now: now);
    expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
  });

  test('an empty period is still reported', () {
    final empty = ReportPeriod.of(PeriodKind.year, DateTime(2020));

    expect(drawReport(document(empty, data)), hasLength(1));
  });

  group('investments', () {
    Investment purchase(
      int id,
      int amount,
      DateTime date, {
      CoinType type = CoinType.quarter,
      int? soot,
    }) => Investment(
      id: id,
      amount: amount,
      date: date,
      kind: InvestmentKind.coin,
      coinType: type,
      coinSoot: soot,
      name: '',
      quantity: 1,
      note: '',
    );
    BackupData withInvestments(
      List<Investment> investments, [
      List<InvestmentSale> sales = const [],
    ]) => BackupData(
      accounts: data.accounts,
      categories: data.categories,
      transactions: data.transactions,
      recurring: const [],
      investments: investments,
      sales: sales,
    );
    final sale = InvestmentSale(
      id: 1,
      amount: 150,
      date: DateTime(2027, 1, 6),
      kind: InvestmentKind.coin,
      coinType: CoinType.quarter,
      name: '',
      quantity: 1,
      note: 'سفر',
    );

    test('what was bought is summed up by item', () {
      final report = document(
        dey,
        withInvestments([
          purchase(1, 100, DateTime(2026, 12, 23)),
          purchase(2, 200, DateTime(2026, 12, 24)),
          purchase(
            3,
            50,
            DateTime(2026, 12, 24),
            type: CoinType.parsian,
            soot: 200,
          ),
        ]),
      );

      expect(
        [for (final b in report.bought) (b.label, b.quantity, b.amount)],
        [('ربع سکه', 2.0, 300), ('سکه پارسیان 200 سوتی', 1.0, 50)],
      );
      expect(report.boughtTotal, 350);
    });

    test('are told apart from expenses, up to the end of the period', () async {
      final from = withInvestments(
        [
          purchase(1, 400, DateTime(2026, 12, 23)),
          purchase(2, 999, DateTime(2027, 2, 1)),
        ],
        [sale],
      );
      final report = document(dey, from);

      expect(report.report.expense, 1500);
      expect(report.expenseWithInvestments, 1900);
      expect(report.investedAtEnd, 0);
      expect([for (final e in report.investmentEntries) e.amount], [400, 150]);
      final bytes = await buildReportPdf(period: dey, data: from, now: now);
      expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    });
  });

  group('debts', () {
    final coin = Investment(
      id: 1,
      amount: 60,
      date: DateTime(2026, 12, 23),
      kind: InvestmentKind.coin,
      coinType: CoinType.half,
      name: '',
      quantity: 1,
      note: '',
    );
    Debt coinDebt({int paidBefore = 0}) => Debt(
      cashPart: 0,
      id: 2,
      kind: DebtKind.investment,
      name: '',
      paidBefore: paidBefore,
      investmentId: 1,
    );
    InvestmentPayment payment(DateTime date, [int amount = 15]) =>
        InvestmentPayment(
          id: 1,
          debtId: 2,
          amount: amount,
          date: date,
          note: '',
        );
    Debt loan(int id, String name, DateTime date, {int paidBefore = 0}) => Debt(
      cashPart: 0,
      id: id,
      kind: DebtKind.loan,
      name: name,
      total: 100,
      date: date,
      paidBefore: paidBefore,
    );
    TransactionEntry paying(int id, int debtId, int amount, DateTime date) =>
        TransactionEntry(
          id: id,
          amount: amount,
          date: date,
          accountId: 1,
          note: '',
          type: TransactionType.expense,
          debtId: debtId,
        );
    BackupData withDebts({
      List<Debt> debts = const [],
      List<InvestmentPayment> payments = const [],
      List<TransactionEntry> transactions = const [],
      List<Investment>? investments,
    }) => BackupData(
      accounts: data.accounts,
      categories: data.categories,
      transactions: transactions,
      recurring: const [],
      investments: investments ?? [coin],
      debts: debts,
      investmentPayments: payments,
    );

    test('an installment coin costs what was paid, but is bought whole', () {
      final report = document(
        dey,
        withDebts(
          debts: [coinDebt()],
          payments: [payment(DateTime(2027, 1, 5))],
        ),
      );

      expect(report.boughtTotal, 60);
      expect(report.paidForInvestments, 15);
      expect(report.expenseWithInvestments, report.report.expense + 15);
      expect(
        report.debtRows,
        [(name: 'نیم سکه', paidInPeriod: 15, remainingAtEnd: 45)],
      );
    });

    test('a month with only a payment still counts it', () {
      final bahman = ReportPeriod.of(PeriodKind.month, DateTime(2027, 1, 21));
      final report = document(
        bahman,
        withDebts(
          debts: [coinDebt()],
          payments: [payment(DateTime(2027, 1, 25))],
        ),
      );

      expect(report.paidForInvestments, 15);
      expect(report.boughtTotal, 0);
    });

    test('what was paid at the purchase counts in its month', () {
      final report = document(
        dey,
        withDebts(debts: [coinDebt(paidBefore: 10)]),
      );

      expect(report.paidForInvestments, 10);
      expect(report.debtRows.single.paidInPeriod, 10);
      expect(report.debtRows.single.remainingAtEnd, 50);
    });

    test('lists what was open, paid or created in the period', () {
      final earlier = DateTime(2026, 11, 1);
      final report = document(
        dey,
        withDebts(
          investments: const [],
          debts: [
            loan(1, 'باز', earlier),
            loan(2, 'تسویه در دوره', earlier),
            loan(3, 'تازه', DateTime(2027, 1, 1)),
            loan(4, 'تسویه قبلی', earlier),
            loan(5, 'بعدی', DateTime(2027, 2, 1)),
          ],
          transactions: [
            paying(1, 2, 100, DateTime(2027, 1, 2)),
            paying(2, 4, 100, DateTime(2026, 11, 5)),
            // After the period: not yet paid at its end.
            paying(3, 1, 30, DateTime(2027, 2, 1)),
          ],
        ),
      );

      expect(report.debtRows, [
        (name: 'باز', paidInPeriod: 0, remainingAtEnd: 100),
        (name: 'تسویه در دوره', paidInPeriod: 100, remainingAtEnd: 0),
        (name: 'تازه', paidInPeriod: 0, remainingAtEnd: 100),
      ]);
    });

    test('the file is drawn with them, and without any', () async {
      expect(document(dey, data).debtRows, isEmpty);
      final bytes = await buildReportPdf(
        period: dey,
        data: withDebts(
          debts: [coinDebt(paidBefore: 10)],
          payments: [payment(DateTime(2027, 1, 5))],
        ),
        now: now,
      );
      expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    });
  });

  group('claims', () {
    Claim claim(
      int id,
      String person,
      int amount,
      DateTime date, [
      ClaimDirection direction = ClaimDirection.theyOwe,
    ]) => Claim(
      id: id,
      person: person,
      direction: direction,
      amount: amount,
      date: date,
      note: '',
    );
    ClaimPayment paid(int id, int claimId, int amount, DateTime date) =>
        ClaimPayment(id: id, claimId: claimId, amount: amount, date: date);
    final earlier = DateTime(2026, 11, 1);
    BackupData withClaims() => BackupData(
      accounts: data.accounts,
      categories: data.categories,
      transactions: const [],
      recurring: const [],
      claims: [
        claim(1, 'علی', 100, earlier),
        claim(2, 'رضا', 50, earlier),
        claim(3, 'مینا', 70, DateTime(2027, 2, 1)),
        claim(4, 'علي', 40, DateTime(2027, 1, 2)),
        claim(5, 'علی', 30, DateTime(2027, 1, 3), ClaimDirection.iOwe),
      ],
      claimPayments: [
        paid(1, 1, 25, DateTime(2027, 1, 4)),
        // After the period: not yet paid at its end.
        paid(2, 1, 75, DateTime(2027, 2, 1)),
        paid(3, 2, 50, DateTime(2027, 1, 4)),
      ],
    );

    test('lists what is still owed at the end of the period', () {
      expect(document(dey, withClaims()).claimRows, [
        (person: 'علی', direction: ClaimDirection.theyOwe, remaining: 115),
        (person: 'علی', direction: ClaimDirection.iOwe, remaining: 30),
      ]);
    });

    test('the file is drawn with them', () async {
      expect(document(dey, data).claimRows, isEmpty);
      final bytes = await buildReportPdf(
        period: dey,
        data: withClaims(),
        now: now,
      );
      expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    });
  });
}
