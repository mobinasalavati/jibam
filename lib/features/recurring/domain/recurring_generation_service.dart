import '../../../core/database/database.dart';
import '../../transactions/data/transaction_repository.dart';
import '../data/recurring_repository.dart';
import 'recurring_schedule.dart';

class RecurringGenerationService {
  RecurringGenerationService(
    this._db,
    this._recurringRepository,
    this._transactionRepository,
  );
  final AppDatabase _db;
  final RecurringRepository _recurringRepository;
  final TransactionRepository _transactionRepository;

  /// For every recurring transaction, inserts a real [TransactionEntry] for
  /// each occurrence due between its `lastGeneratedDate` and [asOf], then
  /// advances `lastGeneratedDate` to the last occurrence generated.
  ///
  /// Each recurring definition's inserts and `lastGeneratedDate` advance are
  /// wrapped in a single database transaction, so a crash or error partway
  /// through can't leave `lastGeneratedDate` stale while its transactions
  /// were already inserted — which would otherwise re-generate (duplicate)
  /// the same transactions on the next run. A failure for one recurring
  /// definition doesn't stop the others from being generated.
  Future<void> generateDueTransactions({DateTime? asOf}) async {
    final now = asOf ?? DateTime.now();
    final recurringList = await _recurringRepository.getAll();

    for (final recurring in recurringList) {
      final occurrences = dueOccurrences(
        lastGeneratedDate: recurring.lastGeneratedDate,
        asOf: now,
        frequency: recurring.frequency,
      );
      if (occurrences.isEmpty) continue;

      try {
        await _db.transaction(() async {
          for (final date in occurrences) {
            await _transactionRepository.add(
              amount: recurring.amount,
              date: date,
              accountId: recurring.accountId,
              categoryId: recurring.categoryId,
              note: recurring.note,
              type: recurring.type,
            );
          }
          await _recurringRepository.updateLastGeneratedDate(
            id: recurring.id,
            lastGeneratedDate: occurrences.last,
          );
        });
      } catch (_) {
        // Isolate failures per recurring definition: one bad row shouldn't
        // block generation for the rest. It will be retried on next launch.
      }
    }
  }
}
