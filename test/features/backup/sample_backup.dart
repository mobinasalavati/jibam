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
      debtId: 11,
      beforeSchedule: true,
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
      startIsDue: false,
    ),
  ],
  investments: [
    Investment(
      id: 4,
      amount: 5000,
      date: DateTime(2026, 11, 1),
      kind: InvestmentKind.coin,
      coinType: CoinType.parsian,
      coinSoot: 200,
      name: '',
      quantity: 10,
      note: 'سکه',
    ),
    Investment(
      id: 5,
      amount: 700,
      date: DateTime(2026, 11, 2),
      kind: InvestmentKind.currency,
      name: 'دلار',
      note: '',
    ),
  ],
  sales: [
    InvestmentSale(
      id: 2,
      amount: 900,
      date: DateTime(2026, 12, 3),
      kind: InvestmentKind.coin,
      coinType: CoinType.parsian,
      coinSoot: 200,
      name: '',
      quantity: 2,
      note: 'سفر',
    ),
  ],
  debts: [
    Debt(
      cashPart: 0,
      id: 11,
      kind: DebtKind.loan,
      name: 'وام بانک',
      total: 1000,
      date: DateTime(2026, 10, 1),
      paidBefore: 100,
      monthly: 50,
      firstDue: DateTime(2026, 11, 1),
    ),
    const Debt(
      cashPart: 0,
      id: 12,
      kind: DebtKind.investment,
      name: '',
      paidBefore: 1000,
      investmentId: 4,
    ),
  ],
  investmentPayments: [
    InvestmentPayment(
      id: 9,
      debtId: 12,
      amount: 1500,
      date: DateTime(2026, 12, 1),
      note: 'سکه',
    ),
  ],
  claims: [
    Claim(
      id: 21,
      person: 'علی',
      direction: ClaimDirection.theyOwe,
      amount: 300,
      date: DateTime(2026, 12, 4),
      note: 'شام',
    ),
  ],
  claimPayments: [
    ClaimPayment(id: 31, claimId: 21, amount: 100, date: DateTime(2026, 12, 5)),
  ],
  gifts: [
    Gift(
      id: 15,
      person: 'مریم',
      title: 'عطر',
      source: GiftSource.earlier,
      name: '',
      occasion: '',
      toInvestments: false,
    ),
  ],
  investmentTopUps: [
    InvestmentTopUp(
      id: 9,
      investmentId: 4,
      amount: 50,
      date: DateTime(2026, 12, 6),
    ),
  ],
  budgets: const [Budget(categoryId: 40, monthlyLimit: 500, isFixed: true)],
  goals: [
    Goal(
      isBig: true,
      stars: 1,
      id: 6,
      name: 'خانه',
      targetAmount: 1000000,
      savedAmount: 10,
      countsInvestments: false,
      salePending: false,
      targetDate: DateTime(2028, 3, 20),
    ),
  ],
);
