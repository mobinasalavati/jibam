import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/database_provider.dart';
import 'package:financial_management/core/time/now_provider.dart';
import 'package:financial_management/features/categories/presentation/categories_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

/// 1405/10/05, so Aban and Azar are complete after a first entry in Mehr.
final _now = DateTime(2026, 12, 26);

void main() {
  late AppDatabase db;
  late int food;

  setUp(() async {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final account = await db
        .into(db.accounts)
        .insert(AccountsCompanion.insert(name: 'a', type: AccountType.cash));
    final categories = await db.select(db.categories).get();
    food = categories.firstWhere((c) => c.kind == CategoryKind.expense).id;
    Future<void> add(DateTime date, int amount, TransactionType type) => db
        .into(db.transactionEntries)
        .insert(
          TransactionEntriesCompanion.insert(
            amount: amount,
            date: date,
            accountId: account,
            categoryId: Value(type == TransactionType.expense ? food : null),
            type: type,
          ),
        );
    await add(DateTime(2026, 10, 1), 1, TransactionType.expense);
    for (final date in [DateTime(2026, 11, 5), DateTime(2026, 12, 5)]) {
      await add(date, 1000, TransactionType.income);
      await add(date, 500, TransactionType.expense);
    }
    await db
        .into(db.budgets)
        .insert(
          BudgetsCompanion.insert(
            categoryId: Value(food),
            monthlyLimit: const Value(100),
            isFixed: const Value(true),
          ),
        );
  });
  tearDown(() => db.close());

  Future<void> saving(int amount) => db
      .into(db.savingPlans)
      .insert(
        SavingPlansCompanion.insert(id: const Value(1), monthly: amount),
      );

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProviderOverride(db),
          nowProvider.overrideWith((ref) => _now),
        ],
        child: const MaterialApp(home: CategoriesScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<Budget> budget() async => (await db.select(db.budgets).get()).single;

  testWidgets('accepting keeps the fixed flag', (tester) async {
    await saving(400);
    await pump(tester);

    expect(find.textContaining('با همین خرج هم'), findsOneWidget);
    await tap(tester, 'پذیرفتن پیشنهاد');
    await tap(tester, 'ثبت');

    final saved = await budget();
    expect((saved.monthlyLimit, saved.isFixed), (500, true));
  });

  testWidgets('cancelling saves nothing', (tester) async {
    await saving(400);
    await pump(tester);

    await tap(tester, 'پذیرفتن پیشنهاد');
    await tap(tester, 'انصراف');

    expect((await budget()).monthlyLimit, 100);
  });

  testWidgets('without a saving it only asks for one', (tester) async {
    await pump(tester);

    expect(find.textContaining('ماهی چقدر می‌خواهی'), findsOneWidget);
    expect(find.text('پذیرفتن پیشنهاد'), findsNothing);
  });

  testWidgets('it is on the expense tab only', (tester) async {
    await pump(tester);

    await tap(tester, 'درآمد');

    expect(find.text('پیشنهاد سقف'), findsNothing);
  });

  testWidgets('hidden amounts hide the suggestion', (tester) async {
    await saving(400);
    final categories = await db.select(db.categories).get();
    await pumpScreen(
      tester,
      const CategoriesScreen(),
      db: db,
      entries: await db.select(db.transactionEntries).get(),
      budgets: const [],
      manualSaving: 400,
      size: const Size(360, 1600),
      now: _now,
      hidden: true,
    );

    expect(categories, isNotEmpty);
    expect(find.textContaining('400'), findsNothing);
    expect(find.textContaining('500'), findsNothing);
  });
}
