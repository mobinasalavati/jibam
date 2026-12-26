import 'package:financial_management/core/calendar/jalali_month.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';
import 'package:financial_management/features/telegram/domain/report_text.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionEntry _entry(
  int id,
  int amount,
  TransactionType type,
  DateTime date, [
  int? categoryId,
]) => TransactionEntry(
  id: id,
  amount: amount,
  date: date,
  accountId: 1,
  categoryId: categoryId,
  note: '',
  type: type,
);

Category _category(int id, String name) => Category(
  id: id,
  name: name,
  icon: 'other',
  kind: CategoryKind.expense,
  isDefault: false,
);

void main() {
  final data = BackupData(
    accounts: const [
      Account(id: 1, name: 'نقد', type: AccountType.cash, openingBalance: 1000),
    ],
    categories: [_category(1, 'خوراکی'), _category(2, 'مسکن')],
    transactions: [
      _entry(1, 5000, TransactionType.income, DateTime(2026, 12, 23)),
      _entry(2, 300, TransactionType.expense, DateTime(2026, 12, 23), 1),
      _entry(3, 1200, TransactionType.expense, DateTime(2027, 1, 5), 2),
      // The next month: not part of the report.
      _entry(4, 999, TransactionType.expense, DateTime(2027, 1, 21), 1),
    ],
    recurring: const [],
  );
  const dey = JalaliMonth(1405, 10);

  test('summarises a month, largest category first', () {
    expect(buildReport(month: dey, data: data), '''
گزارش دی 1405 · Dec 2026 – Jan 2027
درآمد: 5,000 تومان
هزینه: 1,500 تومان
- مسکن: 1,200 تومان
- خوراکی: 300 تومان
موجودی کل پایان ماه: 4,500 تومان''');
  });

  test('a month to date stops at the given moment', () {
    expect(
      buildReport(month: dey, data: data, until: DateTime(2026, 12, 26)),
      '''
گزارش دی 1405 · Dec 2026 – Jan 2027 (تا 1405/10/05)
درآمد: 5,000 تومان
هزینه: 300 تومان
- خوراکی: 300 تومان
موجودی کل: 5,700 تومان''',
    );
  });

  test('an empty month is still reported', () {
    expect(
      buildReport(month: const JalaliMonth(1405, 1), data: data),
      contains('هزینه: 0 تومان'),
    );
  });
}
