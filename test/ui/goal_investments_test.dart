import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/budget/presentation/budget_screen.dart';
import 'package:financial_management/features/budget/presentation/goal_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

void main() {
  final bought = Investment(
    id: 1,
    amount: 300000,
    date: DateTime(2026, 10, 1),
    kind: InvestmentKind.goldMelted,
    name: '',
    note: '',
  );

  testWidgets('a chosen goal shows the investments, and keeps its own sum', (
    tester,
  ) async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await db
        .into(db.goals)
        .insert(
          GoalsCompanion.insert(
            name: 'خانه',
            targetAmount: 900000,
            savedAmount: const Value(100000),
            targetDate: DateTime(2027, 3, 1),
            countsInvestments: const Value(true),
          ),
        );
    final goals = await db.select(db.goals).get();

    await pumpScreen(
      tester,
      const BudgetScreen(),
      db: db,
      goals: goals,
      investments: [bought],
      size: const Size(360, 1600),
    );
    expect(find.text('400,000 تومان از 900,000 تومان'), findsOneWidget);
    expect(find.text('سرمایه هم حساب شده'), findsOneWidget);

    // The form holds what the user typed, not the total.
    await tester.tap(find.text('خانه'));
    await tester.pumpAndSettle();
    expect(find.text('100,000'), findsOneWidget);
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    final saved = (await db.select(db.goals).get()).single;
    expect(saved.savedAmount, 100000);
    expect(saved.countsInvestments, isTrue);
  });

  testWidgets('the switch is saved with a new goal', (tester) async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await pumpScreen(tester, const GoalFormScreen(), db: db);

    await tester.enterText(find.byType(TextFormField).at(0), 'سفر');
    await tester.enterText(find.byType(TextFormField).at(1), '5000');
    await tester.tap(find.text('سرمایه‌ام هم حساب شود'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    expect((await db.select(db.goals).get()).single.countsInvestments, isTrue);
  });
}
