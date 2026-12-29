import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/database_provider.dart';
import 'package:financial_management/core/time/now_provider.dart';
import 'package:financial_management/features/budget/presentation/budget_screen.dart';
import 'package:financial_management/features/budget/presentation/goal_form_screen.dart';
import 'package:financial_management/features/home/presentation/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

/// 1405/10/05, so Aban and Azar are complete after a first entry in Mehr.
final _now = DateTime(2026, 12, 26);

TransactionEntry _on(
  int id,
  DateTime date,
  int amount,
  TransactionType type, [
  int categoryId = 1,
]) => TransactionEntry(
  id: id,
  amount: amount,
  date: date,
  accountId: 1,
  categoryId: type == TransactionType.income ? 5 : categoryId,
  note: '',
  type: type,
);

List<TransactionEntry> _history({int income = 1000, int expense = 500}) => [
  _on(1, DateTime(2026, 10, 1), 1, TransactionType.expense),
  for (final (i, date) in [
    DateTime(2026, 11, 5),
    DateTime(2026, 12, 5),
  ].indexed) ...[
    if (income > 0) _on(10 + i, date, income, TransactionType.income),
    _on(20 + i, date, expense, TransactionType.expense),
  ],
];

Goal _goal({
  int id = 1,
  int target = 900000,
  int saved = 0,
  bool counts = false,
}) =>
    Goal(
      id: id,
      name: 'خانه',
      targetAmount: target,
      savedAmount: saved,
      targetDate: DateTime(2027, 3, 1),
      countsInvestments: counts,
      salePending: false,
    );

void main() {
  Future<void> pump(
    WidgetTester tester, {
    List<TransactionEntry> entries = const [],
    List<Budget> budgets = const [],
    List<Goal> goals = const [],
  }) => pumpScreen(
    tester,
    const BudgetScreen(),
    entries: entries,
    budgets: budgets,
    goals: goals,
    now: _now,
  );

  testWidgets('home leaves the screen to the side menu', (tester) async {
    await pumpScreen(tester, const HomeScreen());

    expect(find.text('بودجه و هدف'), findsNothing);
  });

  testWidgets('a limit shows what is spent of it and where it stands', (
    tester,
  ) async {
    await pump(
      tester,
      entries: [_on(1, _now, 900, TransactionType.expense)],
      budgets: const [
        Budget(categoryId: 1, monthlyLimit: 1000, isFixed: false),
      ],
    );

    expect(find.text('900 تومان از 1,000 تومان'), findsOneWidget);
    expect(find.text('نزدیک سقف'), findsOneWidget);
  });

  testWidgets('a goal shows how near it is and about when', (tester) async {
    await pumpScreen(
      tester,
      const BudgetScreen(),
      goals: [_goal(saved: 90000)],
      manualSaving: 270000,
      now: _now,
    );

    expect(find.text('10%'), findsOneWidget);
    expect(find.text('90,000 تومان از 900,000 تومان'), findsOneWidget);
    // Three months from Dey 1405.
    expect(find.text('حدود اسفند 1405'), findsOneWidget);
    expect(find.text('ماهی چقدر: 270,000 تومان'), findsOneWidget);
    expect(find.textContaining('هر تاریخ یعنی'), findsOneWidget);
    expect(find.textContaining('سرمایه برای این هدف'), findsOneWidget);
    expect(find.text('پیشنهاد سقف'), findsNothing);
  });

  testWidgets('a reached goal and one without a saving say so', (tester) async {
    await pump(
      tester,
      goals: [_goal(saved: 900000), _goal(id: 2, counts: true)],
    );

    expect(find.text('رسیدی'), findsOneWidget);
    expect(find.text('پس‌انداز ماهانه را بنویس'), findsOneWidget);
    // Typed saving with the switch off may be the gold itself.
    expect(find.textContaining('سرمایه برای این هدف'), findsOneWidget);
  });

  testWidgets('hidden amounts hide the percent and the bar too', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const BudgetScreen(),
      goals: [_goal(saved: 90000)],
      budgets: const [
        Budget(categoryId: 1, monthlyLimit: 1000, isFixed: false),
      ],
      manualSaving: 270000,
      hidden: true,
      now: _now,
    );

    expect(find.textContaining('90,000'), findsNothing);
    expect(find.textContaining('270,000'), findsNothing);
    expect(find.textContaining('1,000'), findsNothing);
    expect(find.textContaining('10%'), findsNothing);
    final bars = tester.widgetList<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bars.last.value, 0);
  });

  testWidgets('the goal form asks no date', (tester) async {
    await pumpScreen(tester, const GoalFormScreen());

    expect(find.textContaining('تاریخ'), findsNothing);
    expect(find.text('پس‌انداز شده'), findsNothing);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
  });

  testWidgets('fits a small phone with large text', (tester) async {
    await pumpScreen(
      tester,
      const BudgetScreen(),
      size: const Size(320, 568),
      textScale: 1.3,
      entries: _history(income: 1000000000000, expense: 900000000000),
      budgets: const [
        Budget(categoryId: 1, monthlyLimit: 1000000000000, isFixed: false),
      ],
      goals: [_goal(target: 1000000000000)],
      now: _now,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the goal form fits a small phone with large text', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      GoalFormScreen(goal: _goal(target: 1000000000000)),
      size: const Size(320, 568),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
  });

  group('saving', () {
    late AppDatabase db;
    setUp(() {
      db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
    });
    tearDown(() => db.close());

    Future<void> pumpReal(WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 760);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProviderOverride(db),
            nowProvider.overrideWith((ref) => _now),
          ],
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

    testWidgets('a goal can be added, edited and deleted', (tester) async {
      await pumpReal(tester);

      await tap(tester, find.text('هدف تازه'));
      await tester.enterText(find.byType(TextFormField).at(0), 'خودرو');
      await tester.enterText(find.byType(TextFormField).at(1), '۵۰۰۰');
      await tap(tester, find.text('ذخیره'));
      expect(find.text('خودرو'), findsOneWidget);
      expect((await db.select(db.goals).get()).single.savedAmount, 0);

      await tap(tester, find.text('خودرو'));
      await tester.enterText(find.byType(TextFormField).at(1), '6000');
      await tap(tester, find.text('ذخیره'));
      expect((await db.select(db.goals).get()).single.targetAmount, 6000);

      await tap(tester, find.text('خودرو'));
      await tap(tester, find.byTooltip('حذف'));
      await tap(tester, find.widgetWithText(TextButton, 'حذف'));
      expect(await db.select(db.goals).get(), isEmpty);
      expect(find.text('خودرو'), findsNothing);
    });
  });
}
