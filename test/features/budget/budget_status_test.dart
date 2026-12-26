import 'package:financial_management/core/calendar/jalali_month.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/budget/domain/budget_status.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionEntry entry(
  int amount, {
  TransactionType type = TransactionType.expense,
  DateTime? date,
}) => TransactionEntry(
  id: amount,
  amount: amount,
  date: date ?? DateTime(2026, 12, 26),
  accountId: 1,
  categoryId: 1,
  note: '',
  type: type,
);

void main() {
  const dey = JalaliMonth(1405, 10);

  BudgetStatus status(int spent, {bool fixed = false, int limit = 1000}) =>
      budgetStatuses(
        budgets: [
          Budget(categoryId: 1, monthlyLimit: limit, isFixed: fixed),
        ],
        transactions: [entry(spent)],
        month: dey,
      ).single;

  test('notice from 80 percent through 100, over above it', () {
    expect(status(799).level, BudgetLevel.ok);
    expect(status(800).level, BudgetLevel.notice);
    expect(status(1000).level, BudgetLevel.notice);
    expect(status(1001).level, BudgetLevel.over);
  });

  test('a fixed category only warns above the limit', () {
    expect(status(1000, fixed: true).level, BudgetLevel.ok);
    expect(status(1001, fixed: true).level, BudgetLevel.over);
  });

  test('very large amounts stay exact', () {
    const limit = 1000000000000;
    expect(status(limit + 1, limit: limit).level, BudgetLevel.over);
    expect(status(limit, limit: limit).level, BudgetLevel.notice);
  });

  test('transfers, other months and rows without a limit are ignored', () {
    final statuses = budgetStatuses(
      budgets: const [
        Budget(categoryId: 1, monthlyLimit: 1000, isFixed: false),
        Budget(categoryId: 2, isFixed: true),
      ],
      transactions: [
        entry(10),
        entry(20, type: TransactionType.transfer),
        entry(30, date: DateTime(2026, 12, 21)),
      ],
      month: dey,
    );

    expect(statuses.single.spent, 10);
  });

  test('total overspend adds only the excess', () {
    expect(
      totalOverspend(const [
        BudgetStatus(1, 1200, 1000, BudgetLevel.over),
        BudgetStatus(2, 10, 1000, BudgetLevel.ok),
        BudgetStatus(3, 501, 500, BudgetLevel.over),
      ]),
      201,
    );
  });
}
