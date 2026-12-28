import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../../accounts/data/account_repository.dart';
import '../../outings/data/outing_sync.dart';

enum ClaimRefusal { overpaid, badAmount, noName, overShared, outing }

class ClaimError extends StateError {
  ClaimError(this.reason) : super(reason.name);
  final ClaimRefusal reason;
}

/// Saves claims, shared bills and settlements. A refused change throws a
/// [ClaimError] and writes nothing.
class ClaimRepository {
  ClaimRepository(this._db);
  final AppDatabase _db;

  Stream<List<Claim>> watchClaims() => _db.select(_db.claims).watch();

  Stream<List<ClaimPayment>> watchPayments() =>
      _db.select(_db.claimPayments).watch();

  Future<void> saveClaim({
    Claim? old,
    required String person,
    required ClaimDirection direction,
    required int amount,
    required DateTime date,
    String note = '',
  }) => _change(() async {
    final row = ClaimsCompanion(
      person: Value(person.trim()),
      direction: Value(direction),
      amount: Value(amount),
      date: Value(date),
      note: Value(note.trim()),
    );
    if (old == null) {
      await _db.into(_db.claims).insert(row);
    } else {
      await _refuseOutingClaim(old.id);
      await (_db.update(
        _db.claims,
      )..where((c) => c.id.equals(old.id))).write(row);
    }
  });

  /// A bill I paid: my share is an expense, each friend's share a claim.
  Future<void> addBill({
    required int total,
    required String note,
    required int categoryId,
    required DateTime date,
    required List<({String person, int share})> friends,
  }) => _change(() async {
    if (total <= 0 || friends.any((f) => f.share < 0)) {
      throw ClaimError(ClaimRefusal.badAmount);
    }
    final mine = total - friends.fold<int>(0, (sum, f) => sum + f.share);
    if (mine < 0) throw ClaimError(ClaimRefusal.overShared);
    if (mine > 0) await _addExpense(mine, date, note, categoryId);
    for (final friend in friends) {
      if (friend.share == 0) continue;
      await _addClaim(
        friend.person,
        ClaimDirection.theyOwe,
        friend.share,
        date,
        note,
      );
    }
  });

  /// A bill a friend paid: my share is an expense and a debt to them.
  Future<void> addFriendBill({
    required String person,
    required int myShare,
    required String note,
    required int categoryId,
    required DateTime date,
  }) => _change(() async {
    if (myShare <= 0) throw ClaimError(ClaimRefusal.badAmount);
    await _addExpense(myShare, date, note, categoryId);
    await _addClaim(person, ClaimDirection.iOwe, myShare, date, note);
  });

  Future<void> settle(
    int claimId, {
    required int amount,
    required DateTime date,
  }) => _db.transaction(() async {
    await _change(
      () => _db
          .into(_db.claimPayments)
          .insert(
            ClaimPaymentsCompanion.insert(
              claimId: claimId,
              amount: amount,
              date: date,
            ),
          ),
    );
    await _syncOutingOf(claimId);
  });

  Future<void> deletePayment(int id) => _db.transaction(() async {
    final payment = await (_db.select(
      _db.claimPayments,
    )..where((p) => p.id.equals(id))).getSingleOrNull();
    if (payment == null) return;
    await _change(
      () => (_db.delete(_db.claimPayments)..where((p) => p.id.equals(id))).go(),
    );
    await _syncOutingOf(payment.claimId);
  });

  /// The expense a bill made stays: it is an ordinary transaction.
  Future<void> deleteClaim(int id) => _change(() async {
    await _refuseOutingClaim(id);
    await (_db.delete(
      _db.claimPayments,
    )..where((p) => p.claimId.equals(id))).go();
    await (_db.delete(_db.claims)..where((c) => c.id.equals(id))).go();
  });

  /// The friend of an outing [claimId] is with, if it came from one.
  Future<int?> _outingPersonOf(int claimId) async {
    final claim = await (_db.select(
      _db.claims,
    )..where((c) => c.id.equals(claimId))).getSingleOrNull();
    return claim?.outingPersonId;
  }

  Future<void> _refuseOutingClaim(int claimId) async {
    if (await _outingPersonOf(claimId) != null) {
      throw ClaimError(ClaimRefusal.outing);
    }
  }

  /// A settlement moves what the outing still expects from that friend.
  Future<void> _syncOutingOf(int claimId) async {
    final personId = await _outingPersonOf(claimId);
    if (personId == null) return;
    final person = await (_db.select(
      _db.outingPeople,
    )..where((p) => p.id.equals(personId))).getSingle();
    await syncOuting(_db, person.outingId);
  }

  Future<void> _change(Future<void> Function() write) =>
      _db.transaction(() async {
        await write();
        await _check();
      });

  Future<void> _check() async {
    final claims = await _db.select(_db.claims).get();
    final payments = await _db.select(_db.claimPayments).get();
    if (claims.any((c) => c.amount <= 0) ||
        payments.any((p) => p.amount <= 0)) {
      throw ClaimError(ClaimRefusal.badAmount);
    }
    if (claims.any((c) => c.person.trim().isEmpty)) {
      throw ClaimError(ClaimRefusal.noName);
    }
    for (final claim in claims) {
      final paid = payments
          .where((p) => p.claimId == claim.id)
          .fold(0, (sum, p) => sum + p.amount);
      if (paid > claim.amount) throw ClaimError(ClaimRefusal.overpaid);
    }
  }

  Future<void> _addClaim(
    String person,
    ClaimDirection direction,
    int amount,
    DateTime date,
    String note,
  ) => _db
      .into(_db.claims)
      .insert(
        ClaimsCompanion.insert(
          person: person.trim(),
          direction: direction,
          amount: amount,
          date: date,
          note: Value(note.trim()),
        ),
      );

  Future<void> _addExpense(
    int amount,
    DateTime date,
    String note,
    int categoryId,
  ) async => _db
      .into(_db.transactionEntries)
      .insert(
        TransactionEntriesCompanion.insert(
          amount: amount,
          date: date,
          accountId: await AccountRepository(_db).mainAccountId(),
          categoryId: Value(categoryId),
          note: Value(note.trim()),
          type: TransactionType.expense,
        ),
      );
}
