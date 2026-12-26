import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/accounts/data/account_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('an account a recurring rule uses cannot be deleted', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = AccountRepository(db);
    final id = await repository.add(
      name: 'کیف',
      type: AccountType.cash,
      openingBalance: 0,
    );
    final category = (await db.select(db.categories).get()).first;
    await db
        .into(db.recurringTransactions)
        .insert(
          RecurringTransactionsCompanion.insert(
            amount: 100,
            accountId: id,
            categoryId: Value(category.id),
            type: TransactionType.expense,
            frequency: RecurrenceFrequency.monthly,
            startDate: DateTime(2026, 1, 1),
            lastGeneratedDate: DateTime(2026, 1, 1),
          ),
        );

    await expectLater(repository.delete(id), throwsStateError);
    expect(await db.select(db.accounts).get(), hasLength(1));
  });
}
