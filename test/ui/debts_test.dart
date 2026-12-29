import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:financial_management/features/debts/data/debt_check.dart';
import 'package:financial_management/features/debts/domain/debt_math.dart';
import 'package:financial_management/features/debts/domain/installment_plan.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/debts/domain/debt_category.dart';
import 'package:financial_management/features/debts/presentation/debt_card.dart';
import 'package:financial_management/features/debts/presentation/debt_category_screen.dart';
import 'package:financial_management/features/debts/presentation/debt_detail_screen.dart';
import 'package:financial_management/features/debts/presentation/debts_screen.dart';
import 'package:financial_management/features/debts/presentation/loan_form_screen.dart';
import 'package:financial_management/features/debts/presentation/payment_form_screen.dart';
import 'package:financial_management/features/debts/presentation/purchase_debt_form_screen.dart';
import 'package:financial_management/features/home/presentation/home_screen.dart';
import 'package:financial_management/features/transactions/presentation/transaction_form_screen.dart';
import 'package:financial_management/core/utils/date_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

const m = 1000000;

/// 6 Dey 1405.
final now = DateTime(2026, 12, 27);

/// 10m on the first of each month from Azar: two are past, 5m of them paid.
final loan = Debt(
  cashPart: 0,
  id: 1,
  kind: DebtKind.loan,
  name: 'وام بانک',
  total: 60 * m,
  date: DateTime(2026, 10, 1),
  paidBefore: 0,
  monthly: 10 * m,
  firstDue: DateTime(2026, 11, 22),
);
final phone = Debt(
  cashPart: 0,
  id: 2,
  kind: DebtKind.purchase,
  name: 'گوشی',
  total: 20 * m,
  date: DateTime(2026, 10, 1),
  paidBefore: 8 * m,
);
final settled = Debt(
  cashPart: 0,
  id: 3,
  kind: DebtKind.purchase,
  name: 'یخچال',
  total: 7 * m,
  date: DateTime(2026, 10, 1),
  paidBefore: 7 * m,
);

final paid = TransactionEntry(
  id: 9,
  amount: 5 * m,
  date: DateTime(2026, 11, 25),
  accountId: 1,
  note: 'قسط اول',
  type: TransactionType.expense,
  debtId: 1,
);

const coinDebt = Debt(
  cashPart: 0,
  id: 4,
  kind: DebtKind.investment,
  name: '',
  paidBefore: 10 * m,
  investmentId: 1,
);
final coin = Investment(
  id: 1,
  amount: 60 * m,
  date: DateTime(2026, 10, 1),
  kind: InvestmentKind.coin,
  coinType: CoinType.half,
  name: '',
  quantity: 1,
  note: '',
);
final coinPayment = InvestmentPayment(
  id: 1,
  debtId: 4,
  amount: 15 * m,
  date: DateTime(2026, 11, 1),
  note: 'قسط سکه',
);

Future<void> show(
  WidgetTester tester,
  Widget screen, {
  List<Debt>? debts,
  List<TransactionEntry>? entries,
  bool hidden = false,
  Size size = const Size(360, 1600),
  double textScale = 1,
}) => pumpScreen(
  tester,
  screen,
  size: size,
  textScale: textScale,
  now: now,
  hidden: hidden,
  debts: debts ?? [loan, phone, settled, coinDebt],
  entries: entries ?? [paid],
  investments: [coin],
  investmentPayments: [coinPayment],
);

String field(WidgetTester tester, String label) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.widgetWithText(TextFormField, label),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

void main() {
  testWidgets('shows what is left, what is due and the settled ones', (
    tester,
  ) async {
    await show(tester, const DebtsScreen());

    // 55m on the loan, 12m on the phone, 35m on the coin.
    expect(find.text('مانده‌ی کل: 102,000,000 تومان'), findsOneWidget);
    expect(find.text('تا آخر این ماه (دی)'), findsOneWidget);
    expect(find.text('15,000,000'), findsOneWidget);
    expect(find.text('15,000,000 عقب‌افتاده'), findsOneWidget);
    // The months after this one, to the last installment.
    expect(find.widgetWithText(ChoiceChip, 'بهمن'), findsOneWidget);
    // The settled ones are on their category's page.
    await tester.pumpWidget(const SizedBox());
    await show(tester, const DebtCategoryScreen(DebtCategory.purchases));
    expect(find.text('تسویه‌شده‌ها'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('یخچال')).dy,
      greaterThan(tester.getTopLeft(find.text('تسویه‌شده‌ها')).dy),
    );
    // Paying is on each debt's own page.
    expect(find.text('پرداخت'), findsNothing);
  });

  testWidgets('a month with nothing late has no bracket', (tester) async {
    await show(
      tester,
      const DebtsScreen(),
      debts: [loan.copyWith(firstDue: const Value(null))],
    );

    // Nothing is scheduled, so only what is left is shown.
    expect(find.textContaining('تا آخر این ماه'), findsNothing);
    expect(find.textContaining('عقب‌افتاده'), findsNothing);
    expect(find.text('مانده‌ی کل'), findsOneWidget);
  });

  testWidgets('tapping a month lists its installments', (tester) async {
    await show(tester, const DebtsScreen());
    final list = find.byKey(const Key('month-installments'));
    Finder inList(String text) =>
        find.descendant(of: list, matching: find.text(text));

    // This month, with what is late: half of Azar and all of Dey.
    expect(inList('وام بانک'), findsNWidgets(2));
    expect(inList('5,000,000'), findsOneWidget);
    expect(inList('10,000,000'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'بهمن'));
    await tester.pumpAndSettle();

    expect(find.text('قسط‌های بهمن'), findsOneWidget);
    expect(find.text('تا آخر این ماه (دی)'), findsNothing);
    expect(inList('وام بانک'), findsOneWidget);
    expect(inList(formatJalaliDate(DateTime(2027, 1, 21))), findsOneWidget);
    // The month's sum and its one row.
    expect(find.text('10,000,000'), findsNWidgets(2));
    expect(find.text('15,000,000 عقب‌افتاده'), findsNothing);
  });

  testWidgets('paying starts with the next installment', (tester) async {
    await show(tester, DebtDetailScreen(loan.id), debts: [loan]);
    await tester.tap(find.text('پرداخت'));
    await tester.pumpAndSettle();

    expect(find.byType(PaymentFormScreen), findsOneWidget);
    expect(field(tester, 'مبلغ'), '5,000,000');

    await tester.enterText(find.widgetWithText(TextFormField, 'مبلغ'), '99000000');
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();
    expect(
      find.text('اگر دیرکرد یا کارمزد داده‌ای، اول کل مبلغ را اصلاح کن.'),
      findsOneWidget,
    );
  });

  testWidgets('without a schedule the amount starts empty', (tester) async {
    await show(tester, DebtDetailScreen(phone.id), debts: [phone]);
    await tester.tap(find.text('پرداخت'));
    await tester.pumpAndSettle();

    expect(field(tester, 'مبلغ'), '');
  });

  testWidgets('a payment of a loan opens its transaction', (tester) async {
    await show(tester, const DebtDetailScreen(1));
    await tester.tap(find.text('قسط اول'));
    await tester.pumpAndSettle();

    expect(find.byType(TransactionFormScreen), findsOneWidget);
  });

  testWidgets('a payment of a coin can be edited and deleted', (tester) async {
    await show(tester, const DebtDetailScreen(4));
    await tester.tap(find.text('قسط سکه'));
    await tester.pumpAndSettle();

    expect(find.byType(PaymentFormScreen), findsOneWidget);
    expect(field(tester, 'مبلغ'), '15,000,000');
    expect(find.byTooltip('حذف'), findsOneWidget);
  });

  testWidgets('a new loan is recorded as income only if it is just taken', (
    tester,
  ) async {
    await pumpScreen(tester, const LoanFormScreen(), size: const Size(360, 1600));
    bool on() => tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value;
    expect(on(), isTrue);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'تا الان چقدر پس داده‌ام (اختیاری)'),
      '1000',
    );
    await tester.pumpAndSettle();
    expect(on(), isFalse);
  });

  testWidgets('editing a loan offers no income', (tester) async {
    await show(tester, const DebtDetailScreen(1));
    await tester.tap(find.byTooltip('ویرایش'));
    await tester.pumpAndSettle();

    expect(find.byType(LoanFormScreen), findsOneWidget);
    expect(find.byType(SwitchListTile), findsNothing);
    expect(field(tester, 'مبلغ هر قسط (اختیاری)'), '10,000,000');
  });

  testWidgets('saving a loan and a purchase writes them', (tester) async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    Future<void> type(String label, String text) =>
        tester.enterText(find.widgetWithText(TextFormField, label), text);

    await pumpScreen(tester, const LoanFormScreen(), db: db, size: const Size(360, 1600));
    await type('اسم وام', 'وام دوستم');
    await type('کل مبلغی که باید پس بدهم', '3000');
    await type('مبلغی که گرفتم (اختیاری)', '2500');
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox());
    await pumpScreen(tester, const PurchaseDebtFormScreen(), db: db, size: const Size(360, 1600));
    await type('چه خریدی؟', 'گوشی');
    await type('قیمت کامل', '900');
    await type('تا الان چقدر داده‌ام (اختیاری)', '100');
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    expect(
      [for (final d in await db.select(db.debts).get()) (d.name, d.total)],
      [('وام دوستم', 3000), ('گوشی', 900)],
    );
    expect(
      [for (final t in await db.select(db.transactionEntries).get()) (t.type, t.amount)],
      [(TransactionType.income, 2500), (TransactionType.expense, 100)],
    );
  });

  testWidgets('a loan is worked out from its installments', (tester) async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    Future<void> type(String label, String text) =>
        tester.enterText(find.widgetWithText(TextFormField, label), text);

    await pumpScreen(tester, const LoanFormScreen(), db: db, size: const Size(360, 1600));
    await type('اسم وام', 'وام بانک');
    await type('مبلغی که گرفتم (اختیاری)', '1000');
    await type('مبلغ هر قسط (اختیاری)', '100');
    await type('چند قسط است؟ (چند ماه)', '۱۲');
    await type('تا الان چقدر پس داده‌ام (اختیاری)', '200');
    await tester.pumpAndSettle();
    expect(find.textContaining('حساب می‌شود: 1,200'), findsOneWidget);
    expect(find.textContaining('200 تومان بیشتر'), findsOneWidget);

    await tester.tap(find.text('تاریخ اولین قسط (اختیاری)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تأیید'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    final debt = (await db.select(db.debts).get()).single;
    final now = DateTime.now();
    expect((debt.total, debt.monthly, debt.paidBefore), (1200, 100, 200));
    // Two installments are paid, so the next one is the third.
    expect(debt.firstDue, dueDate(DateTime(now.year, now.month, now.day), 2));
  });

  testWidgets('a loan needs its installments or its total', (tester) async {
    await pumpScreen(tester, const LoanFormScreen(), size: const Size(360, 1600));
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();
    expect(find.text('قسط و تعدادش، یا کل مبلغ را بنویسید'), findsOneWidget);
  });

  testWidgets('a card leads with the days left and stays short', (
    tester,
  ) async {
    await show(
      tester,
      const DebtCategoryScreen(DebtCategory.loans),
      debts: [loan.copyWith(firstDue: Value(DateTime(2027, 1, 2)))],
    );

    expect(find.text('6 روز مانده'), findsOneWidget);
    expect(
      find.text(
        'قسط 1 از 6: 5,000,000 تومان · '
        '${formatJalaliDate(DateTime(2027, 1, 2))}',
      ),
      findsOneWidget,
    );
    expect(find.text('6 قسط مانده · 55,000,000 تومان'), findsOneWidget);
    expect(find.textContaining('پرداخت‌شده'), findsNothing);
  });

  testWidgets('a late installment says how late', (tester) async {
    // 1 Azar, seen on 6 Dey.
    await show(tester, const DebtCategoryScreen(DebtCategory.loans), debts: [loan]);
    expect(find.text('35 روز گذشته'), findsOneWidget);
  });

  testWidgets('installments already past count as paid when none is written', (
    tester,
  ) async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    Future<void> type(String label, String text) =>
        tester.enterText(find.widgetWithText(TextFormField, label), text);
    final today = DateTime.now();
    final first = DateTime(today.year, today.month, today.day);

    // Seen on the day of the fourth installment: three are past.
    await pumpScreen(
      tester,
      const LoanFormScreen(),
      db: db,
      now: dueDate(first, 3),
      size: const Size(360, 1600),
    );
    await type('اسم وام', 'بلو');
    await type('مبلغ هر قسط (اختیاری)', '100');
    await type('چند قسط است؟ (چند ماه)', '12');
    await tester.tap(find.text('تاریخ اولین قسط (اختیاری)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تأیید'));
    await tester.pumpAndSettle();

    expect(find.text('خالی بگذارید؛ حساب می‌شود: 3 قسط = 300 تومان'), findsOneWidget);
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    final debt = (await db.select(db.debts).get()).single;
    expect((debt.total, debt.paidBefore), (1200, 300));
    expect(debt.firstDue, dueDate(first, 3));
  });

  test('installments past are those before today, never more than there are', () {
    final first = DateTime(2026, 11, 22);
    expect(installmentsPassed(first, DateTime(2026, 11, 22), 12), 0);
    expect(installmentsPassed(first, DateTime(2026, 11, 23), 12), 1);
    expect(installmentsPassed(first, DateTime(2026, 12, 27), 12), 2);
    expect(installmentsPassed(first, DateTime(2030, 1, 1), 12), 12);
    expect(installmentsPassed(first, DateTime(2026, 1, 1), 12), 0);
  });

  testWidgets('a purchase can have a different amount each month', (
    tester,
  ) async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    Future<void> type(String label, String text) =>
        tester.enterText(find.widgetWithText(TextFormField, label), text);
    Future<void> open(DebtState? existing) => pumpScreen(
      tester,
      PurchaseDebtFormScreen(existing: existing),
      db: db,
      size: const Size(360, 1600),
    );
    final today = DateTime.now();
    final first = DateTime(today.year, today.month, today.day);

    await open(null);
    await type('چه خریدی؟', 'اسنپ‌پی');
    await tester.tap(find.text('مبلغ هر ماه فرق دارد'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'قیمت کامل'), findsNothing);
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();
    expect(find.text('دست‌کم یک قسط را بنویسید'), findsOneWidget);

    await type('مبلغ قسط 1', '100');
    await type('مبلغ قسط 2', '250');
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();
    expect(find.text('تاریخ را انتخاب کنید'), findsNWidgets(2));

    // The first date fills the months after it.
    await tester.tap(find.text('تاریخ قسط 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تأیید'));
    await tester.pumpAndSettle();
    expect(find.text(formatDate(dueDate(first, 2))), findsOneWidget);
    expect(find.text('جمع: 350 تومان'), findsOneWidget);
    await tester.tap(find.text('قسط بعدی'));
    await tester.pumpAndSettle();
    expect(find.text(formatDate(dueDate(first, 3))), findsOneWidget);
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    final debt = (await db.select(db.debts).get()).single;
    expect(debt.total, 350);
    expect(
      [for (final i in decodePlan(debt.installments!)) (i.date, i.amount)],
      [(first, 100), (dueDate(first, 1), 250)],
    );

    // Opened again, it shows what was typed.
    await tester.pumpWidget(const SizedBox());
    final state = (await loadDebtStates(db)).single;
    await open(state);
    expect(field(tester, 'مبلغ قسط 2'), '250');
    expect(find.text('مبلغ هر ماه فرق دارد'), findsNothing);

    // Paying says the amount paid is what that month was.
    await tester.pumpWidget(const SizedBox());
    await pumpScreen(tester, PaymentFormScreen(state: state), db: db);
    expect(field(tester, 'مبلغ'), '100');
    await type('مبلغ', '130');
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();
    final paid = (await loadDebtStates(db)).single;
    expect((paid.total, paid.remaining, paid.nextDueAmount), (380, 250, 250));
  });

  test('the months add up every debt', () {
    // 6 Dey: the loan's Azar is half paid; the plan has Dey and Esfand.
    final states = debtStates(
      debts: [
        loan,
        Debt(
          cashPart: 0,
          id: 7,
          kind: DebtKind.purchase,
          name: 'اسنپ‌پی',
          total: 700,
          date: DateTime(2026, 12, 1),
          paidBefore: 0,
          installments: encodePlan([
            (date: DateTime(2027, 1, 19), amount: 300),
            (date: DateTime(2027, 3, 1), amount: 400),
          ]),
        ),
      ],
      investments: const [],
      transactions: [paid],
      payments: const [],
      now: now,
    );
    final months = installmentMonths(states, now);
    expect(
      [
        for (final (month, list) in months)
          (month.month, list.fold(0, (sum, e) => sum + e.$2.amount)),
      ],
      [
        (10, 15 * m + 300),
        (11, 10 * m),
        (12, 10 * m + 400),
        (1, 10 * m),
        (2, 10 * m),
      ],
    );
    expect([for (final (name, _) in months.first.$2) name], [
      'وام بانک',
      'وام بانک',
      'اسنپ‌پی',
    ]);
    expect(
      months.expand((e) => e.$2).fold(0, (sum, e) => sum + e.$2.amount),
      states.fold(0, (sum, s) => sum + s.remaining),
    );
  });

  testWidgets('one of the two schedule fields is not enough', (tester) async {
    await pumpScreen(tester, const PurchaseDebtFormScreen(), size: const Size(360, 1600));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'مبلغ هر قسط (اختیاری)'),
      '100',
    );
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    expect(find.text('تاریخ را هم انتخاب کنید'), findsOneWidget);
  });

  testWidgets('hidden amounts hide every number', (tester) async {
    for (final screen in [
      const DebtsScreen(),
      const DebtCategoryScreen(DebtCategory.loans),
      const DebtDetailScreen(4),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await show(tester, screen, hidden: true);
      expect(find.textContaining(',000'), findsNothing);
      expect(find.textContaining('••••'), findsWidgets);
    }
  });

  testWidgets('home reminds of an installment a few days before', (
    tester,
  ) async {
    final soon = Debt(
      cashPart: 0,
      id: 8,
      kind: DebtKind.loan,
      name: 'وام ماشین',
      total: 30 * m,
      date: DateTime(2026, 10, 1),
      paidBefore: 0,
      monthly: 10 * m,
      firstDue: DateTime(2026, 12, 20),
    );
    Future<void> at(DateTime day) async {
      await tester.pumpWidget(const SizedBox());
      await pumpScreen(
        tester,
        const HomeScreen(),
        debts: [soon],
        entries: const [],
        now: day,
        size: const Size(360, 1600),
      );
    }

    final reminder = find.textContaining('وام ماشین');
    await at(DateTime(2026, 12, 14));
    expect(reminder, findsNothing);
    await at(DateTime(2026, 12, 15));
    expect(find.text('قسط وام ماشین: 5 روز دیگر'), findsOneWidget);
    await at(DateTime(2026, 12, 19));
    expect(find.text('قسط وام ماشین: فردا'), findsOneWidget);
    await at(DateTime(2026, 12, 20));
    expect(find.text('قسط وام ماشین: امروز'), findsOneWidget);
    await at(DateTime(2026, 12, 23));
    expect(find.text('قسط وام ماشین: 3 روز از سررسید گذشته'), findsOneWidget);
  });

  testWidgets('home no longer has the installments card', (tester) async {
    await show(tester, const HomeScreen());
    expect(find.text('وام و قسط‌ها'), findsNothing);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    for (final screen in [
      const DebtsScreen(),
      const DebtDetailScreen(1),
      const LoanFormScreen(),
      const PurchaseDebtFormScreen(),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await show(tester, screen, size: const Size(360, 640), textScale: 1.3);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a minus sign in what was paid is refused', (tester) async {
    for (final screen in [
      const LoanFormScreen(),
      const PurchaseDebtFormScreen(),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await show(tester, screen);
      await tester.enterText(find.byType(TextFormField).at(0), 'x');
      await tester.enterText(find.byType(TextFormField).at(1), '100');
      await tester.enterText(
        find.textContaining('تا الان').evaluate().isEmpty
            ? find.byType(TextFormField).at(2)
            : find.widgetWithText(
                TextFormField,
                screen is LoanFormScreen
                    ? 'تا الان چقدر پس داده‌ام (اختیاری)'
                    : 'تا الان چقدر داده‌ام (اختیاری)',
              ),
        '-5000',
      );
      await tester.tap(find.text('ذخیره'));
      await tester.pumpAndSettle();
      expect(find.text('نمی‌تواند منفی باشد'), findsOneWidget);
    }
  });

  testWidgets('a debt that is gone is said to be, not loaded forever', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const DebtDetailScreen(99),
      debts: [loan],
      entries: const [],
    );

    expect(find.text('این مورد دیگر در وام و قسط‌ها نیست'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('editing says which payments are already counted', (
    tester,
  ) async {
    const note = '5,000,000 تومان پرداختِ ثبت‌شده جدا حساب شده؛ اینجا ننویس';
    await show(tester, const DebtCategoryScreen(DebtCategory.loans), debts: [loan]);
    await tester.tap(find.widgetWithText(DebtCard, 'وام بانک'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('ویرایش'));
    await tester.pumpAndSettle();
    expect(find.text(note), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await show(
      tester,
      const DebtCategoryScreen(DebtCategory.purchases),
      debts: [phone],
    );
    await tester.tap(find.widgetWithText(DebtCard, 'گوشی'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('ویرایش'));
    await tester.pumpAndSettle();
    expect(find.textContaining('جدا حساب شده'), findsNothing);
  });
}
