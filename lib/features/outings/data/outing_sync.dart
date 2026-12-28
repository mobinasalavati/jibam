import 'dart:math';

import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../../accounts/data/account_repository.dart';
import '../domain/outing_math.dart';

/// Brings my expense and my claims in step with an outing, changing the rows
/// it made in place. The caller holds the database transaction.
Future<void> syncOuting(AppDatabase db, int outingId) async {
  final outing = await (db.select(
    db.outings,
  )..where((o) => o.id.equals(outingId))).getSingle();
  final people =
      await (db.select(db.outingPeople)
            ..where((p) => p.outingId.equals(outingId))
            ..orderBy([(p) => OrderingTerm.asc(p.id)]))
          .get();
  final costRows =
      await (db.select(db.outingCosts)
            ..where((c) => c.outingId.equals(outingId))
            ..orderBy([(c) => OrderingTerm.asc(c.id)]))
          .get();
  final shares = await (db.select(
    db.outingShares,
  )..where((s) => s.costId.isIn([for (final c in costRows) c.id]))).get();
  final costs = [
    for (final cost in costRows)
      CostSplit(
        payer: cost.payerId,
        amount: cost.amount,
        shares: {
          for (final s in shares)
            if (s.costId == cost.id) s.personId: s.amount,
        },
      ),
  ];

  final ids = [for (final p in people) p.id];
  final me = people.firstWhere((p) => p.isMe).id;
  final transfers = outingTransfers(ids, costs);

  for (final friend in people) {
    if (friend.isMe) continue;
    final claims = await (db.select(
      db.claims,
    )..where((c) => c.outingPersonId.equals(friend.id))).get();
    final payments = await (db.select(
      db.claimPayments,
    )..where((p) => p.claimId.isIn([for (final c in claims) c.id]))).get();
    Claim? claimOf(ClaimDirection direction) =>
        claims.where((c) => c.direction == direction).firstOrNull;
    int paidOn(Claim? claim) => payments
        .where((p) => p.claimId == claim?.id)
        .fold(0, (sum, p) => sum + p.amount);

    final theyOwe = claimOf(ClaimDirection.theyOwe);
    final iOwe = claimOf(ClaimDirection.iOwe);
    final received = paidOn(theyOwe);
    final paidOut = paidOn(iOwe);
    final remaining = remainingWith(
      transfers,
      me: me,
      x: friend.id,
      received: received,
      paidOut: paidOut,
    );

    Future<void> keep(Claim? old, ClaimDirection direction, int amount) async {
      if (amount == 0) {
        // Nothing was paid on it, or the amount would not be zero.
        if (old != null) {
          await (db.delete(db.claims)..where((c) => c.id.equals(old.id))).go();
        }
        return;
      }
      final row = ClaimsCompanion(
        person: Value(friend.name),
        direction: Value(direction),
        amount: Value(amount),
        date: Value(outing.date),
        note: Value(outing.title),
        outingPersonId: Value(friend.id),
      );
      if (old == null) {
        await db.into(db.claims).insert(row);
      } else {
        await (db.update(
          db.claims,
        )..where((c) => c.id.equals(old.id))).write(row);
      }
    }

    await keep(theyOwe, ClaimDirection.theyOwe, received + max(remaining, 0));
    await keep(iOwe, ClaimDirection.iOwe, paidOut + max(-remaining, 0));
  }

  final mine = shareTotals(ids, costs)[me]!;
  final expense = db.select(db.transactionEntries)
    ..where((t) => t.outingId.equals(outingId));
  final old = await expense.getSingleOrNull();
  if (mine == 0) {
    if (old != null) {
      await (db.delete(
        db.transactionEntries,
      )..where((t) => t.id.equals(old.id))).go();
    }
    return;
  }
  final row = TransactionEntriesCompanion(
    amount: Value(mine),
    date: Value(outing.date),
    categoryId: Value(outing.categoryId),
    note: Value(outing.title),
    type: const Value(TransactionType.expense),
    outingId: Value(outingId),
  );
  if (old == null) {
    await db
        .into(db.transactionEntries)
        .insert(
          row.copyWith(
            accountId: Value(await AccountRepository(db).mainAccountId()),
          ),
        );
  } else {
    await (db.update(
      db.transactionEntries,
    )..where((t) => t.id.equals(old.id))).write(row);
  }
}
