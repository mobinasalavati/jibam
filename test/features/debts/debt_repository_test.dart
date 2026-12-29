import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/debts/data/debt_check.dart';
import 'package:financial_management/features/debts/data/debt_repository.dart';
import 'package:financial_management/features/debts/domain/debt_math.dart';
import 'package:financial_management/features/investments/data/investment_repository.dart';
import 'package:financial_management/features/transactions/data/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shamsi_date/shamsi_date.dart';

DateTime day(int month, int d) {
  final date = Jalali(1405, month, d).toDateTime();
  return DateTime(date.year, date.month, date.day);
}

Matcher refused(DebtRefusal reason) =>
    throwsA(isA<DebtError>().having((e) => e.reason, 'reason', reason));

void main() {
  late AppDatabase db;
  late DebtRepository debts;
  late InvestmentRepository investments;
  late TransactionRepository transactions;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    debts = DebtRepository(db);
    investments = InvestmentRepository(db);
    transactions = TransactionRepository(db);
  });
  tearDown(() => db.close());

  Future<Debt> onlyDebt() => db.select(db.debts).getSingle();
  Future<List<TransactionEntry>> entries() =>
      db.select(db.transactionEntries).get();
  Future<DebtState> state() async =>
      (await loadDebtStates(db, now: day(1, 1))).single;
  Future<String> categoryName(int? id) async => (await (db.select(
    db.categories,
  )..where((c) => c.id.equals(id!))).getSingle()).name;

  Future<Debt> loan({int total = 60, int paidBefore = 0, Schedule? schedule}) async {
    await debts.saveLoan(
      name: 'وام بانک',
      total: total,
      date: day(1, 1),
      paidBefore: paidBefore,
      schedule: schedule,
    );
    return onlyDebt();
  }

  test('renaming a purchase renames the payments that carried its name', () async {
    Future<void> save(String name, [Debt? old]) => debts.savePurchase(
      old: old,
      name: name,
      total: 100,
      date: day(1, 1),
      paidBefore: old == null ? 10 : old.paidBefore,
      recordPaidAsExpense: true,
    );
    await save('یخچال');
    final debt = await onlyDebt();
    await debts.pay(debt.id, amount: 20, date: day(1, 2));
    await debts.pay(debt.id, amount: 30, date: day(1, 3), note: 'دستی نوشته');

    await save('یخچال ساید', await onlyDebt());

    expect(
      [for (final e in await entries()) e.note]..sort(),
      ['دستی نوشته', 'یخچال ساید', 'یخچال ساید']..sort(),
    );
  });

  InvestmentsCompanion coin({int amount = 60, int? id}) =>
      InvestmentsCompanion.insert(
        id: id == null ? const Value.absent() : Value(id),
        amount: amount,
        date: day(1, 1),
        kind: InvestmentKind.coin,
        coinType: const Value(CoinType.half),
        quantity: const Value(1),
      );

  Future<Debt> coinDebt({int paidBefore = 0, Schedule? schedule}) async {
    await investments.savePurchase(
      coin(),
      installments: (paidBefore: paidBefore, schedule: schedule),
    );
    return onlyDebt();
  }

  test('paying a loan adds an expense in اقساط linked to it', () async {
    final debt = await loan();
    await debts.pay(debt.id, amount: 15, date: day(2, 1));

    final entry = (await entries()).single;
    expect((entry.amount, entry.debtId, entry.type), (15, debt.id, TransactionType.expense));
    expect(entry.note, 'وام بانک');
    expect(await categoryName(entry.categoryId), 'اقساط');
    expect((await state()).remaining, 45);
  });

  test('paying an installment coin is not an expense', () async {
    final debt = await coinDebt();
    await debts.pay(debt.id, amount: 15, date: day(2, 1), note: '');

    expect(await entries(), isEmpty);
    final payment = (await db.select(db.investmentPayments).get()).single;
    expect((payment.amount, payment.note), (15, 'نیم سکه'));
  });

  test('paying more than what is left is refused and changes nothing', () async {
    final debt = await loan(paidBefore: 50);
    await expectLater(debts.pay(debt.id, amount: 11, date: day(2, 1)), refused(DebtRefusal.overpaid));
    expect(await entries(), isEmpty);
  });

  test('raising a linked transaction past the debt is refused', () async {
    final debt = await loan();
    await debts.pay(debt.id, amount: 15, date: day(2, 1));
    final entry = (await entries()).single;

    await expectLater(transactions.update(entry.copyWith(amount: 61)), refused(DebtRefusal.overpaid));
    expect((await entries()).single.amount, 15);
  });

  test('a transaction can be added to a debt, within what is left', () async {
    final debt = await loan();
    final account = await db
        .into(db.accounts)
        .insert(AccountsCompanion.insert(name: 'نقد', type: AccountType.cash));
    Future<int> add(int amount) => transactions.add(
      amount: amount,
      date: day(2, 1),
      accountId: account,
      type: TransactionType.expense,
      debtId: debt.id,
    );
    await add(60);
    await expectLater(add(1), refused(DebtRefusal.overpaid));
    expect(await entries(), hasLength(1));
  });

  test('lowering a total or a coin price below what was paid is refused', () async {
    final debt = await coinDebt(paidBefore: 40);
    await expectLater(
      investments.savePurchase(coin(amount: 39, id: debt.investmentId), installments: (paidBefore: 40, schedule: null)),
      refused(DebtRefusal.overpaid),
    );
    expect((await db.select(db.investments).get()).single.amount, 60);
  });

  test('the first schedule marks the payments made before it', () async {
    final debt = await loan();
    await debts.pay(debt.id, amount: 15, date: day(2, 1));
    await debts.saveLoan(
      old: debt, name: debt.name, total: 60, date: day(1, 1),
      schedule: (monthly: 10, firstDue: day(3, 1)),
    );
    expect((await entries()).single.beforeSchedule, isTrue);
    expect((await state()).nextDue, day(3, 1));
  });

  test('renaming a debt keeps its due dates', () async {
    final debt = await loan(schedule: (monthly: 10, firstDue: day(3, 1)));
    await debts.pay(debt.id, amount: 10, date: day(3, 1));
    final next = (await state()).formDue!;
    expect(next, day(4, 1));

    await debts.saveLoan(
      old: await onlyDebt(), name: 'نام نو', total: 60, date: day(1, 1),
      schedule: (monthly: 10, firstDue: next),
    );

    expect((await onlyDebt()).firstDue, day(3, 1));
    expect((await entries()).single.beforeSchedule, isNull);
  });

  test('changing the installment amount marks payments and restarts', () async {
    final debt = await loan(schedule: (monthly: 10, firstDue: day(3, 1)));
    await debts.pay(debt.id, amount: 10, date: day(3, 1));

    await debts.saveLoan(
      old: await onlyDebt(), name: debt.name, total: 60, date: day(1, 1),
      schedule: (monthly: 20, firstDue: day(4, 1)),
    );

    expect((await entries()).single.beforeSchedule, isTrue);
    final s = await state();
    expect((s.nextDue, s.nextDueAmount), (day(4, 1), 20));
  });

  test('an empty schedule removes it', () async {
    final debt = await loan(schedule: (monthly: 10, firstDue: day(3, 1)));
    await debts.saveLoan(old: debt, name: debt.name, total: 60, date: day(1, 1));
    final saved = await onlyDebt();
    expect((saved.monthly, saved.firstDue), (null, null));
  });

  test('a settled debt with a schedule can be renamed', () async {
    final debt = await loan(schedule: (monthly: 60, firstDue: day(3, 1)));
    await debts.pay(debt.id, amount: 60, date: day(3, 1));
    final s = await state();
    await debts.saveLoan(
      old: s.debt, name: 'تمام', total: 60, date: day(1, 1),
      schedule: (monthly: 60, firstDue: s.formDue!),
    );
    expect((await onlyDebt()).name, 'تمام');
    expect((await entries()).single.beforeSchedule, isNull);
  });

  test('a received loan is an income in وام, not linked to it', () async {
    await debts.saveLoan(name: 'وام', total: 60, date: day(1, 1), received: 50);
    final entry = (await entries()).single;
    expect((entry.amount, entry.type, entry.debtId), (50, TransactionType.income, null));
    expect(await categoryName(entry.categoryId), 'وام');

    await debts.saveLoan(name: 'وام دو', total: 60, date: day(1, 1), received: 50);
    final categories = await db.select(db.categories).get();
    expect(categories.where((c) => c.name == 'وام'), hasLength(1));
  });

  test('the first payment of a purchase can be recorded as an expense', () async {
    await debts.savePurchase(
      name: 'گوشی', total: 60, date: day(1, 1), paidBefore: 20,
      recordPaidAsExpense: true,
      schedule: (monthly: 10, firstDue: day(2, 1)),
    );
    expect((await onlyDebt()).paidBefore, 0);
    final entry = (await entries()).single;
    expect((entry.amount, entry.beforeSchedule, entry.debtId), (20, true, (await onlyDebt()).id));
    final s = await state();
    expect((s.remaining, s.nextDueAmount), (40, 10));
  });

  test('deleting a debt keeps its transactions, unlinked', () async {
    final debt = await loan();
    await debts.pay(debt.id, amount: 15, date: day(2, 1));
    await debts.delete(debt.id);
    expect(await db.select(db.debts).get(), isEmpty);
    final entry = (await entries()).single;
    expect((entry.amount, entry.debtId, entry.beforeSchedule), (15, null, null));
  });

  test('deleting an investment debt directly is refused', () async {
    final debt = await coinDebt();
    await expectLater(debts.delete(debt.id), refused(DebtRefusal.wrongKind));
    await expectLater(
      debts.saveLoan(old: debt, name: 'x', total: 60, date: day(1, 1)),
      refused(DebtRefusal.wrongKind),
    );
  });

  test('deleting the investment removes its debt and payments', () async {
    final debt = await coinDebt();
    await debts.pay(debt.id, amount: 15, date: day(2, 1));
    await investments.deletePurchase(debt.investmentId!);
    expect(await db.select(db.debts).get(), isEmpty);
    expect(await db.select(db.investmentPayments).get(), isEmpty);
  });

  test('installments can be turned off only without payments', () async {
    final debt = await coinDebt();
    await debts.pay(debt.id, amount: 15, date: day(2, 1));
    await expectLater(
      investments.savePurchase(coin(id: debt.investmentId)),
      refused(DebtRefusal.hasPayments),
    );
    await debts.deleteInvestmentPayment((await db.select(db.investmentPayments).getSingle()).id);
    await investments.savePurchase(coin(id: debt.investmentId));
    expect(await db.select(db.debts).get(), isEmpty);
  });

  test('an installment payment can be changed within the price', () async {
    final debt = await coinDebt();
    await debts.pay(debt.id, amount: 15, date: day(2, 1));
    final payment = await db.select(db.investmentPayments).getSingle();
    await debts.updateInvestmentPayment(payment.copyWith(amount: 60));
    await expectLater(
      debts.updateInvestmentPayment(payment.copyWith(amount: 61)),
      refused(DebtRefusal.overpaid),
    );
    expect((await state()).remaining, 0);
  });

  for (final (side, create) in [
    ('the debt side', () => loan()),
    ('the investment side', () => coinDebt()),
  ]) {
    test('a recurring اقساط expense is noted, from $side', () async {
      final account = await db
          .into(db.accounts)
          .insert(AccountsCompanion.insert(name: 'نقد', type: AccountType.cash));
      final category = (await db.select(db.categories).get()).firstWhere((c) => c.name == 'اقساط');
      await db.into(db.recurringTransactions).insert(
        RecurringTransactionsCompanion.insert(
          amount: 5, accountId: account, categoryId: Value(category.id),
          type: TransactionType.expense, frequency: RecurrenceFrequency.monthly,
          startDate: day(1, 1), lastGeneratedDate: day(1, 1),
        ),
      );
      await create();
      expect((await db.select(db.notices).get()).single.key, installmentNotice);
    });
  }

  test('a negative amount already paid is never saved', () async {
    await expectLater(
      loan(paidBefore: -5),
      refused(DebtRefusal.negative),
    );
    await expectLater(
      debts.savePurchase(
        name: 'گوشی',
        total: 60,
        date: day(1, 1),
        paidBefore: -5,
      ),
      refused(DebtRefusal.negative),
    );
    await expectLater(
      investments.savePurchase(
        InvestmentsCompanion.insert(
          amount: 900,
          date: day(1, 1),
          kind: InvestmentKind.coin,
          coinType: const Value(CoinType.half),
        ),
        installments: (paidBefore: -5, schedule: null),
      ),
      refused(DebtRefusal.negative),
    );
    expect(await db.select(db.debts).get(), isEmpty);
    expect(await db.select(db.investments).get(), isEmpty);
  });

  Future<Debt> phone() async {
    await debts.savePurchase(
      name: 'گوشی',
      total: 2000,
      date: day(1, 1),
      plan: [
        (date: day(2, 1), amount: 1000),
        (date: day(3, 1), amount: 1000),
      ],
    );
    return onlyDebt();
  }

  test('undoing a loan payment brings back what remains', () async {
    final debt = await loan();
    final receipt = await debts.pay(debt.id, amount: 20, date: day(1, 2));

    await debts.undoPay(receipt);
    await debts.undoPay(receipt);

    expect(await entries(), isEmpty);
    expect((await state()).remaining, 60);
  });

  test('undoing a payment restores the expected installment', () async {
    final debt = await phone();
    final receipt = await debts.pay(debt.id, amount: 100, date: day(1, 2));

    await debts.undoPay(receipt);

    expect((await state()).remaining, 2000);
    expect((await onlyDebt()).installments, debt.installments);
    expect((await onlyDebt()).total, 2000);
  });

  test('a plan edited since the payment is kept', () async {
    final debt = await phone();
    final receipt = await debts.pay(debt.id, amount: 100, date: day(1, 2));
    await debts.savePurchase(
      old: await onlyDebt(),
      name: 'گوشی',
      total: 700,
      date: day(1, 1),
      plan: [(date: day(2, 1), amount: 700)],
    );

    await debts.undoPay(receipt);

    expect((await onlyDebt()).total, 700);
    expect(await entries(), isEmpty);
  });

  test('a loan total changed since the payment is kept', () async {
    final debt = await loan();
    final receipt = await debts.pay(debt.id, amount: 20, date: day(1, 2));
    await debts.saveLoan(
      old: await onlyDebt(),
      name: 'وام بانک',
      total: 90,
      date: day(1, 1),
    );

    await debts.undoPay(receipt);

    expect((await onlyDebt()).total, 90);
  });

  test('undoing an investment installment removes its row', () async {
    final debt = await coinDebt();
    final receipt = await debts.pay(debt.id, amount: 20, date: day(1, 2));

    await debts.undoPay(receipt);

    expect(await db.select(db.investmentPayments).get(), isEmpty);
  });
}
