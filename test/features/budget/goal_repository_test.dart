import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/budget/data/goal_repository.dart';
import 'package:financial_management/features/budget/data/saving_repository.dart';
import 'package:financial_management/features/transactions/data/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late GoalRepository goals;
  late TransactionRepository transactions;
  late int account;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    goals = GoalRepository(db);
    transactions = TransactionRepository(db);
    account = await db
        .into(db.accounts)
        .insert(AccountsCompanion.insert(name: 'a', type: AccountType.cash));
  });
  tearDown(() => db.close());

  Future<int> spend(int goal, {TransactionType type = TransactionType.expense}) =>
      transactions.add(
        amount: 100,
        date: DateTime(2026, 12),
        accountId: account,
        type: type,
        goalId: goal,
      );

  test('a goal is bought, its sale settled and it can come back', () async {
    final id = await goals.add(name: 'car', targetAmount: 100);
    await goals.markDone(id, date: DateTime(2026, 12, 2), salePending: true);
    var goal = (await goals.getAll()).single;
    expect((goal.doneAt, goal.salePending), (DateTime(2026, 12, 2), true));
    await goals.settleSale(id);
    expect((await goals.getAll()).single.salePending, isFalse);
    await goals.markDone(id, date: DateTime(2026, 12, 2), salePending: true);
    await goals.reopen(id);
    goal = (await goals.getAll()).single;
    expect((goal.doneAt, goal.salePending), (null, false));
  });

  test('two goals may count the investments', () async {
    await goals.add(name: 'a', targetAmount: 100);
    await goals.add(name: 'b', targetAmount: 100);
    expect(
      [for (final g in await goals.getAll()) g.countsInvestments],
      [true, true],
    );
  });

  test('deleting a goal keeps its expense', () async {
    final id = await goals.add(name: 'car', targetAmount: 100);
    await spend(id);
    await goals.delete(id);
    expect((await transactions.getAll()).single.goalId, isNull);
  });

  test('only an expense stays linked', () async {
    final id = await goals.add(name: 'car', targetAmount: 100);
    await spend(id, type: TransactionType.income);
    expect((await transactions.getAll()).single.goalId, isNull);
    await db.delete(db.transactionEntries).go();
    await spend(id);
    final entry = (await transactions.getAll()).single;
    await transactions.update(entry.copyWith(amount: 120));
    expect((await transactions.getAll()).single.goalId, id);
    await transactions.update(entry.copyWith(type: TransactionType.income));
    expect((await transactions.getAll()).single.goalId, isNull);
  });

  test('the written saving replaces the worked out one', () async {
    final saving = SavingRepository(db);
    await db
        .into(db.investments)
        .insert(
          InvestmentsCompanion.insert(
            amount: 600,
            date: DateTime(2026, 12, 10),
            kind: InvestmentKind.goldMelted,
            quantity: const Value(100),
          ),
        );
    final today = DateTime(2026, 12, 26);
    expect(await saving.getEffective(today), 600);
    await saving.setManual(50);
    expect(await saving.getEffective(today), 50);
    await saving.setManual(null);
    expect(await saving.getEffective(today), 600);
    await expectLater(saving.setManual(0), throwsArgumentError);
  });
}
