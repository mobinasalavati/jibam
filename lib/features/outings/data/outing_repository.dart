import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/fold_name.dart';
import '../domain/outing_math.dart';
import 'outing_sync.dart';

class PersonDraft {
  const PersonDraft(this.name, {this.id});
  final String name;
  final int? id;
}

/// [payer] and the keys of [shares] are indexes into the outing's people.
class CostDraft {
  const CostDraft({
    required this.payer,
    required this.amount,
    this.note = '',
    required this.shares,
  });
  final int payer;
  final int amount;
  final String note;
  final Map<int, int?> shares;
}

/// [people] starts with me.
class OutingDraft {
  const OutingDraft({
    required this.title,
    required this.date,
    required this.categoryId,
    required this.people,
    required this.costs,
  });
  final String title;
  final DateTime date;
  final int categoryId;
  final List<PersonDraft> people;
  final List<CostDraft> costs;
}

const myName = 'من';
const minPeople = 2;
const maxPeople = 30;

enum OutingRefusal {
  noName,
  duplicateName,
  peopleCount,
  badAmount,
  badShares,
  personInUse,
}

class OutingError extends StateError {
  OutingError(this.reason) : super(reason.name);
  final OutingRefusal reason;
}

/// Saves outings. A refused change throws an [OutingError] and writes nothing.
class OutingRepository {
  OutingRepository(this._db);
  final AppDatabase _db;

  Stream<List<Outing>> watchOutings() => _db.select(_db.outings).watch();

  Stream<List<OutingPerson>> watchPeople() => (_db.select(
    _db.outingPeople,
  )..orderBy([(p) => OrderingTerm.asc(p.id)])).watch();

  Stream<List<OutingCost>> watchCosts() => (_db.select(
    _db.outingCosts,
  )..orderBy([(c) => OrderingTerm.asc(c.id)])).watch();

  Stream<List<OutingShare>> watchShares() =>
      _db.select(_db.outingShares).watch();

  Future<int> save(OutingDraft draft, {int? id}) async {
    final names = _names(draft);
    _checkCosts(draft);
    return _db.transaction(() async {
      final title = draft.title.trim();
      final row = OutingsCompanion(
        title: Value(title.isEmpty ? 'دورهمی' : title),
        date: Value(draft.date),
        categoryId: Value(draft.categoryId),
      );
      final int outingId;
      if (id == null) {
        outingId = await _db.into(_db.outings).insert(row);
      } else {
        outingId = id;
        await (_db.update(
          _db.outings,
        )..where((o) => o.id.equals(id))).write(row);
        await _removeAbsent(id, {for (final p in draft.people) ?p.id});
        await _deleteCosts(id);
      }

      final personIds = <int>[];
      for (var i = 0; i < names.length; i++) {
        final old = draft.people[i].id;
        if (old == null) {
          personIds.add(
            await _db
                .into(_db.outingPeople)
                .insert(
                  OutingPeopleCompanion.insert(
                    outingId: outingId,
                    name: names[i],
                    isMe: i == 0,
                  ),
                ),
          );
        } else {
          await (_db.update(_db.outingPeople)..where((p) => p.id.equals(old)))
              .write(OutingPeopleCompanion(name: Value(names[i])));
          personIds.add(old);
        }
      }

      for (final cost in draft.costs) {
        final costId = await _db
            .into(_db.outingCosts)
            .insert(
              OutingCostsCompanion.insert(
                outingId: outingId,
                payerId: personIds[cost.payer],
                amount: cost.amount,
                note: Value(cost.note.trim()),
              ),
            );
        for (var i = 0; i < personIds.length; i++) {
          if (!cost.shares.containsKey(i)) continue;
          await _db
              .into(_db.outingShares)
              .insert(
                OutingSharesCompanion.insert(
                  costId: costId,
                  personId: personIds[i],
                  amount: Value(cost.shares[i]),
                ),
              );
        }
      }

      await syncOuting(_db, outingId);
      return outingId;
    });
  }

  /// Takes the outing's expense, claims and settlements with it.
  Future<void> delete(int id) => _db.transaction(() async {
    final people = await (_db.select(
      _db.outingPeople,
    )..where((p) => p.outingId.equals(id))).get();
    await _deleteClaims([for (final p in people) p.id]);
    await (_db.delete(
      _db.transactionEntries,
    )..where((t) => t.outingId.equals(id))).go();
    await _deleteCosts(id);
    await (_db.delete(
      _db.outingPeople,
    )..where((p) => p.outingId.equals(id))).go();
    await (_db.delete(_db.outings)..where((o) => o.id.equals(id))).go();
  });

  List<String> _names(OutingDraft draft) {
    final count = draft.people.length;
    if (count < minPeople || count > maxPeople) {
      throw OutingError(OutingRefusal.peopleCount);
    }
    final names = [myName, for (final p in draft.people.skip(1)) p.name.trim()];
    if (names.any((n) => n.isEmpty)) throw OutingError(OutingRefusal.noName);
    if (names.map(foldName).toSet().length != count) {
      throw OutingError(OutingRefusal.duplicateName);
    }
    return names;
  }

  void _checkCosts(OutingDraft draft) {
    final indexes = [for (var i = 0; i < draft.people.length; i++) i];
    for (final cost in draft.costs) {
      if (cost.amount <= 0) throw OutingError(OutingRefusal.badAmount);
      final split = CostSplit(
        payer: cost.payer,
        amount: cost.amount,
        shares: cost.shares,
      );
      if (costShares(indexes, split) == null) {
        throw OutingError(OutingRefusal.badShares);
      }
    }
  }

  /// Removes the people no longer listed. One who paid, took part or settled
  /// cannot go.
  Future<void> _removeAbsent(int outingId, Set<int> kept) async {
    final absent = [
      for (final p in await (_db.select(
        _db.outingPeople,
      )..where((p) => p.outingId.equals(outingId))).get())
        if (!kept.contains(p.id)) p.id,
    ];
    if (absent.isEmpty) return;
    final paid = await (_db.select(
      _db.outingCosts,
    )..where((c) => c.payerId.isIn(absent))).get();
    final shared = await (_db.select(
      _db.outingShares,
    )..where((s) => s.personId.isIn(absent))).get();
    final settled = await (_db.select(_db.claimPayments).join([
      innerJoin(_db.claims, _db.claims.id.equalsExp(_db.claimPayments.claimId)),
    ])..where(_db.claims.outingPersonId.isIn(absent))).get();
    if (paid.isNotEmpty || shared.isNotEmpty || settled.isNotEmpty) {
      throw OutingError(OutingRefusal.personInUse);
    }
    await _deleteClaims(absent);
    await (_db.delete(_db.outingPeople)..where((p) => p.id.isIn(absent))).go();
  }

  Future<void> _deleteClaims(List<int> personIds) async {
    final claims = await (_db.select(
      _db.claims,
    )..where((c) => c.outingPersonId.isIn(personIds))).get();
    final ids = [for (final c in claims) c.id];
    await (_db.delete(
      _db.claimPayments,
    )..where((p) => p.claimId.isIn(ids))).go();
    await (_db.delete(_db.claims)..where((c) => c.id.isIn(ids))).go();
  }

  Future<void> _deleteCosts(int outingId) async {
    final costs = await (_db.select(
      _db.outingCosts,
    )..where((c) => c.outingId.equals(outingId))).get();
    await (_db.delete(
      _db.outingShares,
    )..where((s) => s.costId.isIn([for (final c in costs) c.id]))).go();
    await (_db.delete(
      _db.outingCosts,
    )..where((c) => c.outingId.equals(outingId))).go();
  }
}
