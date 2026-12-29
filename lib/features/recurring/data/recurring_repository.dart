import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../../transactions/data/transaction_repository.dart';
import '../domain/recurring_schedule.dart';

class RecurringRepository {
  RecurringRepository(this._db);
  final AppDatabase _db;

  Stream<List<RecurringTransaction>> watchAll() =>
      _db.select(_db.recurringTransactions).watch();

  Future<List<RecurringTransaction>> getAll() =>
      _db.select(_db.recurringTransactions).get();

  Future<RecurringTransaction?> getById(int id) => (_db.select(
    _db.recurringTransactions,
  )..where((r) => r.id.equals(id))).getSingleOrNull();

  Future<int> add({
    required int amount,
    required int accountId,
    int? categoryId,
    String note = '',
    required TransactionType type,
    required RecurrenceFrequency frequency,
    required DateTime startDate,
    bool startIsDue = false,
  }) {
    return _db
        .into(_db.recurringTransactions)
        .insert(
          RecurringTransactionsCompanion.insert(
            amount: amount,
            accountId: accountId,
            categoryId: Value(categoryId),
            note: Value(note),
            type: type,
            frequency: frequency,
            startDate: startDate,
            // The day before, so that nothing is generated yet.
            lastGeneratedDate: startIsDue ? _dayBefore(startDate) : startDate,
            startIsDue: Value(startIsDue),
          ),
        );
  }

  /// Changes what is to come: costs already due are first kept as they were.
  Future<void> update(RecurringTransaction recurring, {DateTime? now}) =>
      _db.transaction(() async {
        final old = await getById(recurring.id);
        var next = recurring;
        if (old != null && old.type == TransactionType.expense) {
          await materialize(old, asOf: now ?? DateTime.now());
          final kept = (await getById(recurring.id))!;
          final started = (await _duesOf(recurring.id)).isNotEmpty;
          next = recurring.copyWith(
            lastGeneratedDate: recurring.startIsDue && !started
                ? _dayBefore(recurring.startDate)
                : kept.lastGeneratedDate,
          );
        }
        await _db.update(_db.recurringTransactions).replace(next);
      });

  Stream<List<RecurringDue>> watchDues() =>
      _db.select(_db.recurringDues).watch();

  Future<List<RecurringDue>> _duesOf(int ruleId) => (_db.select(
    _db.recurringDues,
  )..where((d) => d.recurringId.equals(ruleId))).get();

  /// Keeps each cost that has come due by [asOf] as a row of its own.
  Future<void> materialize(
    RecurringTransaction rule, {
    required DateTime asOf,
  }) => _db.transaction(() async {
    final current = await getById(rule.id);
    if (current == null) return;
    final taken = [for (final d in await _duesOf(rule.id)) dayOfKey(d.day)];
    final days = scheduleDays(current, taken, until: asOf);
    if (days.isEmpty) return;
    for (final day in days) {
      await _dueFor(current, day);
    }
    await updateLastGeneratedDate(id: rule.id, lastGeneratedDate: days.last);
  });

  Future<RecurringDue> _dueFor(
    RecurringTransaction rule,
    DateTime day,
  ) async {
    Future<RecurringDue?> find() =>
        (_db.select(_db.recurringDues)..where(
              (d) => d.recurringId.equals(rule.id) & d.day.equals(dayKey(day)),
            ))
            .getSingleOrNull();
    final kept = await find();
    if (kept != null) return kept;
    await _db
        .into(_db.recurringDues)
        .insert(
          RecurringDuesCompanion.insert(
            recurringId: rule.id,
            day: dayKey(day),
            amount: rule.amount,
          ),
        );
    return (await find())!;
  }

  Future<bool> _isPaid(int dueId) async =>
      (await (_db.select(_db.transactionEntries)
                ..where((t) => t.dueId.equals(dueId)))
              .get())
          .isNotEmpty;

  /// Records the expense of the cost due on [day]; false if it was already
  /// paid or set aside.
  Future<bool> pay(
    int ruleId,
    DateTime day, {
    int? amount,
    required DateTime date,
  }) => _db.transaction(() async {
    final rule = await getById(ruleId);
    if (rule == null) return false;
    final due = await _dueFor(rule, day);
    if (due.skipped || await _isPaid(due.id)) return false;
    await _db
        .into(_db.transactionEntries)
        .insert(
          TransactionEntriesCompanion.insert(
            amount: amount ?? due.amount,
            date: date,
            accountId: rule.accountId,
            categoryId: Value(rule.categoryId),
            note: Value(rule.note),
            type: TransactionType.expense,
            dueId: Value(due.id),
          ),
        );
    return true;
  });

  /// Sets the cost due on [day] aside without recording it.
  Future<void> skip(int ruleId, DateTime day) => _db.transaction(() async {
    final rule = await getById(ruleId);
    if (rule == null) return;
    final due = await _dueFor(rule, day);
    if (await _isPaid(due.id)) return;
    await (_db.update(_db.recurringDues)..where((d) => d.id.equals(due.id)))
        .write(const RecurringDuesCompanion(skipped: Value(true)));
  });

  /// Takes back the payments of the costs due on [days].
  Future<void> unpay(int ruleId, List<DateTime> days, {DateTime? now}) =>
      _undo(ruleId, days, now, (due) async {
        final paid = await (_db.select(
          _db.transactionEntries,
        )..where((t) => t.dueId.equals(due.id))).get();
        for (final entry in paid) {
          await TransactionRepository(_db).delete(entry.id);
        }
        return paid.isNotEmpty;
      });

  /// Brings back the costs due on [days] that were set aside.
  Future<void> unskip(int ruleId, List<DateTime> days, {DateTime? now}) =>
      _undo(ruleId, days, now, (due) async {
        if (!due.skipped) return false;
        await (_db.update(_db.recurringDues)
              ..where((d) => d.id.equals(due.id)))
            .write(const RecurringDuesCompanion(skipped: Value(false)));
        return true;
      });

  /// A cost still to come loses its row, so that the rule computes it again.
  Future<void> _undo(
    int ruleId,
    List<DateTime> days,
    DateTime? now,
    Future<bool> Function(RecurringDue due) take,
  ) => _db.transaction(() async {
    final keys = {for (final day in days) dayKey(day)};
    final today = dayKey(now ?? DateTime.now());
    for (final due in await _duesOf(ruleId)) {
      if (!keys.contains(due.day) || !await take(due)) continue;
      if (due.day > today) {
        await (_db.delete(
          _db.recurringDues,
        )..where((d) => d.id.equals(due.id))).go();
      }
    }
  });

  Future<List<UnpaidDue>> getUnpaid({required DateTime until}) async {
    final paid = await (_db.select(
      _db.transactionEntries,
    )..where((t) => t.dueId.isNotNull())).get();
    return unpaidDues(
      rules: await getAll(),
      dues: await _db.select(_db.recurringDues).get(),
      paidDueIds: {for (final t in paid) t.dueId!},
      until: until,
    );
  }

  Future<void> updateLastGeneratedDate({
    required int id,
    required DateTime lastGeneratedDate,
  }) {
    return (_db.update(
      _db.recurringTransactions,
    )..where((r) => r.id.equals(id))).write(
      RecurringTransactionsCompanion(
        lastGeneratedDate: Value(lastGeneratedDate),
      ),
    );
  }

  /// What was paid stays, no longer tied to the rule.
  Future<void> delete(int id) => _db.transaction(() async {
    final ids = [for (final d in await _duesOf(id)) d.id];
    await (_db.update(_db.transactionEntries)
          ..where((t) => t.dueId.isIn(ids)))
        .write(const TransactionEntriesCompanion(dueId: Value(null)));
    await (_db.delete(
      _db.recurringDues,
    )..where((d) => d.recurringId.equals(id))).go();
    await (_db.delete(
      _db.recurringTransactions,
    )..where((r) => r.id.equals(id))).go();
  });

  static DateTime _dayBefore(DateTime date) =>
      DateTime(date.year, date.month, date.day - 1);
}
