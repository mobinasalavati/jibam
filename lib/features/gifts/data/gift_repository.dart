import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/fold_name.dart';
import '../../accounts/data/account_repository.dart';
import '../../investments/domain/holdings.dart';
import '../domain/received_kind.dart';

/// Saves gifts. A bought one keeps its expense in step; a picked one is an
/// expense already recorded; one taken from the investments leaves them. A change that would leave more gone than held on
/// any date throws a [StateError] and changes nothing.
class GiftRepository {
  GiftRepository(this._db);
  final AppDatabase _db;

  Stream<List<Gift>> watchAll() => _db.select(_db.gifts).watch();

  /// [expenseId] names the expense of a [GiftSource.picked] gift; without it
  /// an existing one keeps what it had.
  Future<void> save(GiftsCompanion row, {int? expenseId}) => _db.transaction(
    () async {
    var id = row.id.present ? row.id.value : 0;
    if (row.id.present) {
      final old = await (_db.select(
        _db.gifts,
      )..where((g) => g.id.equals(id))).getSingle();
      if (old.source != row.source.value) {
        throw StateError('a gift keeps its source');
      }
      await _db.update(_db.gifts).replace(row);
    } else {
      id = await _db.into(_db.gifts).insert(row);
    }
    if (row.source.value == GiftSource.picked) {
      if (expenseId != null) {
        await _pick(id, expenseId);
      } else if (!row.id.present) {
        throw ArgumentError.notNull('expenseId');
      }
    }
    final gift = await (_db.select(
      _db.gifts,
    )..where((g) => g.id.equals(id))).getSingle();
    _check(gift);
    if (gift.source == GiftSource.bought) await _keepExpense(gift);
    await _checkHoldings();
    },
  );

  /// Its expense goes with it, unless it was picked from the user's own, and
  /// what came from the investments returns.
  Future<void> delete(int id) => _db.transaction(() async {
    final gift = await (_db.select(
      _db.gifts,
    )..where((g) => g.id.equals(id))).getSingleOrNull();
    if (gift?.source == GiftSource.picked) {
      await _unlink(id);
    } else {
      await (_db.delete(
        _db.transactionEntries,
      )..where((t) => t.giftId.equals(id))).go();
    }
    await (_db.delete(_db.gifts)..where((g) => g.id.equals(id))).go();
  });

  void _check(Gift gift) {
    final amount = gift.amount;
    final bad =
        gift.person.trim().isEmpty ||
        gift.title.trim().isEmpty ||
        (amount != null && amount <= 0) ||
        switch (gift.source) {
          GiftSource.bought => amount == null || gift.date == null,
          GiftSource.investment =>
            gift.date == null ||
                gift.kind == null ||
                (gift.quantity ?? 0) <= 0,
          GiftSource.earlier => false,
          GiftSource.picked => amount == null || gift.date == null,
          GiftSource.received => !receivedIsComplete(gift),
        };
    if (bad) throw ArgumentError.value(gift, 'gift');
  }

  Future<void> _unlink(int id) =>
      (_db.update(_db.transactionEntries)..where((t) => t.giftId.equals(id)))
          .write(const TransactionEntriesCompanion(giftId: Value(null)));

  /// Makes the expense [expenseId] the gift [id], with its amount and day.
  Future<void> _pick(int id, int expenseId) async {
    final entry = await (_db.select(
      _db.transactionEntries,
    )..where((t) => t.id.equals(expenseId))).getSingleOrNull();
    if (entry == null ||
        entry.type != TransactionType.expense ||
        entry.outingId != null ||
        entry.debtId != null ||
        (entry.giftId != null && entry.giftId != id)) {
      throw StateError('not an expense that can be a gift');
    }
    await _unlink(id);
    await (_db.update(_db.transactionEntries)
          ..where((t) => t.id.equals(expenseId)))
        .write(TransactionEntriesCompanion(giftId: Value(id)));
    await (_db.update(_db.gifts)..where((g) => g.id.equals(id))).write(
      GiftsCompanion(amount: Value(entry.amount), date: Value(entry.date)),
    );
  }

  Future<void> _keepExpense(Gift gift) async {
    final note = 'هدیه‌ی ${gift.person}: ${gift.title}';
    final old = await (_db.select(
      _db.transactionEntries,
    )..where((t) => t.giftId.equals(gift.id))).getSingleOrNull();
    if (old != null) {
      await _db
          .update(_db.transactionEntries)
          .replace(
            old.copyWith(
              amount: gift.amount!,
              date: gift.date!,
              note: note,
            ),
          );
      return;
    }
    await _db
        .into(_db.transactionEntries)
        .insert(
          TransactionEntriesCompanion.insert(
            amount: gift.amount!,
            date: gift.date!,
            accountId: await AccountRepository(_db).mainAccountId(),
            categoryId: Value(await _categoryId()),
            note: Value(note),
            type: TransactionType.expense,
            giftId: Value(gift.id),
          ),
        );
  }

  Future<int> _categoryId() async {
    for (final c in await _db.select(_db.categories).get()) {
      if (c.kind == CategoryKind.expense &&
          foldName(c.name) == foldName('هدیه')) {
        return c.id;
      }
    }
    return _db
        .into(_db.categories)
        .insert(
          CategoriesCompanion.insert(
            name: 'هدیه',
            icon: 'gift',
            kind: CategoryKind.expense,
          ),
        );
  }

  Future<void> _checkHoldings() async {
    final ok = holdingsStayNonNegative(
      await _db.select(_db.investments).get(),
      await _db.select(_db.investmentSales).get(),
      topUps: await _db.select(_db.investmentTopUps).get(),
      gifts: await _db.select(_db.gifts).get(),
    );
    if (!ok) throw StateError('more given than held');
  }
}
