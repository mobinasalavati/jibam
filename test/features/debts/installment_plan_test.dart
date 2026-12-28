import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/backup/data/backup_repository.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';
import 'package:financial_management/features/debts/data/debt_check.dart';
import 'package:financial_management/features/debts/data/debt_repository.dart';
import 'package:financial_management/features/debts/domain/debt_math.dart';
import 'package:financial_management/features/debts/domain/installment_plan.dart';
import 'package:flutter_test/flutter_test.dart';

/// 1 Azar, 1 Dey and 1 Bahman 1405.
final plan = <Installment>[
  (date: DateTime(2026, 11, 22), amount: 100),
  (date: DateTime(2026, 12, 22), amount: 200),
  (date: DateTime(2027, 1, 21), amount: 300),
];

void main() {
  late AppDatabase db;
  late DebtRepository debts;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    debts = DebtRepository(db);
  });
  tearDown(() => db.close());

  Future<void> save([List<Installment>? rows]) => debts.savePurchase(
    name: 'اسنپ‌پی',
    total: 0,
    date: DateTime(2026, 11, 1),
    plan: rows ?? plan,
  );

  Future<DebtState> state([DateTime? now]) async =>
      (await loadDebtStates(db, now: now)).single;

  test('the total is the sum and the next one is the first unpaid', () async {
    await save([plan[2], plan[0], plan[1]]);
    // 6 Dey: Azar is late, Dey has passed too, Bahman is next month.
    var s = await state(DateTime(2026, 12, 27));
    expect((s.total, s.remaining), (600, 600));
    expect((s.nextDue, s.nextDueAmount), (plan[0].date, 100));
    expect((s.overdue, s.dueByMonthEnd), (300, 300));
    expect(s.installmentCounts, (3, 3));

    s = await state(DateTime(2026, 11, 1));
    expect((s.overdue, s.dueByMonthEnd), (0, 0));
    s = await state(DateTime(2026, 11, 22));
    expect((s.overdue, s.dueByMonthEnd), (0, 100));
  });

  test('a payment settles its installment with the amount paid', () async {
    await save();
    final id = (await state()).debt.id;

    await debts.pay(id, amount: 90, date: DateTime(2026, 11, 22));
    var s = await state();
    expect((s.total, s.paid, s.remaining), (590, 90, 500));
    expect((s.nextDue, s.nextDueAmount), (plan[1].date, 200));
    expect(s.installmentCounts, (2, 3));

    // More than was expected, too.
    await debts.pay(id, amount: 250, date: DateTime(2026, 12, 22));
    s = await state();
    expect((s.total, s.paid, s.nextDueAmount), (640, 340, 300));

    await debts.pay(id, amount: 300, date: DateTime(2027, 1, 21));
    s = await state();
    expect((s.remaining, s.nextDue), (0, null));
    await expectLater(
      debts.pay(id, amount: 1, date: DateTime(2027, 1, 22)),
      throwsA(isA<DebtError>()),
    );
  });

  test('editing replaces the installments, not below what was paid', () async {
    await save();
    final old = (await state()).debt;
    await debts.pay(old.id, amount: 100, date: DateTime(2026, 11, 22));

    await expectLater(
      debts.savePurchase(
        old: old,
        name: 'اسنپ‌پی',
        total: 0,
        date: old.date!,
        plan: [(date: plan[0].date, amount: 50)],
      ),
      throwsA(isA<DebtError>()),
    );
    await debts.savePurchase(
      old: old,
      name: 'اسنپ‌پی',
      total: 0,
      date: old.date!,
      plan: [...plan, (date: DateTime(2027, 2, 20), amount: 400)],
    );
    expect((await state()).total, 1000);
  });

  test('a backup keeps the installments', () async {
    await save();
    final repository = BackupRepository(db);
    final data = decodeBackup(
      encodeBackup(await repository.read(), createdAt: DateTime(2026)),
    );
    expect(data.debts.single.installments, encodePlan(plan));

    final broken = encodeBackup(
      await repository.read(),
      createdAt: DateTime(2026),
    ).replaceFirst('"total":600', '"total":601');
    expect(() => decodeBackup(broken), throwsA(isA<BackupFormatException>()));
  });
}
