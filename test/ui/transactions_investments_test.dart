import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/investments/presentation/investment_form_screen.dart';
import 'package:financial_management/features/transactions/presentation/transactions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shamsi_date/shamsi_date.dart';

import 'ui_harness.dart';

DateTime day(int month, int d) {
  final date = Jalali(1405, month, d).toDateTime();
  return DateTime(date.year, date.month, date.day);
}

final today = day(10, 8);

TransactionEntry money(
  int id,
  int amount,
  TransactionType type, {
  String note = '',
}) => TransactionEntry(
  id: id,
  amount: amount,
  date: today,
  accountId: 1,
  categoryId: type == TransactionType.income ? 5 : 1,
  note: note,
  type: type,
);

Investment gold(int id, int amount, DateTime date) => Investment(
  id: id,
  amount: amount,
  date: date,
  kind: InvestmentKind.goldMelted,
  name: '',
  note: '',
);

final soldNote = InvestmentSale(
  id: 1,
  amount: 700,
  date: today,
  kind: InvestmentKind.goldMelted,
  name: '',
  quantity: 1,
  note: 'ماشین',
);

void main() {
  Future<void> pump(
    WidgetTester tester, {
    List<TransactionEntry> entries = const [],
    List<Investment> investments = const [],
    List<InvestmentSale> sales = const [],
    List<Debt> debts = const [],
    List<InvestmentPayment> payments = const [],
    Stream<List<InvestmentPayment>>? paymentsStream,
    Size size = const Size(360, 1200),
    double textScale = 1,
  }) => pumpScreen(
    tester,
    const TransactionsScreen(),
    entries: entries,
    investments: investments,
    sales: sales,
    debts: debts,
    investmentPayments: payments,
    investmentPaymentsStream: paymentsStream,
    now: today,
    size: size,
    textScale: textScale,
  );

  Future<void> search(WidgetTester tester, String text) async {
    await tester.tap(find.byTooltip('جستجو'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), text);
    await tester.pumpAndSettle();
  }

  testWidgets('a purchase is listed, marked, and opens its form', (
    tester,
  ) async {
    await pump(tester, investments: [gold(1, 800, today)]);
    expect(find.text('خرید طلای آب‌شده'), findsOneWidget);
    expect(find.text('سرمایه'), findsWidgets);
    expect(find.text('تراکنشی ثبت نشده است'), findsNothing);
    await tester.tap(find.text('خرید طلای آب‌شده'));
    await tester.pumpAndSettle();
    expect(find.byType(InvestmentFormScreen), findsOneWidget);
  });

  testWidgets('this month says where the income went', (tester) async {
    await pump(
      tester,
      entries: [
        money(1, 1000, TransactionType.income),
        money(2, 300, TransactionType.expense),
      ],
      investments: [gold(1, 200, today), gold(2, 999, day(9, 3))],
    );
    expect(find.text('این ماه'), findsOneWidget);
    expect(find.text('درآمد: 1,000'), findsOneWidget);
    expect(find.text('خرج: 300'), findsOneWidget);
    expect(find.text('سرمایه: 200'), findsOneWidget);
    expect(find.text('از درآمد ماند: 500'), findsOneWidget);
    expect(find.textContaining('فروش سرمایه'), findsNothing);
    // Last month's is still listed.
    expect(find.text('-999'), findsOneWidget);
  });

  testWidgets('more than the income says so without a minus', (tester) async {
    await pump(tester, investments: [gold(1, 800, today)]);
    expect(find.text('بیشتر از درآمد: 800'), findsOneWidget);
  });

  testWidgets('a search sums what it shows and no difference', (tester) async {
    await pump(
      tester,
      entries: [money(2, 300, TransactionType.expense, note: 'نان')],
      investments: [gold(1, 200, today)],
    );
    await search(tester, 'سرمایه');
    expect(find.text('نان'), findsNothing);
    expect(find.text('خرید طلای آب‌شده'), findsOneWidget);
    expect(find.text('جمع این فهرست'), findsOneWidget);
    expect(find.text('سرمایه: 200'), findsOneWidget);
    expect(find.textContaining('خرج:'), findsNothing);
    expect(find.textContaining('از درآمد'), findsNothing);
  });

  testWidgets('a sale keeps its words beside the mark', (tester) async {
    await pump(tester, sales: [soldNote]);
    expect(find.textContaining('سرمایه · فروش: طلای آب‌شده'), findsOneWidget);
    expect(find.text('فروش سرمایه: 700'), findsOneWidget);
    await search(tester, 'فروش');
    expect(find.text('ماشین'), findsOneWidget);
  });

  testWidgets('an installment with an empty line is still marked', (
    tester,
  ) async {
    await pump(
      tester,
      investments: [gold(1, 600, day(9, 3))],
      debts: const [
        Debt(
          cashPart: 0,
          id: 2,
          kind: DebtKind.investment,
          name: '',
          paidBefore: 0,
          investmentId: 1,
        ),
      ],
      payments: [
        InvestmentPayment(
          id: 1,
          debtId: 2,
          amount: 30,
          date: today,
          note: 'طلای آب‌شده',
        ),
      ],
    );
    expect(find.text('قسط طلای آب‌شده'), findsOneWidget);
    expect(find.text('سرمایه'), findsOneWidget);
    expect(find.text('سرمایه: 30'), findsOneWidget);
  });

  testWidgets('a source that failed shows no sums', (tester) async {
    await pump(
      tester,
      investments: [gold(1, 600, today)],
      paymentsStream: Stream.error(StateError('boom')),
    );
    expect(find.textContaining('boom'), findsOneWidget);
    expect(find.text('این ماه'), findsNothing);
    expect(find.text('خرید طلای آب‌شده'), findsNothing);
  });

  testWidgets('long amounts fit a small phone', (tester) async {
    await pump(
      tester,
      entries: [
        money(1, 999999999999, TransactionType.income),
        money(2, 987654321000, TransactionType.expense),
      ],
      investments: [gold(1, 999999999999, today)],
      sales: [soldNote.copyWith(amount: 999999999999)],
      size: const Size(320, 640),
      textScale: 1.4,
    );
    expect(tester.takeException(), isNull);
  });
}
