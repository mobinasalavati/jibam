import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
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

  Future<void> open(WidgetTester tester, RecurrenceFrequency frequency) async {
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
      startDate: frequency == RecurrenceFrequency.daily
          ? DateTime(2026, 12, 26)
          : DateTime(2026, 12, 27),
      startIsDue: true,
    );
    await pumpScreen(
      tester,
      const PaymentsScreen(),
      db: db,
      // What the page reads comes from the database here.
      recurring: await RecurringRepository(db).getAll(),
      entries: const [],
      now: now,
    );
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
    await tester.tap(find.text('پرداخت همه'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ثبت کن'));
    await tester.pumpAndSettle();

    expect(await db.select(db.transactionEntries).get(), hasLength(3));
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
