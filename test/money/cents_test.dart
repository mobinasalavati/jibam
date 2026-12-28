import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/utils/currency_format.dart';
import 'package:financial_management/core/widgets/amount_field.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';
import 'package:financial_management/features/import/domain/entry_import.dart';
import 'package:financial_management/features/outings/domain/outing_math.dart';
import 'package:financial_management/features/reports/presentation/report_charts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

String typed(String text, {String before = ''}) => const ThousandsFormatter()
    .formatEditUpdate(
      TextEditingValue(text: before),
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    )
    .text;

void main() {
  setUp(() => moneyScale = 100);
  tearDown(() => currencyUnit = CurrencyUnit.toman);

  group('writing and reading', () {
    test('whole amounts look as before', () {
      expect(formatNumber(500000), '5,000');
      expect(formatNumber(-500000), '-5,000');
      expect(parseAmount('5,000'), 500000);
    });

    test('cents are written with two digits', () {
      expect(formatNumber(1250), '12.50');
      expect(formatNumber(5), '0.05');
      expect(formatNumber(-50), '-0.50');
    });

    test('cents are read, also with the Persian mark', () {
      expect(parseAmount('12.5'), 1250);
      expect(parseAmount('۱۲٫۰۵'), 1205);
      expect(parseAmount('1,234.56'), 123456);
      expect(parseAmount('.5'), 50);
      expect(parseAmount(''), isNull);
      expect(parseAmount('.'), isNull);
    });

    test('toman takes decimals too', () {
      expect(typed('12.', before: '12'), '12.');
      expect(typed('12.5', before: '12.'), '12.5');
    });

    test('dollar takes up to two decimals while typing', () {
      currencyUnit = CurrencyUnit.dollar;
      expect(typed('12.', before: '12'), '12.');
      expect(typed('1234.5', before: '1,234.'), '1,234.5');
      expect(typed('12.567', before: '12.56'), '12.56');
      expect(typed('.', before: ''), '0.');
      // Some keyboards only offer a comma for the decimal point.
      expect(typed('12,', before: '12'), '12.');
    });

    test('the axis of a chart counts whole units', () {
      expect(compactNumber(250000000), '2.5M');
    });
  });

  group('sharing a cost', () {
    const cost = CostSplit(payer: 1, amount: 10000000, shares: {
      1: null,
      2: null,
      3: null,
    });

    test('toman is split in whole toman', () {
      expect(costShares([1, 2, 3], cost), {1: 3333400, 2: 3333300, 3: 3333300});
    });

    test('dollar is split to the cent', () {
      currencyUnit = CurrencyUnit.dollar;
      const ten = CostSplit(
        payer: 1,
        amount: 1000,
        shares: {1: null, 2: null, 3: null},
      );
      expect(costShares([1, 2, 3], ten), {1: 334, 2: 333, 3: 333});
    });
  });

  test('Excel amounts are stored in hundredths', () {
    List<List<String>> sheet(String amount) => [
      ['تاریخ', 'مبلغ', 'دسته', 'نوع', 'یادداشت'],
      ['1405/07/12', amount, 'خوراک', '', ''],
    ];
    expect(parseImport([sheet('5,000')]).rows.single.amount, 500000);
    expect(parseImport([sheet('12.5')]).rows.single.amount, 1250);
    expect(parseImport([sheet('12.345')]).rows, isEmpty);
    currencyUnit = CurrencyUnit.euro;
    expect(parseImport([sheet('12.34')]).rows.single.amount, 1234);
  });

  group('old data', () {
    Future<void> fill(AppDatabase db) async {
      final statements = [
        "INSERT INTO accounts (id, name, type, opening_balance) VALUES (90, 'x', 0, 7)",
        "INSERT INTO categories (id, name, icon, kind) VALUES (90, 'x', 'x', 0)",
        'INSERT INTO transaction_entries (amount, date, account_id, type) VALUES (50, 0, 90, 1)',
        'INSERT INTO recurring_transactions (amount, account_id, type, frequency, start_date, last_generated_date) VALUES (60, 90, 1, 2, 4000000000, 4000000000)',
        'INSERT INTO budgets (category_id, monthly_limit) VALUES (90, NULL)',
        "INSERT INTO goals (name, target_amount, saved_amount, target_date) VALUES ('g', 800, 90, 0)",
        'INSERT INTO claims (person, direction, amount, date) VALUES (\'a\', 0, 300, 0)',
        'INSERT INTO claim_payments (claim_id, amount, date) VALUES (1, 11, 0)',
        'INSERT INTO investments (amount, date, kind) VALUES (12, 0, 0)',
        'INSERT INTO investment_top_ups (investment_id, amount, date) VALUES (1, 13, 0)',
        'INSERT INTO investment_sales (amount, date, kind, quantity) VALUES (14, 0, 0, 2.5)',
        "INSERT INTO gifts (person, title, source, amount) VALUES ('a', 'b', 2, 15)",
        'INSERT INTO debts (kind, total, paid_before, monthly) VALUES (0, 16, 17, 18)',
        'INSERT INTO investment_payments (debt_id, amount, date) VALUES (1, 19, 0)',
        'INSERT INTO outing_costs (outing_id, payer_id, amount) VALUES (1, 1, 20)',
        'INSERT INTO outing_shares (cost_id, person_id, amount) VALUES (1, 1, 21)',
      ];
      await db.customStatement('PRAGMA foreign_keys = OFF');
      for (final statement in statements) {
        await db.customStatement(statement);
      }
    }

    Future<int?> one(AppDatabase db, String sql) async =>
        (await db.customSelect(sql).getSingle()).read<int?>('v');

    test('upgrading multiplies every amount once', () async {
      final dir = Directory.systemTemp.createTempSync('jibam');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/db.sqlite');

      var db = AppDatabase(NativeDatabase(file));
      await fill(db);
      await db.customStatement('PRAGMA user_version = 11');
      await db.close();

      for (var open = 0; open < 2; open++) {
        db = AppDatabase(NativeDatabase(file));
        expect(await one(db, 'SELECT opening_balance v FROM accounts WHERE id = 90'), 700);
        expect(await one(db, 'SELECT amount v FROM transaction_entries'), 5000);
        expect(await one(db, 'SELECT amount v FROM recurring_transactions'), 6000);
        expect(await one(db, 'SELECT monthly_limit v FROM budgets'), isNull);
        expect(await one(db, 'SELECT target_amount v FROM goals'), 80000);
        expect(await one(db, 'SELECT saved_amount v FROM goals'), 9000);
        expect(await one(db, 'SELECT amount v FROM claims'), 30000);
        for (final (column, table, value) in [
          ('amount', 'claim_payments', 1100),
          ('amount', 'investments', 1200),
          ('amount', 'investment_top_ups', 1300),
          ('amount', 'investment_sales', 1400),
          ('amount', 'gifts', 1500),
          ('total', 'debts', 1600),
          ('paid_before', 'debts', 1700),
          ('monthly', 'debts', 1800),
          ('amount', 'investment_payments', 1900),
          ('amount', 'outing_costs', 2000),
          ('amount', 'outing_shares', 2100),
        ]) {
          expect(await one(db, 'SELECT $column v FROM $table'), value,
              reason: '$table.$column');
        }
        await db.close();
      }
    });

    test('a version 10 backup is multiplied, a new one is not', () {
      final old = jsonEncode({
        'version': 10,
        'createdAt': 0,
        'accounts': [
          {'id': 1, 'name': 'x', 'type': 0, 'openingBalance': 7},
        ],
        'categories': <Object>[],
        for (final list in [
          'transactions', 'recurring', 'budgets', 'goals', 'investments',
          'sales', 'investmentTopUps', 'gifts', 'debts', 'investmentPayments',
          'claims', 'claimPayments', 'outings', 'outingPeople', 'outingCosts',
          'outingShares',
        ])
          list: <Object>[],
      });
      final data = decodeBackup(old);
      expect(data.accounts.single.openingBalance, 700);

      final again = decodeBackup(encodeBackup(data, createdAt: DateTime(2026)));
      expect(again.version, 12);
      expect(again.accounts.single.openingBalance, 700);
    });
  });
}
