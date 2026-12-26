import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';

BackupData sampleBackup() => BackupData(
  accounts: const [
    Account(id: 1, name: 'نقدی', type: AccountType.cash, openingBalance: 100),
    Account(id: 2, name: 'بانک', type: AccountType.bank, openingBalance: 0),
  ],
  categories: const [
    Category(
      id: 40,
      name: 'خوراکی',
      icon: 'food',
      kind: CategoryKind.expense,
      isDefault: false,
    ),
  ],
  transactions: [
    TransactionEntry(
      id: 7,
      amount: 50,
      date: DateTime(2026, 12, 1, 14, 30),
      accountId: 1,
      categoryId: 40,
      note: 'ناهار',
      type: TransactionType.expense,
    ),
    TransactionEntry(
      id: 8,
      amount: 20,
      date: DateTime(2026, 12, 2),
      accountId: 1,
      note: '',
      type: TransactionType.transfer,
      toAccountId: 2,
    ),
  ],
  recurring: [
    RecurringTransaction(
      id: 3,
      amount: 900,
      accountId: 2,
      categoryId: 40,
      note: 'اجاره',
      type: TransactionType.expense,
      frequency: RecurrenceFrequency.monthly,
      startDate: DateTime(2026, 1, 15),
      lastGeneratedDate: DateTime(2026, 12, 15),
    ),
  ],
  budgets: const [Budget(categoryId: 40, monthlyLimit: 500, isFixed: true)],
  goals: [
    Goal(
      id: 6,
      name: 'خانه',
      targetAmount: 1000000,
      savedAmount: 10,
      targetDate: DateTime(2028, 3, 20),
    ),
  ],
);
