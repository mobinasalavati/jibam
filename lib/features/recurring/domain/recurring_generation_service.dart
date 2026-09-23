import 'package:drift/drift.dart' as drift;

import '../../../core/database/database.dart';
import 'recurring_schedule.dart';

class RecurringGenerationService {
  RecurringGenerationService(this._db);
  final AppDatabase _db;

  /// For every recurring transaction, inserts a real [TransactionEntry] for
  /// each occurrence due between its `lastGeneratedDate` and [asOf], then
  /// advances `lastGeneratedDate` to the last occurrence generated.
  Future<void> generateDueTransactions({DateTime? asOf}) async {
    final now = asOf ?? DateTime.now();
    final recurringList = await _db.select(_db.recurringTransactions).get();

    for (final recurring in recurringList) {
      final occurrences = dueOccurrences(
        lastGeneratedDate: recurring.lastGeneratedDate,
        asOf: now,
        frequency: recurring.frequency,
      );
      if (occurrences.isEmpty) continue;

      for (final date in occurrences) {
        await _db
            .into(_db.transactionEntries)
            .insert(
              TransactionEntriesCompanion.insert(
                amount: recurring.amount,
                date: date,
                accountId: recurring.accountId,
                categoryId: drift.Value(recurring.categoryId),
                note: drift.Value(recurring.note),
                type: recurring.type,
              ),
            );
      }

      await (_db.update(
        _db.recurringTransactions,
      )..where((r) => r.id.equals(recurring.id))).write(
        RecurringTransactionsCompanion(
          lastGeneratedDate: drift.Value(occurrences.last),
        ),
      );
    }
  }
}
