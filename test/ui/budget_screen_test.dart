import 'package:drift/drift.dart' show DatabaseConnection, Value;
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
  DateTime? date,
  bool counts = false,
}) =>
    Goal(
      id: id,
      name: 'خانه',
      targetAmount: target,
      savedAmount: saved,
      targetDate: date ?? DateTime(2027, 3, 1),
      countsInvestments: counts,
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

  testWidgets('home opens the screen', (tester) async {
    await pumpScreen(tester, const HomeScreen());

    await tester.tap(find.text('بودجه و هدف'));
    await tester.pumpAndSettle();

    expect(find.byType(BudgetScreen), findsOneWidget);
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

  testWidgets('a goal shows what to put aside each month', (tester) async {
    await pump(tester, goals: [_goal()]);

    expect(find.text('هر ماه 300,000 تومان'), findsOneWidget);
  });

  testWidgets('completed and overdue goals say so', (tester) async {
    await pump(
      tester,
      goals: [
        _goal(saved: 900000),
        _goal(id: 2, date: DateTime(2026, 1, 1)),
      ],
    );

    expect(find.text('کامل شد'), findsOneWidget);
    expect(find.text('تاریخ گذشته، تاریخ تازه بدهید'), findsOneWidget);
  });

  final explanations =
      <String, (List<TransactionEntry>, List<Goal>, List<String>)>{
        'no complete month': (
          const [],
          const [],
          ['برای پیشنهاد، دست‌کم یک ماه کامل داده لازم است.'],
        ),
        'no income': (
          _history(income: 0),
          const [],
          ['درآمدی ثبت نشده؛ پیشنهادها فقط میانگین خرج شماست.'],
        ),
        'no active goal': (
          _history(),
          const [],
          ['هدف فعالی ندارید؛ پیشنهادها میانگین خرج شماست.'],
        ),
        'reachable': (
          _history(),
          [_goal(target: 300)],
          ['با این سقف‌ها به هدف‌ها می‌رسید.'],
        ),
        'unreachable': (
          _history(),
          [_goal(target: 6000)],
          [
            'با کم کردن حداکثر ۳۰٪ هم هدف تا تاریخ خودش نمی‌رسد.',
            '«خانه» با این وضع در',
          ],
        ),
        'spending above income': (
          _history(income: 100, expense: 500),
          [_goal()],
          [
            'خرج شما از درآمد بیشتر است.',
            'با وضع فعلی تاریخی قابل محاسبه نیست.',
          ],
        ),
      };

  for (final MapEntry(:key, value: (entries, goals, texts))
      in explanations.entries) {
    testWidgets('the suggestion explains: $key', (tester) async {
      await pump(tester, entries: entries, goals: goals);

      for (final text in texts) {
        expect(find.textContaining(text), findsOneWidget);
      }
    });
  }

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
    late int food;

    setUp(() async {
      db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
    });
    tearDown(() => db.close());

    Future<void> seed() async {
      final account = await db
          .into(db.accounts)
          .insert(
            AccountsCompanion.insert(name: 'کیف', type: AccountType.cash),
          );
      food = (await db.select(db.categories).get())
          .firstWhere((c) => c.kind == CategoryKind.expense)
          .id;
      for (final e in _history(income: 0)) {
        await db
            .into(db.transactionEntries)
            .insert(
              TransactionEntriesCompanion.insert(
                amount: e.amount,
                date: e.date,
                accountId: account,
                categoryId: Value(food),
                type: e.type,
              ),
            );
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
    }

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

    testWidgets('accepting the suggestion keeps the fixed flag', (
      tester,
    ) async {
      await seed();
      await pumpReal(tester);

      await tap(tester, find.text('پذیرفتن پیشنهاد'));
      await tap(tester, find.text('ثبت'));

      final budget = (await db.select(db.budgets).get()).single;
      expect(budget.monthlyLimit, 500);
      expect(budget.isFixed, isTrue);
    });

    testWidgets('cancelling the suggestion saves nothing', (tester) async {
      await seed();
      await pumpReal(tester);

      await tap(tester, find.text('پذیرفتن پیشنهاد'));
      await tap(tester, find.text('انصراف'));

      expect((await db.select(db.budgets).get()).single.monthlyLimit, 100);
    });

    testWidgets('a goal can be added, edited and deleted', (tester) async {
      await pumpReal(tester);

      await tap(tester, find.text('هدف تازه'));
      await tester.enterText(find.byType(TextFormField).at(0), 'خودرو');
      await tester.enterText(find.byType(TextFormField).at(1), '۵۰۰۰');
      await tap(tester, find.text('ذخیره'));
      expect(find.text('خودرو'), findsOneWidget);
      expect((await db.select(db.goals).get()).single.savedAmount, 0);

      await tap(tester, find.text('خودرو'));
      await tester.enterText(find.byType(TextFormField).at(2), '1000');
      await tap(tester, find.text('ذخیره'));
      expect((await db.select(db.goals).get()).single.savedAmount, 1000);

      await tap(tester, find.text('خودرو'));
      await tap(tester, find.byTooltip('حذف'));
      await tap(tester, find.widgetWithText(TextButton, 'حذف'));
      expect(await db.select(db.goals).get(), isEmpty);
      expect(find.text('خودرو'), findsNothing);
    });
  });
}
