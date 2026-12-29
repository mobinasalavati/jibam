import 'package:drift/drift.dart';

import '../utils/fold_name.dart';
import 'database.dart';
import 'history_account.dart';

/// The key of the notice about a removed recurring gold rule.
const goldRuleNotice = 'gold-rule-removed';

/// The expense category that gold used to be recorded in. A default category
/// cannot be deleted, so one with the gold icon may have been renamed for
/// something else; its name has to still speak of gold.
bool isGoldCategory(Category c) {
  if (c.kind != CategoryKind.expense) return false;
  if (isGoldName(c.name)) return true;
  final name = foldName(c.name);
  return c.isDefault &&
      c.icon == 'gold' &&
      (name.contains('طلا') || name.contains('زیور'));
}

bool isGoldName(String name) => foldName(name) == foldName('طلا و زیورآلات');

/// What an entry of the old gold category most likely was.
({InvestmentKind kind, CoinType? coinType}) goldKindFromNote(String note) {
  final folded = foldName(note);
  if (folded.contains('پارسیان')) {
    return (kind: InvestmentKind.coin, coinType: CoinType.parsian);
  }
  if (folded.contains('سکه')) {
    return (kind: InvestmentKind.coin, coinType: null);
  }
  if (folded.contains('آبشده')) {
    return (kind: InvestmentKind.goldMelted, coinType: null);
  }
  return (kind: InvestmentKind.goldJewelry, coinType: null);
}

/// Turns every expense of a gold category into an investment, all or nothing.
/// Running it again changes nothing.
Future<void> moveGoldToInvestments(AppDatabase db) => db.transaction(() async {
  final gold = (await db.select(db.categories).get()).where(isGoldCategory);
  for (final category in gold) {
    final expenses = db.select(db.transactionEntries)
      ..where(
        (t) =>
            t.categoryId.equals(category.id) &
            t.type.equalsValue(TransactionType.expense),
      )
      ..orderBy([(t) => OrderingTerm(expression: t.id)]);
    final moved = <int, int>{};
    for (final entry in await expenses.get()) {
      final guess = goldKindFromNote(entry.note);
      await db
          .into(db.investments)
          .insert(
            InvestmentsCompanion.insert(
              amount: entry.amount,
              date: entry.date,
              kind: guess.kind,
              coinType: Value(guess.coinType),
              note: Value(entry.note),
              enteredAt: Value(entry.enteredAt),
            ),
          );
      await (db.delete(
        db.transactionEntries,
      )..where((t) => t.id.equals(entry.id))).go();
      moved[entry.accountId] = (moved[entry.accountId] ?? 0) + entry.amount;
    }

    // The history account's opening balance offset these entries.
    for (final account in await (db.select(
      db.accounts,
    )..where((a) => a.name.equals(historyAccountName))).get()) {
      final amount = moved[account.id];
      if (amount == null) continue;
      await (db.update(
        db.accounts,
      )..where((a) => a.id.equals(account.id))).write(
        AccountsCompanion(
          openingBalance: Value(account.openingBalance - amount),
        ),
      );
    }

    final rules = await (db.delete(
      db.recurringTransactions,
    )..where((r) => r.categoryId.equals(category.id))).go();
    if (rules > 0) {
      await db
          .into(db.notices)
          .insert(
            NoticesCompanion.insert(key: goldRuleNotice),
            mode: InsertMode.insertOrIgnore,
          );
    }
    await (db.delete(
      db.budgets,
    )..where((b) => b.categoryId.equals(category.id))).go();

    final used =
        await (db.select(db.transactionEntries)
              ..where((t) => t.categoryId.equals(category.id))
              ..limit(1))
            .get();
    if (used.isEmpty) {
      await (db.delete(
        db.categories,
      )..where((c) => c.id.equals(category.id))).go();
    }
  }
});
