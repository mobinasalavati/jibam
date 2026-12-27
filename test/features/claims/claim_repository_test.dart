import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/claims/data/claim_repository.dart';
import 'package:flutter_test/flutter_test.dart';

final date = DateTime(2026, 5, 1);

void main() {
  late AppDatabase db;
  late ClaimRepository repo;
  late int category;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = ClaimRepository(db);
    category = (await db.select(db.categories).get()).first.id;
  });
  tearDown(() => db.close());

  Future<List<Claim>> claims() => db.select(db.claims).get();
  Future<List<ClaimPayment>> payments() => db.select(db.claimPayments).get();
  Future<List<TransactionEntry>> entries() =>
      db.select(db.transactionEntries).get();

  Future<void> lend(int amount, {String person = 'علی', Claim? old}) =>
      repo.saveClaim(
        old: old,
        person: person,
        direction: ClaimDirection.theyOwe,
        amount: amount,
        date: date,
      );

  Future<void> bill(int total, List<int> shares) => repo.addBill(
    total: total,
    note: 'شام',
    categoryId: category,
    date: date,
    friends: [
      for (final (i, share) in shares.indexed)
        (person: 'دوست ${i + 1}', share: share),
    ],
  );

  Matcher refuses(ClaimRefusal reason) =>
      throwsA(isA<ClaimError>().having((e) => e.reason, 'reason', reason));

  test('lending writes no transaction', () async {
    await lend(300, person: ' علی ');
    expect((await claims()).single.person, 'علی');
    expect(await entries(), isEmpty);
  });

  test('a bill keeps only my share as expense', () async {
    await bill(900, [300, 300]);
    final entry = (await entries()).single;
    expect(entry.amount, 300);
    expect(entry.type, TransactionType.expense);
    expect(entry.categoryId, category);
    expect(entry.note, 'شام');
    final rows = await claims();
    expect(rows.map((c) => c.amount), [300, 300]);
    expect(rows.map((c) => c.direction), [
      ClaimDirection.theyOwe,
      ClaimDirection.theyOwe,
    ]);
    expect(rows.first.note, 'شام');
  });

  test('a bill that is all for others writes no expense', () async {
    await bill(100, [100]);
    expect(await entries(), isEmpty);
    expect(await claims(), hasLength(1));
  });

  test('a friend share of zero makes no claim', () async {
    await bill(100, [0, 40]);
    expect((await claims()).single.amount, 40);
    expect((await entries()).single.amount, 60);
  });

  test('shares above the total are refused and nothing is written', () async {
    await expectLater(bill(100, [70, 70]), refuses(ClaimRefusal.overShared));
    expect(await claims(), isEmpty);
    expect(await entries(), isEmpty);
  });

  test('a friend who paid makes an expense and a debt of mine', () async {
    await repo.addFriendBill(
      person: 'رضا',
      myShare: 120,
      note: 'ناهار',
      categoryId: category,
      date: date,
    );
    expect((await entries()).single.amount, 120);
    final claim = (await claims()).single;
    expect(claim.direction, ClaimDirection.iOwe);
    expect(claim.amount, 120);
    expect(claim.person, 'رضا');
  });

  test('settling in parts, not beyond what is left', () async {
    await lend(300);
    final id = (await claims()).single.id;
    await repo.settle(id, amount: 100, date: date);
    await expectLater(
      repo.settle(id, amount: 201, date: date),
      refuses(ClaimRefusal.overpaid),
    );
    await repo.settle(id, amount: 200, date: date);
    expect((await payments()).map((p) => p.amount), [100, 200]);
    await repo.deletePayment((await payments()).first.id);
    expect((await payments()).single.amount, 200);
  });

  test('settling writes no transaction', () async {
    await lend(300);
    await repo.settle((await claims()).single.id, amount: 300, date: date);
    expect(await entries(), isEmpty);
  });

  test('zero, minus and a blank name are refused', () async {
    await expectLater(lend(0), refuses(ClaimRefusal.badAmount));
    await expectLater(lend(-5), refuses(ClaimRefusal.badAmount));
    await expectLater(lend(5, person: '  '), refuses(ClaimRefusal.noName));
    expect(await claims(), isEmpty);
    await lend(300);
    final id = (await claims()).single.id;
    for (final amount in [0, -1]) {
      await expectLater(
        repo.settle(id, amount: amount, date: date),
        refuses(ClaimRefusal.badAmount),
      );
    }
    await expectLater(
      repo.addFriendBill(
        person: 'رضا',
        myShare: 0,
        note: '',
        categoryId: category,
        date: date,
      ),
      refuses(ClaimRefusal.badAmount),
    );
    await expectLater(
      repo.addFriendBill(
        person: ' ',
        myShare: 10,
        note: '',
        categoryId: category,
        date: date,
      ),
      refuses(ClaimRefusal.noName),
    );
    expect(await payments(), isEmpty);
    expect(await entries(), isEmpty);
  });

  test('a negative share or a zero total writes nothing', () async {
    await expectLater(bill(100, [-50]), refuses(ClaimRefusal.badAmount));
    await expectLater(bill(0, []), refuses(ClaimRefusal.badAmount));
    expect(await claims(), isEmpty);
    expect(await entries(), isEmpty);
  });

  test('an amount cannot go below what was settled', () async {
    await lend(300);
    final claim = (await claims()).single;
    await repo.settle(claim.id, amount: 200, date: date);
    await expectLater(
      lend(150, old: claim),
      refuses(ClaimRefusal.overpaid),
    );
    await lend(200, old: claim);
    expect((await claims()).single.amount, 200);
  });

  test('deleting a claim removes its payments and keeps the expense', () async {
    await bill(900, [600]);
    final id = (await claims()).single.id;
    await repo.settle(id, amount: 100, date: date);
    await repo.deleteClaim(id);
    expect(await claims(), isEmpty);
    expect(await payments(), isEmpty);
    expect((await entries()).single.amount, 300);
  });
}
