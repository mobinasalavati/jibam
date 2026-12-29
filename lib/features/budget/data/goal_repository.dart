import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../../debts/data/debt_check.dart';
import '../../investments/data/price_repository.dart';
import '../../investments/domain/holdings.dart';
import '../../investments/domain/valuation.dart';
import '../domain/goal_math.dart';

class GoalRepository {
  GoalRepository(this._db);
  final AppDatabase _db;

  Stream<List<Goal>> watchAll() =>
      (_db.select(_db.goals)..orderBy([(g) => OrderingTerm.asc(g.id)])).watch();

  Future<List<Goal>> getAll() => _db.select(_db.goals).get();

  /// [getAll] with the investments added to the goals that count them.
  Future<List<Goal>> getCounted() async {
    final goals = await getAll();
    if (!goals.any((g) => g.countsInvestments)) return goals;
    final portfolio = portfolioAsOf(
      await _db.select(_db.investments).get(),
      await _db.select(_db.investmentSales).get(),
      topUps: await _db.select(_db.investmentTopUps).get(),
      gifts: await _db.select(_db.gifts).get(),
    );
    final value = valueOf(
      portfolio,
      await PriceRepository(_db).getAll(),
      now: DateTime.now(),
    );
    return withInvestments(goals, goalMoney(value, await loadDebtStates(_db)));
  }

  Future<int> add({
    required String name,
    required int targetAmount,
    int savedAmount = 0,
    DateTime? targetDate,
    bool countsInvestments = true,
    bool isBig = true,
    int stars = 1,
  }) async {
    _check(targetAmount, savedAmount);
    return _db
        .into(_db.goals)
        .insert(
          GoalsCompanion.insert(
            name: name,
            targetAmount: targetAmount,
            savedAmount: Value(savedAmount),
            // The column is kept from when goals had a date; nothing reads it.
            targetDate: targetDate ?? DateTime.now(),
            countsInvestments: Value(countsInvestments),
            isBig: Value(isBig),
            stars: Value(stars),
          ),
        );
  }

  Future<void> update(Goal goal) async {
    _check(goal.targetAmount, goal.savedAmount);
    await _db.update(_db.goals).replace(goal);
  }

  Future<void> markDone(
    int id, {
    required DateTime date,
    required bool salePending,
  }) => _write(
    id,
    GoalsCompanion(doneAt: Value(date), salePending: Value(salePending)),
  );

  Future<void> settleSale(int id) =>
      _write(id, const GoalsCompanion(salePending: Value(false)));

  /// A sale or an expense recorded for it stays.
  Future<void> reopen(int id) => _write(
    id,
    const GoalsCompanion(doneAt: Value(null), salePending: Value(false)),
  );

  Future<void> _write(int id, GoalsCompanion changes) =>
      (_db.update(_db.goals)..where((g) => g.id.equals(id))).write(changes);

  /// The expense that bought it stays, no longer linked.
  Future<void> delete(int id) => _db.transaction(() async {
    await (_db.update(_db.transactionEntries)
          ..where((t) => t.goalId.equals(id)))
        .write(const TransactionEntriesCompanion(goalId: Value(null)));
    await (_db.delete(_db.goals)..where((g) => g.id.equals(id))).go();
  });

  void _check(int target, int saved) {
    if (target <= 0) throw ArgumentError.value(target, 'targetAmount');
    if (saved < 0) throw ArgumentError.value(saved, 'savedAmount');
  }
}
