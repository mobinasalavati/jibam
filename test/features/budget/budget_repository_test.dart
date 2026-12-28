import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/budget/data/budget_repository.dart';
import 'package:financial_management/features/budget/data/goal_repository.dart';
import 'package:financial_management/features/categories/data/category_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late BudgetRepository budgets;
  late GoalRepository goals;
  late CategoryRepository categories;
  late int food;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    budgets = BudgetRepository(db);
    goals = GoalRepository(db);
    categories = CategoryRepository(db);
    food = await categories.add(
      name: 'غذا',
      icon: 'food',
      kind: CategoryKind.expense,
    );
  });
  tearDown(() => db.close());

  Future<List<Budget>> rows() => db.select(db.budgets).get();

  test('only one goal counts the investments', () async {
    final date = DateTime(2027, 1, 1);
    Future<List<bool>> flags() async => [
      for (final g in await (db.select(
        db.goals,
      )..orderBy([(g) => OrderingTerm.asc(g.id)])).get())
        g.countsInvestments,
    ];
    await goals.add(
      name: 'خانه',
      targetAmount: 100,
      savedAmount: 0,
      targetDate: date,
      countsInvestments: true,
    );
    await goals.add(
      name: 'سفر',
      targetAmount: 100,
      savedAmount: 0,
      targetDate: date,
      countsInvestments: true,
    );
    expect(await flags(), [false, true]);

    final first = (await goals.getAll()).firstWhere((g) => g.name == 'خانه');
    await goals.update(first.copyWith(countsInvestments: true));
    expect(await flags(), [true, false]);
  });

  test('save upserts one row per category', () async {
    await budgets.save(food, monthlyLimit: 100, isFixed: false);
    await budgets.save(food, monthlyLimit: 200, isFixed: true);

    expect((await rows()).single.monthlyLimit, 200);
    expect((await rows()).single.isFixed, isTrue);
  });

  test('null limit and not fixed removes the row', () async {
    await budgets.save(food, monthlyLimit: 100, isFixed: false);
    await budgets.save(food, monthlyLimit: null, isFixed: false);

    expect(await rows(), isEmpty);
  });

  test('null limit but fixed keeps it', () async {
    await budgets.save(food, monthlyLimit: null, isFixed: true);

    expect((await rows()).single.monthlyLimit, isNull);
  });

  test('zero limit throws', () {
    expect(
      () => budgets.save(food, monthlyLimit: 0, isFixed: false),
      throwsArgumentError,
    );
  });

  test('goal rejects zero target and negative saved', () {
    Future<void> add(int target, int saved) => goals.add(
      name: 'خانه',
      targetAmount: target,
      savedAmount: saved,
      targetDate: DateTime(2027),
    );
    expect(() => add(0, 0), throwsArgumentError);
    expect(() => add(10, -1), throwsArgumentError);
  });

  test('goals are listed by date and can be changed and removed', () async {
    for (final year in [2029, 2027]) {
      await goals.add(
        name: '$year',
        targetAmount: 10,
        savedAmount: 0,
        targetDate: DateTime(year),
      );
    }
    final listed = await goals.watchAll().first;
    expect([for (final g in listed) g.name], ['2027', '2029']);

    await goals.update(listed.first.copyWith(savedAmount: 5));
    await goals.delete(listed.last.id);

    expect((await goals.watchAll().first).single.savedAmount, 5);
  });

  test('deleting an unused category removes its budget', () async {
    await budgets.save(food, monthlyLimit: 100, isFixed: false);
    await categories.delete(food);

    expect(await rows(), isEmpty);
  });

  test('a category with transactions keeps its budget', () async {
    await budgets.save(food, monthlyLimit: 100, isFixed: false);
    final account = await db
        .into(db.accounts)
        .insert(
          AccountsCompanion.insert(name: 'نقد', type: AccountType.cash),
        );
    await db
        .into(db.transactionEntries)
        .insert(
          TransactionEntriesCompanion.insert(
            amount: 1,
            date: DateTime(2026),
            accountId: account,
            categoryId: Value(food),
            type: TransactionType.expense,
          ),
        );

    await expectLater(categories.delete(food), throwsStateError);
    expect(await rows(), hasLength(1));
  });

  test('renaming a category keeps its budget', () async {
    await budgets.save(food, monthlyLimit: 100, isFixed: false);
    await categories.update(id: food, name: 'خوراک', icon: 'food');

    expect((await rows()).single.categoryId, food);
  });
}
