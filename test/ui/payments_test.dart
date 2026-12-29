import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/widgets/app_card.dart';
import 'package:financial_management/features/home/presentation/home_screen.dart';
import 'package:financial_management/features/payments/presentation/payments_screen.dart';
import 'package:financial_management/features/recurring/data/recurring_repository.dart';
import 'package:financial_management/features/recurring/presentation/recurring_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

void main() {
  late AppDatabase db;
  final now = DateTime(2026, 12, 28);

  /// [loan] adds one of 300, 100 a month from 2026-12-30. [prepare] runs before
  /// the page is shown, so that the list of paid ones can be fed to it.
  Future<void> open(
    WidgetTester tester,
    RecurrenceFrequency frequency, {
    DateTime? start,
    bool loan = false,
    bool hidden = false,
    Future<void> Function()? prepare,
    Widget screen = const PaymentsScreen(),
  }) async {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    final account = await db
        .into(db.accounts)
        .insert(AccountsCompanion.insert(name: 'a', type: AccountType.cash));
    await RecurringRepository(db).add(
      amount: 900,
      accountId: account,
      note: 'اجاره',
      type: TransactionType.expense,
      frequency: frequency,
      startDate:
          start ??
          (frequency == RecurrenceFrequency.daily
              ? DateTime(2026, 12, 26)
              : DateTime(2026, 12, 27)),
      startIsDue: true,
    );
    if (loan) {
      await db
          .into(db.debts)
          .insert(
            DebtsCompanion.insert(
              kind: DebtKind.loan,
              name: const Value('وام'),
              total: const Value(300),
              date: Value(DateTime(2026, 12, 1)),
              monthly: const Value(100),
              firstDue: Value(DateTime(2026, 12, 30)),
            ),
          );
    }
    await prepare?.call();
    await pumpScreen(
      tester,
      screen,
      db: db,
      // What the page reads comes from the database here.
      recurring: await RecurringRepository(db).getAll(),
      debts: await db.select(db.debts).get(),
      entries: await db.select(db.transactionEntries).get(),
      hidden: hidden,
      now: now,
    );
  }

  Future<List<TransactionEntry>> entries() =>
      db.select(db.transactionEntries).get();
  Future<List<RecurringDue>> dues() => db.select(db.recurringDues).get();

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final undoBar = find.widgetWithText(SnackBarAction, 'برگشت');
  final payButton = find.widgetWithText(FilledButton, 'پرداخت کردم');
  Finder inDialog(String text) => find.descendant(
    of: find.byType(AlertDialog),
    matching: find.text(text),
  );
  Future<void> payRent() async {
    final rule = (await RecurringRepository(db).getAll()).single;
    await RecurringRepository(db)
        .pay(rule.id, DateTime(2026, 12, 27), date: DateTime(2026, 12, 27));
  }

  testWidgets('confirming a late cost records it on its own day', (
    tester,
  ) async {
    await open(tester, RecurrenceFrequency.monthly);
    expect(find.text('اجاره'), findsOneWidget);
    expect(find.textContaining('عقب‌افتاده'), findsOneWidget);

    await tester.tap(find.text('پرداخت کردم'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('پرداخت کردم').last);
    await tester.pumpAndSettle();

    final entry = (await db.select(db.transactionEntries).get()).single;
    expect((entry.amount, entry.date), (900, DateTime(2026, 12, 27)));
  });

  testWidgets('each card says how many days are left or past', (tester) async {
    await open(tester, RecurrenceFrequency.monthly, loan: true);
    // The rent was due yesterday, the installment comes in two days.
    expect(find.text('1 روز گذشته'), findsOneWidget);
    expect(find.text('2 روز مانده'), findsOneWidget);
  });

  testWidgets('a double tap on the confirm closes the dialog only', (
    tester,
  ) async {
    await open(tester, RecurrenceFrequency.monthly);
    await tester.tap(find.text('پرداخت کردم'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('پرداخت کردم').last);
    await tester.tap(find.text('پرداخت کردم').last);
    await tester.pumpAndSettle();

    expect(find.byType(PaymentsScreen), findsOneWidget);
    expect(await db.select(db.transactionEntries).get(), hasLength(1));
  });

  testWidgets('a cost can be set aside', (tester) async {
    await open(tester, RecurrenceFrequency.monthly);
    await tester.tap(find.text('پرداخت کردم'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('این بار نه / قبلاً ثبت کرده‌ام'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('کنار بگذار'));
    await tester.pumpAndSettle();

    expect((await db.select(db.recurringDues).get()).single.skipped, isTrue);
    expect(await db.select(db.transactionEntries).get(), isEmpty);
  });

  testWidgets('all the daily ones that have come are paid at once', (
    tester,
  ) async {
    await open(tester, RecurrenceFrequency.daily);
    await tap(tester, payButton);
    expect(find.textContaining('3 نوبت، جمعاً'), findsOneWidget);
    await tap(tester, inDialog('پرداخت'));

    expect(await entries(), hasLength(3));
    await tap(tester, undoBar);
    expect(await entries(), isEmpty);
  });

  testWidgets('every card is as tall as the others and has one button', (
    tester,
  ) async {
    await open(tester, RecurrenceFrequency.monthly, loan: true);
    Set<double> heights() => {
      for (final button in payButton.evaluate())
        tester
            .getSize(
              find
                  .ancestor(
                    of: find.byWidget(button.widget),
                    matching: find.byType(AppCard),
                  )
                  .first,
            )
            .height,
    };
    expect(payButton, findsNWidgets(2));
    final first = heights();
    expect(first, hasLength(1));

    // A later installment can be paid too.
    await tap(tester, find.widgetWithText(ChoiceChip, 'بهمن'));
    expect(payButton, findsNWidgets(2));
    expect(heights(), first);
  });

  testWidgets('a payment can be taken back from the message', (tester) async {
    await open(tester, RecurrenceFrequency.monthly);
    await tap(tester, payButton);
    await tap(tester, payButton.last);
    expect(await entries(), hasLength(1));

    await tap(tester, undoBar);
    expect(await entries(), isEmpty);
  });

  testWidgets('the message leaves by itself', (tester) async {
    await open(tester, RecurrenceFrequency.monthly);
    await tap(tester, payButton);
    await tap(tester, payButton.last);
    expect(undoBar, findsOneWidget);

    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
    expect(undoBar, findsNothing);
  });

  testWidgets('setting all aside can be taken back', (tester) async {
    await open(tester, RecurrenceFrequency.daily);
    await tap(tester, payButton);
    await tap(tester, inDialog('رد همه'));
    expect((await dues()).where((d) => d.skipped), hasLength(3));

    await tap(tester, undoBar);
    expect((await dues()).where((d) => d.skipped), isEmpty);
  });

  testWidgets('before its time a daily cost pays the first of the month', (
    tester,
  ) async {
    await open(
      tester,
      RecurrenceFrequency.daily,
      start: DateTime(2026, 12, 30),
    );
    await tap(tester, payButton);
    await tap(tester, payButton.last);

    expect((await dues()).single.day, 20261230);
    expect(await entries(), hasLength(1));
  });

  testWidgets('a paid row is taken back after a yes', (tester) async {
    await open(tester, RecurrenceFrequency.monthly, prepare: payRent);
    await tap(tester, find.widgetWithText(TextButton, 'برگشت'));
    expect(find.textContaining('دوباره پرداخت‌نشده'), findsOneWidget);
    await tap(tester, inDialog('برگشت'));

    expect(await entries(), isEmpty);
  });

  testWidgets('what was paid before the schedule is not listed', (
    tester,
  ) async {
    await open(
      tester,
      RecurrenceFrequency.monthly,
      loan: true,
      prepare: () async {
        final account = (await db.select(db.accounts).get()).single.id;
        await db
            .into(db.transactionEntries)
            .insert(
              TransactionEntriesCompanion.insert(
                amount: 50,
                date: DateTime(2026, 12, 27),
                accountId: account,
                type: TransactionType.expense,
                debtId: const Value(1),
                beforeSchedule: const Value(true),
              ),
            );
      },
    );

    expect(find.text('پرداخت‌شده در این ماه'), findsNothing);
  });

  testWidgets('a skipped row is brought back', (tester) async {
    await open(
      tester,
      RecurrenceFrequency.monthly,
      prepare: () async {
        final rule = (await RecurringRepository(db).getAll()).single;
        await RecurringRepository(db).skip(rule.id, DateTime(2026, 12, 27));
      },
    );
    expect(find.text('ردشده‌ها'), findsOneWidget);
    await tap(tester, find.widgetWithText(TextButton, 'برگشت'));

    expect((await dues()).single.skipped, isFalse);
    expect(find.text('ردشده‌ها'), findsNothing);
  });

  testWidgets('the form says which installment is paid, and it comes back', (
    tester,
  ) async {
    await open(
      tester,
      RecurrenceFrequency.monthly,
      start: DateTime(2027, 3, 1),
      loan: true,
    );
    await tap(tester, payButton);
    expect(find.textContaining('قسطِ '), findsOneWidget);
    await tap(tester, find.text('ذخیره'));
    expect(await entries(), hasLength(1));

    await tap(tester, undoBar);
    expect(await entries(), isEmpty);
  });

  testWidgets('a double tap on save records one payment', (tester) async {
    await open(
      tester,
      RecurrenceFrequency.monthly,
      start: DateTime(2027, 3, 1),
      loan: true,
    );
    await tap(tester, payButton);
    await tester.tap(find.text('ذخیره'));
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    expect(await entries(), hasLength(1));
    expect(find.byType(PaymentsScreen), findsOneWidget);
  });

  testWidgets('a late one skipped from last month can still come back', (
    tester,
  ) async {
    await open(
      tester,
      RecurrenceFrequency.monthly,
      start: DateTime(2026, 12, 10),
      prepare: () async {
        final rule = (await RecurringRepository(db).getAll()).single;
        await RecurringRepository(db).skip(rule.id, DateTime(2026, 12, 10));
      },
    );
    await tap(tester, find.widgetWithText(TextButton, 'برگشت'));

    expect((await dues()).single.skipped, isFalse);
  });

  testWidgets('the message still works after the page is left', (tester) async {
    await open(
      tester,
      RecurrenceFrequency.monthly,
      screen: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PaymentsScreen()),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tap(tester, find.text('open'));
    await tap(tester, payButton);
    await tap(tester, payButton.last);
    await tap(tester, find.byType(BackButton));
    expect(find.byType(PaymentsScreen), findsNothing);

    await tap(tester, undoBar);
    expect(await entries(), isEmpty);
  });

  testWidgets('hidden amounts stay hidden in the questions', (tester) async {
    await open(tester, RecurrenceFrequency.daily, hidden: true);
    await tap(tester, payButton);
    expect(find.textContaining('2,700'), findsNothing);
  });

  testWidgets('a new recurring cost is due from its first day', (tester) async {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await pumpScreen(tester, const RecurringFormScreen(), db: db);
    expect(find.text('تاریخ اولین سررسید'), findsOneWidget);

    await tester.tap(find.text('درآمد'));
    await tester.pumpAndSettle();
    expect(find.text('تاریخ شروع'), findsOneWidget);
  });

  testWidgets('the kind of a saved rule cannot change', (tester) async {
    await pumpScreen(
      tester,
      RecurringFormScreen(
        recurring: RecurringTransaction(
          id: 1,
          amount: 900,
          accountId: 1,
          note: 'اجاره',
          type: TransactionType.expense,
          frequency: RecurrenceFrequency.monthly,
          startDate: now,
          lastGeneratedDate: now,
          startIsDue: false,
        ),
      ),
    );
    final kinds = tester.widget<SegmentedButton<TransactionType>>(
      find.byType(SegmentedButton<TransactionType>),
    );
    expect(kinds.onSelectionChanged, isNull);
    // A rule from before keeps its wording.
    expect(find.text('تاریخ شروع'), findsOneWidget);
  });

  final homeCard = find.widgetWithText(ListTile, 'پرداخت‌های این ماه');
  Finder onCard(String text) =>
      find.descendant(of: homeCard, matching: find.textContaining(text));

  testWidgets('home leads to the payments, with what is unpaid', (
    tester,
  ) async {
    await open(tester, RecurrenceFrequency.monthly, screen: const HomeScreen());
    await tester.scrollUntilVisible(homeCard, 200);
    expect(onCard('پرداخت‌نشده: 900'), findsOneWidget);

    await tap(tester, homeCard);
    expect(find.byType(PaymentsScreen), findsOneWidget);
  });

  testWidgets('home says when all is paid', (tester) async {
    await open(
      tester,
      RecurrenceFrequency.monthly,
      screen: const HomeScreen(),
      prepare: () async {
        await payRent();
        // Next month's is not this month's business.
      },
    );
    await tester.scrollUntilVisible(homeCard, 200);
    expect(onCard('همه پرداخت شد'), findsOneWidget);
  });

  testWidgets('home says when there is nothing to pay', (tester) async {
    await pumpScreen(tester, const HomeScreen(), now: now);
    await tester.scrollUntilVisible(homeCard, 200);
    expect(onCard('چیزی برای پرداخت نیست'), findsOneWidget);
  });

  testWidgets('home hides what is unpaid', (tester) async {
    await open(
      tester,
      RecurrenceFrequency.monthly,
      screen: const HomeScreen(),
      hidden: true,
    );
    await tester.scrollUntilVisible(homeCard, 200);
    expect(onCard('900'), findsNothing);
  });

  testWidgets('home reminds of a late cost', (tester) async {
    final rule = RecurringTransaction(
      id: 1,
      amount: 900,
      accountId: 1,
      note: 'اجاره',
      type: TransactionType.expense,
      frequency: RecurrenceFrequency.monthly,
      startDate: DateTime(2026, 12, 27),
      lastGeneratedDate: DateTime(2026, 12, 26),
      startIsDue: true,
    );
    await pumpScreen(tester, const HomeScreen(), recurring: [rule], now: now);
    expect(find.textContaining('اجاره: 1 روز از سررسید گذشته'), findsOneWidget);
  });
}
