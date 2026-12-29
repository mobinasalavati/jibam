import 'package:drift/drift.dart' show Value;

import '../../../core/database/database.dart';
import '../../../core/database/latin_digits.dart';
import '../../../core/database/gold_migration.dart';
import '../domain/backup_codec.dart';

class BackupRepository {
  BackupRepository(this._db);
  final AppDatabase _db;

  /// Reads every table in one transaction, so the file is consistent.
  Future<BackupData> read() {
    return _db.transaction(
      () async => BackupData(
        accounts: await _db.select(_db.accounts).get(),
        categories: await _db.select(_db.categories).get(),
        transactions: await _db.select(_db.transactionEntries).get(),
        recurring: await _db.select(_db.recurringTransactions).get(),
        recurringDues: await _db.select(_db.recurringDues).get(),
        budgets: await _db.select(_db.budgets).get(),
        goals: await _db.select(_db.goals).get(),
        prices: await _db.select(_db.itemPrices).get(),
        monthlySaving:
            (await _db.select(_db.savingPlans).getSingleOrNull())?.monthly,
        investments: await _db.select(_db.investments).get(),
        sales: await _db.select(_db.investmentSales).get(),
        investmentTopUps: await _db.select(_db.investmentTopUps).get(),
        gifts: await _db.select(_db.gifts).get(),
        creditServices: await _db.select(_db.creditServices).get(),
        debts: await _db.select(_db.debts).get(),
        investmentPayments: await _db.select(_db.investmentPayments).get(),
        claims: await _db.select(_db.claims).get(),
        claimPayments: await _db.select(_db.claimPayments).get(),
        outings: await _db.select(_db.outings).get(),
        outingPeople: await _db.select(_db.outingPeople).get(),
        outingCosts: await _db.select(_db.outingCosts).get(),
        outingShares: await _db.select(_db.outingShares).get(),
      ),
    );
  }

  /// Replaces everything, including the seeded categories. Children are
  /// deleted first and parents inserted first, because foreign keys are on.
  Future<void> replaceAll(BackupData data) {
    return _db.transaction(() async {
      await _db.delete(_db.claimPayments).go();
      await _db.delete(_db.claims).go();
      await _db.delete(_db.transactionEntries).go();
      await _db.delete(_db.gifts).go();
      await _db.delete(_db.outingShares).go();
      await _db.delete(_db.outingCosts).go();
      await _db.delete(_db.outingPeople).go();
      await _db.delete(_db.outings).go();
      await _db.delete(_db.investmentPayments).go();
      await _db.delete(_db.debts).go();
      await _db.delete(_db.creditServices).go();
      await _db.delete(_db.recurringDues).go();
      await _db.delete(_db.recurringTransactions).go();
      await _db.delete(_db.budgets).go();
      await _db.delete(_db.goals).go();
      await _db.delete(_db.itemPrices).go();
      await _db.delete(_db.savingPlans).go();
      await _db.delete(_db.categories).go();
      await _db.delete(_db.accounts).go();
      await _db.delete(_db.investmentTopUps).go();
      await _db.delete(_db.investments).go();
      await _db.delete(_db.investmentSales).go();

      await _db.batch((batch) {
        batch.insertAll(_db.accounts, data.accounts);
        // Before the transactions, which may point at them.
        batch.insertAll(_db.goals, data.goals);
        batch.insertAll(_db.itemPrices, data.prices);
        final saving = data.monthlySaving;
        if (saving != null) {
          batch.insert(
            _db.savingPlans,
            SavingPlansCompanion.insert(id: const Value(1), monthly: saving),
          );
        }
        batch.insertAll(_db.gifts, data.gifts);
        batch.insertAll(_db.categories, data.categories);
        batch.insertAll(_db.outings, data.outings);
        batch.insertAll(_db.outingPeople, data.outingPeople);
        batch.insertAll(_db.outingCosts, data.outingCosts);
        batch.insertAll(_db.outingShares, data.outingShares);
        batch.insertAll(_db.recurringTransactions, data.recurring);
        batch.insertAll(_db.recurringDues, data.recurringDues);
        // Rows with an entry time go in as companions, so that one without it
        // is not stamped with the time of the restore.
        batch.insertAll(_db.investments, [
          for (final r in data.investments) r.toCompanion(false),
        ]);
        batch.insertAll(_db.investmentTopUps, [
          for (final r in data.investmentTopUps) r.toCompanion(false),
        ]);
        batch.insertAll(_db.creditServices, data.creditServices);
        batch.insertAll(_db.debts, data.debts);
        batch.insertAll(_db.investmentPayments, [
          for (final r in data.investmentPayments) r.toCompanion(false),
        ]);
        batch.insertAll(_db.transactionEntries, [
          for (final r in data.transactions) r.toCompanion(false),
        ]);
        batch.insertAll(_db.budgets, data.budgets);
        batch.insertAll(_db.investmentSales, [
          for (final r in data.sales) r.toCompanion(false),
        ]);
        batch.insertAll(_db.claims, data.claims);
        batch.insertAll(_db.claimPayments, data.claimPayments);
      });
      // Files from before investments recorded gold as an expense.
      if (data.version < 3) await moveGoldToInvestments(_db);
      await latinizeStoredDigits(_db);
    });
  }
}
