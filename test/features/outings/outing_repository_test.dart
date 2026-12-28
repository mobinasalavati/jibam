import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/claims/data/claim_repository.dart';
import 'package:financial_management/features/outings/data/outing_repository.dart';
import 'package:financial_management/features/transactions/data/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';

final date = DateTime(2026, 5, 1);

void main() {
  late AppDatabase db;
  late OutingRepository repo;
  late ClaimRepository claimRepo;
  late int category;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = OutingRepository(db);
    claimRepo = ClaimRepository(db);
    category = (await db.select(db.categories).get())
        .firstWhere((c) => c.kind == CategoryKind.expense)
        .id;
  });
  tearDown(() => db.close());

  /// A cost with equal shares among [who] (indexes into the people).
  CostDraft cost(int payer, int amount, List<int> who) => CostDraft(
    payer: payer,
    amount: amount,
    shares: {for (final i in who) i: null},
  );

  OutingDraft draft(
    List<String> names,
    List<CostDraft> costs, {
    String title = 'شام',
    List<int?>? ids,
  }) => OutingDraft(
    title: title,
    date: date,
    categoryId: category,
    people: [
      for (var i = 0; i < names.length; i++) PersonDraft(names[i], id: ids?[i]),
    ],
    costs: costs,
  );

  Future<List<int?>> personIds() async => [
    for (final p in await repo.watchPeople().first) p.id,
  ];

  Future<List<TransactionEntry>> expenses() =>
      db.select(db.transactionEntries).get();

  /// `name direction amount/paid`, sorted.
  Future<List<String>> claims() async {
    final payments = await db.select(db.claimPayments).get();
    return [
      for (final c in await db.select(db.claims).get())
        '${c.person} ${c.direction.name} ${c.amount}/'
            '${payments.where((p) => p.claimId == c.id).fold(0, (s, p) => s + p.amount)}',
    ]..sort();
  }

  Future<Claim> claimOf(String person, ClaimDirection direction) async =>
      (await db.select(db.claims).get()).singleWhere(
        (c) => c.person == person && c.direction == direction,
      );

  Future<void> settle(String person, int amount) async => claimRepo.settle(
    (await claimOf(person, ClaimDirection.theyOwe)).id,
    amount: amount,
    date: date,
  );

  Matcher refused(OutingRefusal reason) =>
      throwsA(isA<OutingError>().having((e) => e.reason, 'reason', reason));

  const names = ['من', 'الف', 'ب'];

  /// Spec example A: I paid 300,000 for three, الف paid back 100,000.
  Future<int> exampleA() async {
    final id = await repo.save(
      draft(names, [
        cost(0, 300000, [0, 1, 2]),
      ]),
    );
    await settle('الف', 100000);
    return id;
  }

  test('an outing without costs writes nothing else', () async {
    await repo.save(draft(names, [], title: '  '));

    expect((await repo.watchOutings().first).single.title, 'دورهمی');
    final people = await repo.watchPeople().first;
    expect(people.map((p) => p.name), names);
    expect(people.map((p) => p.isMe), [true, false, false]);
    expect(await expenses(), isEmpty);
    expect(await claims(), isEmpty);
  });

  test('my share is one expense and only my pairs are claims', () async {
    await repo.save(
      draft(
        ['من', 'مینا', 'علی', 'سارا'],
        [
          cost(0, 800000, [0, 1, 2, 3]),
          cost(1, 400000, [0, 1, 2, 3]),
        ],
      ),
    );

    final expense = (await expenses()).single;
    expect(expense.amount, 300000);
    expect(expense.categoryId, category);
    expect(expense.note, 'شام');
    expect(expense.date, date);
    expect(expense.type, TransactionType.expense);
    expect(await claims(), ['سارا theyOwe 200000/0', 'علی theyOwe 300000/0']);
  });

  test('saving again moves nothing', () async {
    final id = await repo.save(
      draft(names, [
        cost(0, 300, [0, 1, 2]),
      ]),
    );
    await settle('الف', 50);
    final before = await claims();

    await repo.save(
      draft(names, [
        cost(0, 300, [0, 1, 2]),
      ], ids: await personIds()),
      id: id,
    );

    expect(await claims(), before);
    expect((await expenses()).single.amount, 100);
  });

  test('an overpayment comes back as my debt', () async {
    final id = await exampleA();
    await repo.save(
      draft(names, [
        cost(0, 240000, [0, 1, 2]),
      ], ids: await personIds()),
      id: id,
    );

    expect(await claims(), [
      'الف iOwe 20000/0',
      'الف theyOwe 100000/100000',
      'ب theyOwe 80000/0',
    ]);
    expect((await expenses()).single.amount, 80000);
  });

  test('deleting that settlement restores the plain debt', () async {
    final id = await exampleA();
    await repo.save(
      draft(names, [
        cost(0, 240000, [0, 1, 2]),
      ], ids: await personIds()),
      id: id,
    );

    final payment = (await db.select(db.claimPayments).get()).single;
    await claimRepo.deletePayment(payment.id);

    expect(await claims(), ['الف theyOwe 80000/0', 'ب theyOwe 80000/0']);
  });

  test('renaming keeps the settlement', () async {
    final id = await exampleA();
    final claim = await claimOf('الف', ClaimDirection.theyOwe);

    await repo.save(
      draft(
        ['من', 'ج', 'ب'],
        [
          cost(0, 300000, [0, 1, 2]),
        ],
        ids: await personIds(),
      ),
      id: id,
    );

    expect((await claimOf('ج', ClaimDirection.theyOwe)).id, claim.id);
    expect(await claims(), ['ب theyOwe 100000/0', 'ج theyOwe 100000/100000']);
  });

  test('an outing whose only cost excludes me writes nothing for me', () async {
    await repo.save(
      draft(names, [
        cost(1, 200, [1, 2]),
      ]),
    );

    expect(await expenses(), isEmpty);
    expect(await claims(), isEmpty);
  });

  test('a friends-only cost moves claims but not my expense', () async {
    final id = await repo.save(
      draft(names, [
        cost(0, 300, [0, 1, 2]),
      ]),
    );
    expect(await claims(), ['الف theyOwe 100/0', 'ب theyOwe 100/0']);

    await repo.save(
      draft(names, [
        cost(0, 300, [0, 1, 2]),
        cost(1, 200, [1, 2]),
      ], ids: await personIds()),
      id: id,
    );

    expect((await expenses()).single.amount, 100);
    expect(await claims(), ['ب theyOwe 200/0']);
  });

  test(
    'removing the last cost removes the expense and unpaid claims',
    () async {
      final id = await repo.save(
        draft(names, [
          cost(0, 300, [0, 1, 2]),
        ]),
      );

      await repo.save(draft(names, [], ids: await personIds()), id: id);

      expect(await expenses(), isEmpty);
      expect(await claims(), isEmpty);
      expect(await repo.watchOutings().first, hasLength(1));
    },
  );

  test('a person in a cost or with a settlement cannot be removed', () async {
    final id = await exampleA();
    final ids = await personIds();

    await expectLater(
      repo.save(
        draft(
          ['من', 'ب'],
          [
            cost(0, 300000, [0, 1]),
          ],
          ids: [ids[0], ids[2]],
        ),
        id: id,
      ),
      refused(OutingRefusal.personInUse),
    );
    await repo.save(draft(names, [], ids: ids), id: id);
    await expectLater(
      repo.save(draft(['من', 'ب'], [], ids: [ids[0], ids[2]]), id: id),
      refused(OutingRefusal.personInUse),
    );

    await repo.save(draft(['من', 'الف'], [], ids: [ids[0], ids[1]]), id: id);
    expect((await repo.watchPeople().first).map((p) => p.name), ['من', 'الف']);
  });

  test('bad input is refused and nothing is written', () async {
    Future<void> expectRefused(OutingDraft d, OutingRefusal reason) =>
        expectLater(repo.save(d), refused(reason));
    CostDraft typed(int amount, Map<int, int?> shares) =>
        CostDraft(payer: 0, amount: amount, shares: shares);

    await expectRefused(draft(['من', ' '], []), OutingRefusal.noName);
    await expectRefused(
      draft(['من', 'علي', 'علی'], []),
      OutingRefusal.duplicateName,
    );
    await expectRefused(draft(['من', 'من'], []), OutingRefusal.duplicateName);
    await expectRefused(draft(['من'], []), OutingRefusal.peopleCount);
    await expectRefused(
      draft(['من', for (var i = 0; i < 30; i++) 'دوست $i'], []),
      OutingRefusal.peopleCount,
    );
    await expectRefused(
      draft(names, [
        cost(0, 0, [0, 1]),
      ]),
      OutingRefusal.badAmount,
    );
    await expectRefused(
      draft(names, [
        typed(100, {0: -5, 1: null}),
      ]),
      OutingRefusal.badShares,
    );
    await expectRefused(
      draft(names, [
        typed(100, {0: 60, 1: 60}),
      ]),
      OutingRefusal.badShares,
    );
    await expectRefused(
      draft(names, [cost(0, 100, [])]),
      OutingRefusal.badShares,
    );

    expect(await repo.watchOutings().first, isEmpty);
    expect(await repo.watchPeople().first, isEmpty);
  });

  test('locked rows refuse outside changes', () async {
    await repo.save(
      draft(names, [
        cost(0, 300, [0, 1, 2]),
      ]),
    );
    final transactions = TransactionRepository(db);
    final expense = (await expenses()).single;
    final claim = await claimOf('الف', ClaimDirection.theyOwe);
    final locked = throwsA(
      isA<ClaimError>().having((e) => e.reason, 'reason', ClaimRefusal.outing),
    );

    await expectLater(
      transactions.update(expense.copyWith(amount: 5)),
      throwsStateError,
    );
    await expectLater(transactions.delete(expense.id), throwsStateError);
    await expectLater(
      claimRepo.saveClaim(
        old: claim,
        person: 'ج',
        direction: ClaimDirection.theyOwe,
        amount: 5,
        date: date,
      ),
      locked,
    );
    await expectLater(claimRepo.deleteClaim(claim.id), locked);

    expect((await expenses()).single.amount, 100);
    expect(await claims(), ['الف theyOwe 100/0', 'ب theyOwe 100/0']);
  });

  test('deleting an outing removes everything it made', () async {
    final id = await exampleA();
    await claimRepo.saveClaim(
      person: 'علی',
      direction: ClaimDirection.iOwe,
      amount: 7,
      date: date,
    );
    await db
        .into(db.transactionEntries)
        .insert(
          TransactionEntriesCompanion.insert(
            amount: 9,
            date: date,
            accountId: (await expenses()).single.accountId,
            type: TransactionType.expense,
            note: const Value('دیگر'),
          ),
        );

    await repo.delete(id);

    expect((await expenses()).single.amount, 9);
    expect(await claims(), ['علی iOwe 7/0']);
    expect(await db.select(db.claimPayments).get(), isEmpty);
    expect(await db.select(db.outings).get(), isEmpty);
    expect(await db.select(db.outingPeople).get(), isEmpty);
    expect(await db.select(db.outingCosts).get(), isEmpty);
    expect(await db.select(db.outingShares).get(), isEmpty);
  });
}
