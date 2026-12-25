import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/recurring/data/recurring_repository.dart';
import 'package:financial_management/features/recurring/domain/recurring_generation_service.dart';
import 'package:financial_management/features/transactions/data/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late RecurringRepository recurringRepository;
  late RecurringGenerationService service;
  late int accountId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    recurringRepository = RecurringRepository(db);
    service = RecurringGenerationService(
      db,
      recurringRepository,
      TransactionRepository(db),
    );
    accountId = await db
        .into(db.accounts)
        .insert(AccountsCompanion.insert(name: 'Cash', type: AccountType.cash));
  });

  tearDown(() async {
    await db.close();
  });

  test('inserts one transaction per due occurrence and advances lastGeneratedDate to the last one', () async {
    await recurringRepository.add(
      amount: 1000,
      accountId: accountId,
      type: TransactionType.expense,
      frequency: RecurrenceFrequency.daily,
      startDate: DateTime(2026, 1, 1),
    );

    await service.generateDueTransactions(asOf: DateTime(2026, 1, 4));

    final transactions = await db.select(db.transactionEntries).get();
    expect(transactions.length, 3);
    expect(transactions.map((t) => t.date).toSet(), {
      DateTime(2026, 1, 2),
      DateTime(2026, 1, 3),
      DateTime(2026, 1, 4),
    });

    final recurring = (await recurringRepository.getAll()).single;
    expect(recurring.lastGeneratedDate, DateTime(2026, 1, 4));
  });

  test('calling generateDueTransactions twice with the same asOf does not duplicate transactions', () async {
    await recurringRepository.add(
      amount: 500,
      accountId: accountId,
      type: TransactionType.income,
      frequency: RecurrenceFrequency.daily,
      startDate: DateTime(2026, 1, 1),
    );

    final asOf = DateTime(2026, 1, 3);
    await service.generateDueTransactions(asOf: asOf);
    await service.generateDueTransactions(asOf: asOf);

    final transactions = await db.select(db.transactionEntries).get();
    expect(transactions.length, 2);
  });

  test('two concurrent runs insert each occurrence once', () async {
    await recurringRepository.add(
      amount: 500,
      accountId: accountId,
      type: TransactionType.expense,
      frequency: RecurrenceFrequency.daily,
      startDate: DateTime(2026, 1, 1),
    );

    final asOf = DateTime(2026, 1, 3);
    await Future.wait([
      service.generateDueTransactions(asOf: asOf),
      service.generateDueTransactions(asOf: asOf),
    ]);

    expect(await db.select(db.transactionEntries).get(), hasLength(2));
  });
}
