import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../../debts/data/debt_check.dart';
import '../domain/goal_math.dart';

class GoalRepository {
  GoalRepository(this._db);
  final AppDatabase _db;

  /// Nearest target date first.
  Stream<List<Goal>> watchAll() => (_db.select(
    _db.goals,
  )..orderBy([(g) => OrderingTerm.asc(g.targetDate)])).watch();

  Future<List<Goal>> getAll() => _db.select(_db.goals).get();

  /// [getAll] with the investments added to the goal that counts them.
  Future<List<Goal>> getCounted() async {
    final goals = await getAll();
    if (!goals.any((g) => g.countsInvestments)) return goals;
    return withInvestments(
      goals,
      investedMoney(
        await _db.select(_db.investments).get(),
        await _db.select(_db.investmentSales).get(),
        await loadDebtStates(_db),
        topUps: await _db.select(_db.investmentTopUps).get(),
        gifts: await _db.select(_db.gifts).get(),
      ),
    );
  }

  Future<int> add({
    required String name,
    required int targetAmount,
    required int savedAmount,
    required DateTime targetDate,
    bool countsInvestments = false,
  }) async {
    _check(targetAmount, savedAmount);
    return _db.transaction(() async {
      if (countsInvestments) await _clearCounting();
      return _db
          .into(_db.goals)
          .insert(
            GoalsCompanion.insert(
              name: name,
              targetAmount: targetAmount,
              savedAmount: Value(savedAmount),
              targetDate: targetDate,
              countsInvestments: Value(countsInvestments),
            ),
          );
    });
  }

  Future<void> update(Goal goal) async {
    _check(goal.targetAmount, goal.savedAmount);
    await _db.transaction(() async {
      if (goal.countsInvestments) await _clearCounting();
      await _db.update(_db.goals).replace(goal);
    });
  }

  /// The same money must not count towards two goals.
  Future<void> _clearCounting() => _db
      .update(_db.goals)
      .write(const GoalsCompanion(countsInvestments: Value(false)));

  Future<void> delete(int id) =>
      (_db.delete(_db.goals)..where((g) => g.id.equals(id))).go();

  void _check(int target, int saved) {
    if (target <= 0) throw ArgumentError.value(target, 'targetAmount');
    if (saved < 0) throw ArgumentError.value(saved, 'savedAmount');
  }
}
