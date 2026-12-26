import 'package:drift/drift.dart';

import '../../../core/database/database.dart';

class GoalRepository {
  GoalRepository(this._db);
  final AppDatabase _db;

  /// Nearest target date first.
  Stream<List<Goal>> watchAll() => (_db.select(
    _db.goals,
  )..orderBy([(g) => OrderingTerm.asc(g.targetDate)])).watch();

  Future<List<Goal>> getAll() => _db.select(_db.goals).get();

  Future<int> add({
    required String name,
    required int targetAmount,
    required int savedAmount,
    required DateTime targetDate,
  }) async {
    _check(targetAmount, savedAmount);
    return _db
        .into(_db.goals)
        .insert(
          GoalsCompanion.insert(
            name: name,
            targetAmount: targetAmount,
            savedAmount: Value(savedAmount),
            targetDate: targetDate,
          ),
        );
  }

  Future<void> update(Goal goal) async {
    _check(goal.targetAmount, goal.savedAmount);
    await _db.update(_db.goals).replace(goal);
  }

  Future<void> delete(int id) =>
      (_db.delete(_db.goals)..where((g) => g.id.equals(id))).go();

  void _check(int target, int saved) {
    if (target <= 0) throw ArgumentError.value(target, 'targetAmount');
    if (saved < 0) throw ArgumentError.value(saved, 'savedAmount');
  }
}
