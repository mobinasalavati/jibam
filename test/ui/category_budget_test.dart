import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/database_provider.dart';
import 'package:financial_management/features/budget/presentation/providers/budget_provider.dart';
import 'package:financial_management/features/categories/presentation/category_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _limit = 'سقف ماهانه (تومان) — اختیاری';
const _fixed = 'مبلغ ثابت (مثل اجاره)';

void main() {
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

  Future<Category> expense() async => (await db.select(db.categories).get())
      .firstWhere((c) => c.kind == CategoryKind.expense);

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    bool budgetsNeverLoad = false,
  }) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProviderOverride(db),
          if (budgetsNeverLoad)
            budgetsProvider.overrideWith((ref) => const Stream.empty()),
        ],
        child: MaterialApp(home: screen),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.ensureVisible(find.text('ذخیره'));
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();
  }

  Finder limitField() => find.widgetWithText(TextFormField, _limit);

  testWidgets('an income category has no limit', (tester) async {
    await pump(tester, const CategoryFormScreen(kind: CategoryKind.income));

    expect(find.text(_limit), findsNothing);
    expect(find.text(_fixed), findsNothing);
  });

  testWidgets('a new category is saved with its limit', (tester) async {
    await pump(tester, const CategoryFormScreen(kind: CategoryKind.expense));
    await tester.enterText(find.byType(TextFormField).first, 'سفر');
    await tester.enterText(limitField(), '۵۰۰۰');
    await tester.tap(find.text(_fixed));
    await save(tester);

    final category = (await db.select(db.categories).get()).firstWhere(
      (c) => c.name == 'سفر',
    );
    final budget = (await db.select(db.budgets).get()).single;
    expect(budget.categoryId, category.id);
    expect(budget.monthlyLimit, 5000);
    expect(budget.isFixed, isTrue);
  });

  testWidgets('zero is refused', (tester) async {
    await pump(tester, const CategoryFormScreen(kind: CategoryKind.expense));
    await tester.enterText(find.byType(TextFormField).first, 'سفر');
    await tester.enterText(limitField(), '0');
    await save(tester);

    expect(find.text('مبلغ باید بزرگتر از صفر باشد'), findsOneWidget);
  });

  testWidgets('the saved limit is shown and clearing it removes it', (
    tester,
  ) async {
    final category = await expense();
    await db
        .into(db.budgets)
        .insert(
          BudgetsCompanion.insert(
            categoryId: Value(category.id),
            monthlyLimit: const Value(700),
          ),
        );
    await pump(
      tester,
      CategoryFormScreen(kind: CategoryKind.expense, category: category),
    );
    expect(find.text('700'), findsOneWidget);

    await tester.enterText(limitField(), '');
    await save(tester);

    expect(await db.select(db.budgets).get(), isEmpty);
  });

  testWidgets('a limit that has not loaded is left alone', (tester) async {
    final category = await expense();
    await db
        .into(db.budgets)
        .insert(
          BudgetsCompanion.insert(
            categoryId: Value(category.id),
            monthlyLimit: const Value(700),
          ),
        );
    await pump(
      tester,
      CategoryFormScreen(kind: CategoryKind.expense, category: category),
      budgetsNeverLoad: true,
    );
    await save(tester);

    expect((await db.select(db.budgets).get()).single.monthlyLimit, 700);
  });
}
