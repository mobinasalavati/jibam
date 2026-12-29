import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/backup/data/backup_repository.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';
import 'package:financial_management/features/debts/data/credit_repository.dart';
import 'package:financial_management/features/debts/data/debt_check.dart';
import 'package:financial_management/features/debts/data/debt_repository.dart';
import 'package:financial_management/features/debts/domain/credit_math.dart';
import 'package:financial_management/features/debts/domain/debt_math.dart';
import 'package:financial_management/features/debts/domain/installment_plan.dart';
import 'package:financial_management/features/transactions/data/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shamsi_date/shamsi_date.dart';

DateTime day(int month, int d) {
  final date = Jalali(1405, month, d).toDateTime();
  return DateTime(date.year, date.month, date.day);
}

void main() {
  late AppDatabase db;
  late CreditRepository credit;
  late DebtRepository debts;
  late int service;
  final today = day(1, 10);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    credit = CreditRepository(db);
    debts = DebtRepository(db);
    await credit.save(name: 'اسنپ‌پی', limit: 4000);
    service = (await db.select(db.creditServices).getSingle()).id;
  });
  tearDown(() => db.close());

  Future<int> buy({
    int price = 7000,
    DateTime? date,
    DateTime? now,
    int? creditPart,
    int paidCount = 1,
    bool asExpense = true,
  }) => credit.buy(
    serviceId: service,
    name: 'کفش',
    price: price,
    date: date ?? today,
    now: now ?? today,
    creditPart: creditPart,
    paidCount: paidCount,
    asExpense: asExpense,
  );

  Future<List<TransactionEntry>> entries() =>
      db.select(db.transactionEntries).get();
  Future<List<Debt>> rows() => db.select(db.debts).get();
  Future<DebtState> state() async =>
      (await loadDebtStates(db, now: today)).single;
  Future<int> available([int limit = 4000]) async =>
      creditAvailable(limit, await loadDebtStates(db, now: today));
  Future<List<int>> planned() async => [
    for (final i in decodePlan((await rows()).single.installments!)) i.amount,
  ];

  test('a purchase over the credit is split, the rest in cash', () async {
    final id = await buy();
    expect(await planned(), [4000, 1000, 1000, 1000]);
    final debt = (await rows()).single;
    expect((debt.id, debt.serviceId, debt.cashPart, debt.total), (
      id,
      service,
      3000,
      7000,
    ));
    final entry = (await entries()).single;
    expect((entry.amount, entry.date, entry.debtId), (4000, today, id));
    final category = await (db.select(
      db.categories,
    )..where((c) => c.id.equals(entry.categoryId!))).getSingle();
    expect(category.name, 'اقساط');
    expect(await available(), 1000);
  });

  test('not kept as an expense, it is paid before, and backs up', () async {
    await buy(asExpense: false);
    expect(await entries(), isEmpty);
    expect((await rows()).single.paidBefore, 4000);
    expect(await available(), 1000);
    final data = await BackupRepository(db).read();
    final read = decodeBackup(encodeBackup(data, createdAt: today));
    expect(read.debts.single.paidBefore, 4000);
  });

  test('an undone first payment leaves no credit, not less', () async {
    await buy();
    await TransactionRepository(db).delete((await entries()).single.id);
    expect(await available(), 0);
  });

  test('a past purchase records each paid installment on its day', () async {
    await buy(date: day(1, 5), now: day(3, 5), paidCount: 3);
    expect(
      [for (final e in await entries()) (e.date, e.amount)],
      [(day(1, 5), 4000), (day(1, 31), 1000), (day(2, 31), 1000)],
    );
  });

  test('an installment still to come cannot be ticked', () async {
    await expectLater(buy(paidCount: 2), throwsArgumentError);
    await expectLater(buy(paidCount: 5), throwsArgumentError);
    expect(await rows(), isEmpty);
  });

  test('a future day or no credit is refused with nothing written', () async {
    Matcher refused(CreditRefusal reason) =>
        throwsA(isA<CreditError>().having((e) => e.reason, 'reason', reason));
    await expectLater(
      buy(date: day(1, 11)),
      refused(CreditRefusal.futureDate),
    );
    await credit.save(
      old: await db.select(db.creditServices).getSingle(),
      name: 'اسنپ‌پی',
      limit: 0,
    );
    await expectLater(buy(), refused(CreditRefusal.noCredit));
    expect(await rows(), isEmpty);
    expect(await entries(), isEmpty);
    // The user knows better what the service gave them that day.
    await buy(creditPart: 2000);
    expect((await rows()).single.cashPart, 5000);
  });

  test('paying a service purchase covers its rows in order', () async {
    final id = await buy(price: 4000, paidCount: 0);
    await debts.pay(id, amount: 2000, date: today);
    expect(await planned(), [1000, 1000, 1000, 1000]);
    expect((await state()).installmentCounts, (2, 4));
    await expectLater(
      debts.pay(id, amount: 2001, date: today),
      throwsA(
        isA<DebtError>().having((e) => e.reason, 'r', DebtRefusal.overpaid),
      ),
    );
  });

  test('without a service a payment still resizes its row', () async {
    await debts.savePurchase(
      name: 'گوشی',
      total: 0,
      date: today,
      plan: [(date: today, amount: 1000), (date: day(2, 31), amount: 1000)],
    );
    await debts.pay((await rows()).single.id, amount: 1500, date: today);
    expect(await planned(), [1500, 1000]);
  });

  test('paying this month records the late and the due one', () async {
    await buy(price: 4000, date: day(1, 10), paidCount: 0);
    final now = day(2, 3);
    final receipts = await credit.payMonth(service, now: now);
    expect(
      [for (final e in await entries()) (e.date, e.amount)],
      // Farvardin's two are late, Ordibehesht's is due.
      [(now, 1000), (now, 1000), (now, 1000)],
    );
    expect(receipts, hasLength(3));
    expect(await planned(), [1000, 1000, 1000, 1000]);
    await credit.undoPayments(receipts);
    expect(await entries(), isEmpty);
  });

  test('undoing a month works after one payment was deleted', () async {
    await buy(price: 4000, paidCount: 0);
    final receipts = await credit.payMonth(service, now: today);
    expect(receipts, hasLength(2));
    await TransactionRepository(db).delete(receipts.first.paymentId);
    await credit.undoPayments(receipts);
    expect(await entries(), isEmpty);
  });

  test('after the 16th only an unpaid first installment is due', () async {
    final date = day(1, 16);
    await buy(price: 1000, date: date, now: date, paidCount: 1);
    expect(await credit.payMonth(service, now: date), isEmpty);
    await buy(price: 1000, date: date, now: date, paidCount: 0);
    expect(await credit.payMonth(service, now: date), hasLength(1));
  });

  test('removing a purchase leaves nothing of it', () async {
    final id = await buy();
    await debts.pay(id, amount: 500, date: today);
    await credit.removePurchase(id);
    expect(await rows(), isEmpty);
    expect(await entries(), isEmpty);
  });

  test('deleting a service keeps its purchases and payments', () async {
    await buy();
    await credit.delete(service);
    expect(await db.select(db.creditServices).get(), isEmpty);
    expect((await rows()).single.serviceId, isNull);
    expect((await entries()).single.debtId, isNotNull);
  });

  test('only purchases can be joined to a service and taken out', () async {
    await debts.saveLoan(name: 'وام', total: 100, date: today);
    await debts.savePurchase(name: 'میز', total: 900, date: today);
    final all = await rows();
    await credit.attach(service, [for (final d in all) d.id]);
    Future<List<(DebtKind, int?)>> linked() async => [
      for (final d in await rows()) (d.kind, d.serviceId),
    ];
    expect(await linked(), [
      (DebtKind.loan, null),
      (DebtKind.purchase, service),
    ]);
    await credit.detach(all.last.id);
    expect(await linked(), [(DebtKind.loan, null), (DebtKind.purchase, null)]);
  });
}
