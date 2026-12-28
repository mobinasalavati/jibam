import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/claims/data/claim_repository.dart';
import 'package:flutter_test/flutter_test.dart';

final date = DateTime(2026, 5, 1);

void main() {
  late AppDatabase db;
  late ClaimRepository repo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = ClaimRepository(db);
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

  Matcher refuses(ClaimRefusal reason) =>
      throwsA(isA<ClaimError>().having((e) => e.reason, 'reason', reason));

  test('lending writes no transaction', () async {
    await lend(300, person: ' علی ');
    expect((await claims()).single.person, 'علی');
    expect(await entries(), isEmpty);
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
    expect(await payments(), isEmpty);
    expect(await entries(), isEmpty);
  });

  test('an amount cannot go below what was settled', () async {
    await lend(300);
    final claim = (await claims()).single;
    await repo.settle(claim.id, amount: 200, date: date);
    await expectLater(lend(150, old: claim), refuses(ClaimRefusal.overpaid));
    await lend(200, old: claim);
    expect((await claims()).single.amount, 200);
  });

  test('deleting a claim removes its payments', () async {
    await lend(300);
    final id = (await claims()).single.id;
    await repo.settle(id, amount: 100, date: date);
    await repo.deleteClaim(id);
    expect(await claims(), isEmpty);
    expect(await payments(), isEmpty);
  });
}
