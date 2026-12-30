import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/home/presentation/home_screen.dart';
import 'package:financial_management/features/investments/presentation/investment_form_screen.dart';
import 'package:financial_management/features/investments/presentation/sale_form_screen.dart';
import 'package:financial_management/features/reports/presentation/report_charts.dart';
import 'package:financial_management/features/reports/presentation/reports_screen.dart';
import 'package:financial_management/features/transactions/presentation/transactions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

void main() {
  testWidgets('every expense of the period is listed, by date or by amount', (
    tester,
  ) async {
    // All today, so that the month never splits them; «تازه» is the newest.
    await pumpScreen(
      tester,
      const ReportsScreen(),
      size: const Size(360, 2200),
      entries: [
        entry(8, 1000, TransactionType.expense, categoryId: 1, note: 'تازه'),
        for (var i = 2; i <= 7; i++)
          entry(i, i * 1000, TransactionType.expense,
              categoryId: 1, note: 'خرج $i'),
      ],
    );
    double top(String note) => tester.getTopLeft(find.text(note)).dy;

    expect(find.text('همه‌ی هزینه‌ها'), findsOneWidget);
    // Newest first, and all seven, not only the five largest.
    expect(top('تازه'), lessThan(top('خرج 7')));

    await tester.tap(find.text('مبلغ'));
    await tester.pumpAndSettle();
    expect(top('خرج 7'), lessThan(top('خرج 2')));
    expect(top('خرج 2'), lessThan(top('تازه')));

    await tester.tap(find.text('تاریخ'));
    await tester.pumpAndSettle();
    expect(top('تازه'), lessThan(top('خرج 7')));
  });

  testWidgets('a report can be shown per period and chart', (tester) async {
    await pumpScreen(
      tester,
      const ReportsScreen(),
      size: const Size(360, 1600),
    );
    expect(find.byType(DonutChart), findsOneWidget);

    for (final period in ['هفته', 'فصل', 'سال', 'ماه']) {
      await tester.tap(find.text(period));
      await tester.pumpAndSettle();
      for (final chart in ['میله‌ای', 'خطی', 'دوناتی']) {
        await tester.tap(find.text(chart));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$period $chart');
      }
    }

    // A day has no line to draw.
    await tester.tap(find.text('روز'));
    await tester.pumpAndSettle();
    expect(find.text('خطی'), findsNothing);
    await tester.tap(find.text('میله‌ای'));
    await tester.pumpAndSettle();
    expect(find.byType(TrendChart), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('touching the donut shows the amount and its entries', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const ReportsScreen(),
      size: const Size(360, 1600),
      entries: [entry(1, 250000, TransactionType.expense, categoryId: 1)],
    );
    expect(find.text('خوراکی · 100٪'), findsNothing);

    // On the ring, above the middle of the chart.
    final centre = tester.getCenter(find.byType(DonutChart));
    await tester.tapAt(centre + const Offset(0, -76));
    await tester.pumpAndSettle();

    expect(find.text('خوراکی · 100٪'), findsOneWidget);
  });

  for (final (label, sold) in [('خرید', false), ('فروش', true)]) {
    testWidgets('investments can be shown, and a $label row opens', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const ReportsScreen(),
        size: const Size(360, 1800),
        investments: [
          Investment(
            id: 1,
            amount: 900000,
            date: DateTime.now(),
            kind: InvestmentKind.goldMelted,
            name: '',
            quantity: 1000,
            note: 'انگشتر',
          ),
        ],
        sales: [
          if (sold)
            InvestmentSale(
              id: 1,
              amount: 700000,
              date: DateTime.now(),
              kind: InvestmentKind.goldMelted,
              name: '',
              quantity: 100,
              note: 'سفر',
            ),
        ],
      );
      expect(find.text('انگشتر'), findsNothing);

      await tester.tap(find.text('با سرمایه'));
      await tester.pumpAndSettle();
      if (sold) {
        await tester.tap(find.text('درآمد').last);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text(sold ? 'سفر' : 'انگشتر').last);
      await tester.pumpAndSettle();

      expect(
        find.byType(sold ? SaleFormScreen : InvestmentFormScreen),
        findsOneWidget,
      );
    });
  }

  testWidgets('a partly paid coin counts what was paid, not its price', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const ReportsScreen(),
      size: const Size(360, 1800),
      investments: [
        Investment(
          id: 1,
          amount: 60000000,
          date: DateTime.now(),
          kind: InvestmentKind.coin,
          coinType: CoinType.half,
          name: '',
          quantity: 1,
          note: '',
        ),
      ],
      debts: const [
        Debt(
          cashPart: 0,
          id: 2,
          kind: DebtKind.investment,
          name: '',
          paidBefore: 10000000,
          investmentId: 1,
        ),
      ],
      investmentPayments: [
        InvestmentPayment(
          id: 1,
          debtId: 2,
          amount: 5000000,
          date: DateTime.now(),
          note: 'نیم سکه',
        ),
      ],
    );
    await tester.tap(find.text('با سرمایه'));
    await tester.pumpAndSettle();

    expect(find.text('-10,000,000'), findsWidgets);
    expect(find.text('-5,000,000'), findsWidgets);
    expect(find.textContaining('60,000,000'), findsNothing);
    expect(find.text('قسط نیم سکه'), findsWidgets);
  });

  testWidgets('the home button hides the amounts', (tester) async {
    await pumpScreen(tester, const HomeScreen());
    expect(find.text('250,000'), findsWidgets);

    await tester.tap(find.byTooltip('پنهان کردن مبلغ‌ها'));
    await tester.pumpAndSettle();

    expect(find.text('250,000'), findsNothing);
    expect(find.text('-250,000'), findsNothing);
    expect(find.text('••••••'), findsWidgets);
  });

  testWidgets('transactions can be searched', (tester) async {
    await pumpScreen(tester, const TransactionsScreen());
    await tester.tap(find.byTooltip('جستجو'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'کافه');
    await tester.pumpAndSettle();

    expect(find.text('-250,000'), findsOneWidget);
    expect(find.text('-840,000'), findsNothing);
  });
}
