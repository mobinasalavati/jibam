import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/database_provider.dart';
import 'package:financial_management/features/budget/presentation/budget_screen.dart';
import 'package:financial_management/features/investments/presentation/sale_form_screen.dart';
import 'package:financial_management/features/transactions/presentation/transaction_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    await db
        .into(db.goals)
        .insert(
          GoalsCompanion.insert(
            name: 'خودرو',
            targetAmount: 5000,
            targetDate: DateTime(2027),
            countsInvestments: const Value(true),
          ),
        );
    await db
        .into(db.investments)
        .insert(
          InvestmentsCompanion.insert(
            amount: 1000,
            date: DateTime(2026, 10, 1),
            kind: InvestmentKind.goldMelted,
            quantity: const Value(2000),
          ),
        );
  });
  tearDown(() => db.close());

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProviderOverride(db)],
        child: const MaterialApp(home: BudgetScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> buy(WidgetTester tester, String source) async {
    await tap(tester, find.text('خریدم'));
    await tap(tester, find.text(source));
  }

  Future<Goal> goal() async => (await db.select(db.goals).get()).single;

  testWidgets('selling now records the sale and asks for another', (
    tester,
  ) async {
    await pump(tester);
    await buy(tester, 'الان سرمایه می‌فروشم');

    expect(find.byType(SaleFormScreen), findsOneWidget);
    await tap(tester, find.textContaining('موجودی'));
    await tester.enterText(find.byType(TextFormField).at(0), '1');
    await tester.enterText(find.byType(TextFormField).at(1), '900');
    await tap(tester, find.text('ذخیره'));

    expect(find.text('فروش دیگری هم داری؟'), findsOneWidget);
    await tap(tester, find.text('خیر'));
    expect((await db.select(db.investmentSales).get()).single.note, 'خودرو');
    expect((await goal()).salePending, isFalse);
    expect((await goal()).doneAt, isNotNull);
    expect(find.text('انجام‌شده‌ها'), findsOneWidget);
    expect(find.text('فروش هنوز ثبت نشده'), findsNothing);
  });

  testWidgets('leaving the sale form keeps a reminder', (tester) async {
    await pump(tester);
    await buy(tester, 'الان سرمایه می‌فروشم');
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('فروش هنوز ثبت نشده'), findsOneWidget);
    expect(await db.select(db.investmentSales).get(), isEmpty);

    await tap(tester, find.text('لازم نیست'));
    expect(find.text('فروش هنوز ثبت نشده'), findsNothing);
    expect((await goal()).salePending, isFalse);
  });

  for (final source in ['فروشش را قبلاً ثبت کرده‌ام', 'از پول دیگر']) {
    testWidgets('bought with: $source', (tester) async {
      await pump(tester);
      await buy(tester, source);

      expect(find.byType(SaleFormScreen), findsNothing);
      expect((await goal()).salePending, isFalse);
      expect(find.text('انجام‌شده‌ها'), findsOneWidget);
    });
  }

  testWidgets('cancelling leaves the goal open', (tester) async {
    await pump(tester);
    await buy(tester, 'انصراف');

    expect((await goal()).doneAt, isNull);
  });

  testWidgets('the expense is linked and reopening keeps it', (tester) async {
    await pump(tester);
    await buy(tester, 'از پول دیگر');
    await tap(tester, find.text('ثبت خرج این خرید'));
    expect(find.byType(TransactionFormScreen), findsOneWidget);
    expect(find.text('5,000'), findsOneWidget);
    await tap(tester, find.text('دسته'));
    await tap(tester, find.text('سایر').last);
    await tap(tester, find.text('ذخیره'));

    final entry = (await db.select(db.transactionEntries).get()).single;
    expect((entry.amount, entry.note), (5000, 'خودرو'));
    expect(entry.goalId, (await goal()).id);
    expect(find.text('ثبت خرج این خرید'), findsNothing);

    await tap(tester, find.text('برگرداندن'));
    expect(find.textContaining('پاک نمی‌شود'), findsOneWidget);
    await tap(tester, find.text('برگردان'));
    expect((await goal()).doneAt, isNull);
    expect(await db.select(db.transactionEntries).get(), hasLength(1));
  });
}
