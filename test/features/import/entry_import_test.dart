import 'dart:io';

import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/finance/finance_calculator.dart';
import 'package:financial_management/features/import/data/import_repository.dart';
import 'package:financial_management/features/import/domain/entry_import.dart';
import 'package:financial_management/features/import/domain/xlsx_reader.dart';
import 'package:flutter_test/flutter_test.dart';

const _header = ['تاریخ', 'مبلغ (تومان)', 'دسته', 'نوع', 'یادداشت'];

ParsedImport _parse(List<List<String>> rows) => parseImport([
  [_header, ...rows],
]);

void main() {
  test('the offered template opens and is empty', () {
    final bytes = File(
      'assets/templates/expenses-template.xlsx',
    ).readAsBytesSync();

    final parsed = parseImport(readXlsx(bytes));

    expect(parsed.rows, isEmpty);
    expect(parsed.errors, isEmpty);
  });

  test('a file that is not a spreadsheet is refused', () {
    expect(() => readXlsx([1, 2, 3]), throwsFormatException);
  });

  test('reads Jalali dates, Persian digits and separators', () {
    final row = _parse([
      ['۱۴۰۵/۷/۱۲', '۲۵۰٬۰۰۰', 'خوراکی', '', 'ناهار'],
    ]).rows.single;

    expect(row.date, DateTime(2026, 10, 4));
    expect(row.amount, 250000);
    expect(row.type, TransactionType.expense);
    expect(row.note, 'ناهار');
  });

  test('reads a date Excel stored as a number', () {
    final row = _parse([
      ['46299', '1000', 'قبض'],
    ]).rows.single;

    expect(row.date, DateTime(2026, 10, 4));
  });

  test('names the line of each row it cannot use', () {
    final parsed = _parse([
      ['1405/13/01', '10', 'قبض'],
      ['1405/07/01', 'abc', 'قبض'],
      [],
      ['1405/07/01', '10', ''],
      ['1405/07/01', '10', 'قبض', 'وام'],
    ]);

    expect(parsed.rows, isEmpty);
    expect([for (final e in parsed.errors) e.line], [2, 3, 5, 6]);
  });

  test('imports without changing the total balance', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = ImportRepository(db);
    final rows = _parse([
      ['1405/07/01', '100', 'خوراکی'],
      ['1405/07/01', '100', 'خوراکی'],
      ['1405/07/02', '500', 'قسط'],
      ['1405/07/03', '900', 'حقوق', 'درآمد'],
    ]).rows;

    expect(await repository.import(rows), 4);
    // The same file again adds nothing.
    expect(await repository.import(rows), 0);

    final accounts = await db.select(db.accounts).get();
    final entries = await db.select(db.transactionEntries).get();
    expect(accounts.single.name, historyAccountName);
    expect(entries, hasLength(4));
    expect(
      calculateTotalBalance(accounts: accounts, transactions: entries),
      0,
    );
    final names = [for (final c in await db.select(db.categories).get()) c.name];
    expect(names, contains('قسط'));
    expect(names.where((n) => n == 'خوراکی'), hasLength(1));
  });
}
