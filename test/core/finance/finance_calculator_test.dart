import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/finance/finance_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionEntry _tx({
  required int amount,
  required TransactionType type,
  required int accountId,
  int? toAccountId,
  int? categoryId,
  DateTime? date,
}) {
  return TransactionEntry(
    id: 0,
    amount: amount,
    date: date ?? DateTime(2026, 1, 15),
    accountId: accountId,
    categoryId: categoryId,
    note: '',
    type: type,
    toAccountId: toAccountId,
  );
}

void main() {
  group('calculateAccountBalance', () {
    test('adds income and subtracts expense for the given account', () {
      final balance = calculateAccountBalance(
        openingBalance: 1000,
        accountId: 1,
        transactions: [
          _tx(amount: 500, type: TransactionType.income, accountId: 1),
          _tx(amount: 200, type: TransactionType.expense, accountId: 1),
        ],
      );
      expect(balance, 1300);
    });

    test('subtracts a transfer from the source account and ignores unrelated accounts', () {
      final balance = calculateAccountBalance(
        openingBalance: 1000,
        accountId: 1,
        transactions: [
          _tx(
            amount: 300,
            type: TransactionType.transfer,
            accountId: 1,
            toAccountId: 2,
          ),
          _tx(amount: 999, type: TransactionType.expense, accountId: 99),
        ],
      );
      expect(balance, 700);
    });

    test('adds a transfer to the destination account', () {
      final balance = calculateAccountBalance(
        openingBalance: 0,
        accountId: 2,
        transactions: [
          _tx(
            amount: 300,
            type: TransactionType.transfer,
            accountId: 1,
            toAccountId: 2,
          ),
        ],
      );
      expect(balance, 300);
    });

    test(
      'returns the opening balance unchanged when there are no transactions',
      () {
        final balance = calculateAccountBalance(
          openingBalance: 1000,
          accountId: 1,
          transactions: [],
        );
        expect(balance, 1000);
      },
    );
  });

  group('calculateTotalBalance', () {
    test(
      'sums opening balances plus income minus expense, ignoring transfers',
      () {
        final total = calculateTotalBalance(
          accounts: [
            Account(
              id: 1,
              name: 'نقدی',
              type: AccountType.cash,
              openingBalance: 1000,
            ),
            Account(
              id: 2,
              name: 'بانک',
              type: AccountType.bank,
              openingBalance: 2000,
            ),
          ],
          transactions: [
            _tx(amount: 500, type: TransactionType.income, accountId: 1),
            _tx(amount: 200, type: TransactionType.expense, accountId: 2),
            _tx(
              amount: 300,
              type: TransactionType.transfer,
              accountId: 1,
              toAccountId: 2,
            ),
          ],
        );
        expect(total, 1000 + 2000 + 500 - 200);
      },
    );

    test(
      'returns the sum of opening balances when there are no transactions',
      () {
        final total = calculateTotalBalance(
          accounts: [
            Account(
              id: 1,
              name: 'نقدی',
              type: AccountType.cash,
              openingBalance: 1000,
            ),
            Account(
              id: 2,
              name: 'بانک',
              type: AccountType.bank,
              openingBalance: 2000,
            ),
          ],
          transactions: [],
        );
        expect(total, 3000);
      },
    );
  });

  group('calculateMonthlySummary', () {
    test('sums income and expense within the given month, excluding transfers and other months', () {
      final summary = calculateMonthlySummary(
        transactions: [
          _tx(
            amount: 1000,
            type: TransactionType.income,
            accountId: 1,
            date: DateTime(2026, 3, 5),
          ),
          _tx(
            amount: 400,
            type: TransactionType.expense,
            accountId: 1,
            date: DateTime(2026, 3, 20),
          ),
          _tx(
            amount: 999,
            type: TransactionType.transfer,
            accountId: 1,
            toAccountId: 2,
            date: DateTime(2026, 3, 20),
          ),
          _tx(
            amount: 5000,
            type: TransactionType.income,
            accountId: 1,
            date: DateTime(2026, 2, 1),
          ),
        ],
        year: 2026,
        month: 3,
      );
      expect(summary.totalIncome, 1000);
      expect(summary.totalExpense, 400);
    });

    test('returns zero income and expense when there are no transactions', () {
      final summary = calculateMonthlySummary(
        transactions: [],
        year: 2026,
        month: 3,
      );
      expect(summary.totalIncome, 0);
      expect(summary.totalExpense, 0);
    });
  });

  group('calculateCategoryTotals', () {
    test('sums expense amounts per category within the given month', () {
      final totals = calculateCategoryTotals(
        transactions: [
          _tx(
            amount: 100,
            type: TransactionType.expense,
            accountId: 1,
            categoryId: 1,
            date: DateTime(2026, 3, 1),
          ),
          _tx(
            amount: 50,
            type: TransactionType.expense,
            accountId: 1,
            categoryId: 1,
            date: DateTime(2026, 3, 2),
          ),
          _tx(
            amount: 200,
            type: TransactionType.expense,
            accountId: 1,
            categoryId: 2,
            date: DateTime(2026, 3, 3),
          ),
          _tx(
            amount: 999,
            type: TransactionType.income,
            accountId: 1,
            categoryId: 3,
            date: DateTime(2026, 3, 4),
          ),
          _tx(
            amount: 999,
            type: TransactionType.expense,
            accountId: 1,
            categoryId: 1,
            date: DateTime(2026, 4, 1),
          ),
        ],
        year: 2026,
        month: 3,
      );
      expect(totals, {1: 150, 2: 200});
    });

    test('returns an empty map when there are no transactions', () {
      final totals = calculateCategoryTotals(
        transactions: [],
        year: 2026,
        month: 3,
      );
      expect(totals, isEmpty);
    });

    test('excludes expense transactions with no category from the totals', () {
      final totals = calculateCategoryTotals(
        transactions: [
          _tx(
            amount: 100,
            type: TransactionType.expense,
            accountId: 1,
            categoryId: null,
            date: DateTime(2026, 3, 1),
          ),
          _tx(
            amount: 200,
            type: TransactionType.expense,
            accountId: 1,
            categoryId: 1,
            date: DateTime(2026, 3, 2),
          ),
        ],
        year: 2026,
        month: 3,
      );
      expect(totals, {1: 200});
    });
  });
}
