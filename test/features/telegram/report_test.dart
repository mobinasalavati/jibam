import 'dart:convert';

import 'package:financial_management/core/calendar/jalali_month.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';
import 'package:financial_management/features/telegram/domain/report_data.dart';
import 'package:financial_management/features/telegram/domain/report_pdf.dart';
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
  TestWidgetsFlutterBinding.ensureInitialized();

  final data = BackupData(
    accounts: const [
      Account(id: 1, name: 'نقد', type: AccountType.cash, openingBalance: 1000),
    ],
    categories: [_category(1, 'خوراکی'), _category(2, 'مسکن')],
    transactions: [
      _entry(1, 5000, TransactionType.income, DateTime(2026, 12, 23)),
      _entry(3, 1200, TransactionType.expense, DateTime(2027, 1, 5), 2),
      _entry(2, 300, TransactionType.expense, DateTime(2026, 12, 23), 1),
      // The next month: not part of the report.
      _entry(4, 999, TransactionType.expense, DateTime(2027, 1, 21), 1),
    ],
    recurring: const [],
  );
  const dey = JalaliMonth(1405, 10);

  test('summarises a month, largest category first', () {
    final report = buildReportData(month: dey, data: data);

    expect(report.title, 'گزارش دی 1405');
    expect((report.income, report.expense, report.balance), (5000, 1500, 4500));
    expect(
      [for (final c in report.categories) (c.name, c.amount, c.percent)],
      [('مسکن', 1200, 80), ('خوراکی', 300, 20)],
    );
    expect([for (final e in report.expenses) e.amount], [300, 1200]);
  });

  test('a month to date stops at the given moment', () {
    final report = buildReportData(
      month: dey,
      data: data,
      until: DateTime(2026, 12, 26),
    );

    expect(report.title, 'گزارش دی 1405 (تا 1405/10/05)');
    expect((report.expense, report.balance), (300, 5700));
  });

  test('a long month runs over several pages', () async {
    final many = BackupData(
      accounts: data.accounts,
      categories: data.categories,
      transactions: [
        for (var i = 1; i <= 100; i++)
          _entry(i, i, TransactionType.expense, DateTime(2026, 12, 23), 1),
      ],
      recurring: const [],
    );

    expect(
      drawReport(buildReportData(month: dey, data: many)).length,
      greaterThan(2),
    );
    final bytes = await buildReportPdf(month: dey, data: data);
    expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
  });

  test('an empty month is still reported', () async {
    final report = buildReportData(month: const JalaliMonth(1405, 1), data: data);

    expect(report.expense, 0);
    expect(drawReport(report), hasLength(1));
  });
}
