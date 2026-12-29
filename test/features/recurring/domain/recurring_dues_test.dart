import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/recurring/data/recurring_repository.dart';
import 'package:financial_management/features/recurring/domain/recurring_generation_service.dart';
import 'package:financial_management/features/recurring/domain/recurring_schedule.dart';
import 'package:financial_management/features/transactions/data/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shamsi_date/shamsi_date.dart';

/// A day of 1405, as the user would name it.
DateTime day(int month, int d) => Jalali(1405, month, d).toDateTime();

void main() {
  late AppDatabase db;
  late RecurringRepository repository;
  late RecurringGenerationService service;
  late int accountId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repository = RecurringRepository(db);
    service = RecurringGenerationService(
      db,
      repository,
      TransactionRepository(db),
    );
    accountId = await db
        .into(db.accounts)
        .insert(AccountsCompanion.insert(name: 'a', type: AccountType.cash));
  });
  tearDown(() => db.close());

  Future<int> rent(DateTime first, {bool startIsDue = true}) => repository.add(
    amount: 900,
    accountId: accountId,
    note: 'اجاره',
    type: TransactionType.expense,
    frequency: RecurrenceFrequency.monthly,
    startDate: first,
    startIsDue: startIsDue,
  );

  Future<RecurringTransaction> rule() async => (await repository.getAll()).single;

  Future<List<DateTime>> unpaid(DateTime until) async => [
    for (final u in await repository.getUnpaid(until: until)) u.day,
  ];

  Future<List<TransactionEntry>> entries() =>
      db.select(db.transactionEntries).get();

  test('a come-due cost is kept unpaid, not recorded', () async {
    await rent(day(1, 5));
    await service.generateDueTransactions(asOf: day(2, 10));
    await service.generateDueTransactions(asOf: day(2, 10));

    expect(await entries(), isEmpty);
    expect(await unpaid(day(2, 10)), [day(1, 5), day(2, 5)]);
    expect(await db.select(db.recurringDues).get(), hasLength(2));
  });

  test('a rule from before keeps its start as not due', () async {
    await rent(day(1, 5), startIsDue: false);
    expect(await unpaid(day(2, 10)), [day(2, 5)]);
  });

  test('paying records it once only', () async {
    final id = await rent(day(1, 5));
    expect(await repository.pay(id, day(1, 5), date: day(1, 6)), isTrue);
    expect(await repository.pay(id, day(1, 5), date: day(1, 6)), isFalse);

    final entry = (await entries()).single;
    expect((entry.amount, entry.note, entry.date), (900, 'اجاره', day(1, 6)));
    expect(await unpaid(day(1, 30)), isEmpty);
  });

  test('another amount is recorded without changing the rule', () async {
    final id = await rent(day(1, 5));
    await repository.pay(id, day(1, 5), amount: 950, date: day(1, 5));
    expect((await entries()).single.amount, 950);
    expect((await rule()).amount, 900);
  });

  test('deleting the payment makes it unpaid again', () async {
    final id = await rent(day(1, 5));
    await repository.pay(id, day(1, 5), date: day(1, 5));
    await TransactionRepository(db).delete((await entries()).single.id);
    expect(await unpaid(day(1, 30)), [day(1, 5)]);
  });

  test('a skipped one is gone and no other with it', () async {
    final id = await rent(day(1, 5));
    await repository.skip(id, day(2, 5));
    expect(await unpaid(day(3, 10)), [day(1, 5), day(3, 5)]);
    expect(await entries(), isEmpty);
  });

  test('an edit keeps what is due and gives a paid month no second', () async {
    final id = await rent(day(1, 5));
    await repository.pay(id, day(3, 5), date: day(2, 6));
    await repository.update(
      (await rule()).copyWith(amount: 1000, startDate: day(1, 20)),
      now: day(2, 10),
    );

    final list = await repository.getUnpaid(until: day(4, 25));
    expect(
      [for (final u in list) (u.day, u.amount)],
      [(day(1, 5), 900), (day(2, 5), 900), (day(4, 20), 1000)],
    );
  });

  test('a first day in the future can be moved earlier', () async {
    await rent(day(6, 5));
    await repository.update(
      (await rule()).copyWith(startDate: day(2, 1)),
      now: day(1, 10),
    );
    expect(await unpaid(day(2, 10)), [day(2, 1)]);
  });

  test('deleting the rule keeps what was paid', () async {
    final id = await rent(day(1, 5));
    await repository.pay(id, day(1, 5), date: day(1, 5));
    await repository.skip(id, day(2, 5));
    await repository.delete(id);

    expect((await entries()).single.dueId, null);
    expect(await db.select(db.recurringDues).get(), isEmpty);
    expect(await repository.getAll(), isEmpty);
  });

  test('a transaction paying a cost stays an expense', () async {
    final id = await rent(day(1, 5));
    await repository.pay(id, day(1, 5), date: day(1, 5));
    final entry = (await entries()).single;
    await expectLater(
      TransactionRepository(db).update(
        entry.copyWith(type: TransactionType.income),
      ),
      throwsStateError,
    );
  });

  test('undoing a payment leaves the cost unpaid, once or twice', () async {
    final id = await rent(day(1, 5));
    await repository.pay(id, day(1, 5), date: day(1, 6));

    await repository.unpay(id, [day(1, 5)], now: day(1, 6));
    await repository.unpay(id, [day(1, 5)], now: day(1, 6));

    expect(await entries(), isEmpty);
    expect(await unpaid(day(1, 30)), [day(1, 5)]);
  });

  test('undoing a skip brings the cost back', () async {
    final id = await rent(day(1, 5));
    await repository.skip(id, day(1, 5));

    await repository.unskip(id, [day(1, 5)], now: day(1, 6));
    await repository.unskip(id, [day(1, 5)], now: day(1, 6));

    expect(await unpaid(day(1, 30)), [day(1, 5)]);
  });

  test('undoing an early payment forgets the old amount', () async {
    final id = await rent(day(1, 5));
    await repository.pay(id, day(3, 5), date: day(1, 6));
    await repository.unpay(id, [day(3, 5)], now: day(1, 6));
    await repository.update(
      (await rule()).copyWith(amount: 1000),
      now: day(1, 6),
    );

    final third = (await repository.getUnpaid(until: day(3, 30))).last;
    expect((third.day, third.amount), (day(3, 5), 1000));
    final kept = await db.select(db.recurringDues).get();
    expect(kept.map((d) => d.day), isNot(contains(dayKey(day(3, 5)))));
  });
}
