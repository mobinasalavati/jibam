import 'dart:convert';

import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sample_backup.dart';

String encodedSample() =>
    encodeBackup(sampleBackup(), createdAt: DateTime(2026, 12, 26));

/// The sample backup as JSON with one change applied.
String broken(void Function(Map<String, dynamic> json) change) {
  final json = jsonDecode(encodedSample()) as Map<String, dynamic>;
  change(json);
  return jsonEncode(json);
}

Map<String, dynamic> row(Map<String, dynamic> json, String list, int index) =>
    (json[list] as List)[index] as Map<String, dynamic>;

void main() {
  test('round trip keeps ids, enums, nulls and lastGeneratedDate', () {
    final decoded = decodeBackup(encodedSample());
    final original = sampleBackup();

    expect(decoded.accounts, original.accounts);
    expect(decoded.categories, original.categories);
    expect(decoded.transactions, original.transactions);
    expect(decoded.recurring, original.recurring);
    expect(decoded.transactions[1].type, TransactionType.transfer);
    expect(decoded.transactions[1].categoryId, isNull);
  });

  test('round trip keeps investments and sales', () {
    final decoded = decodeBackup(encodedSample());

    expect(decoded.version, 13);
    expect(decoded.investments, sampleBackup().investments);
    expect(decoded.sales, sampleBackup().sales);
  });

  for (final version in [1, 2]) {
    test('a version $version file has no investments', () {
      final decoded = decodeBackup(
        broken(
          (j) => j
            ..['version'] = version
            ..remove('investments')
            ..remove('sales'),
        ),
      );

      expect(decoded.version, version);
      expect(decoded.investments, isEmpty);
      expect(decoded.sales, isEmpty);
    });
  }

  test('money added to a purchase is kept, and needs that purchase', () {
    expect(
      decodeBackup(encodedSample()).investmentTopUps,
      sampleBackup().investmentTopUps,
    );
    final older = broken(
      (j) => j
        ..['version'] = 6
        ..remove('investmentTopUps'),
    );
    expect(decodeBackup(older).investmentTopUps, isEmpty);
    expect(
      () => decodeBackup(
        broken((j) => row(j, 'investmentTopUps', 0)['investmentId'] = 999),
      ),
      throwsA(isA<BackupFormatException>()),
    );
  });

  test('gifts are kept, and a gift link needs its gift', () {
    expect(decodeBackup(encodedSample()).gifts, sampleBackup().gifts);
    final older = broken(
      (j) => j
        ..['version'] = 7
        ..remove('gifts'),
    );
    expect(decodeBackup(older).gifts, isEmpty);
    expect(
      () => decodeBackup(
        broken((j) => row(j, 'transactions', 0)['giftId'] = 999),
      ),
      throwsA(isA<BackupFormatException>()),
    );
  });

  test('the goal that counts the investments is kept', () {
    final flagged = broken((j) => row(j, 'goals', 0)['countsInvestments'] = true);
    expect(decodeBackup(flagged).goals.first.countsInvestments, isTrue);

    final older = broken((j) {
      j['version'] = 6;
      row(j, 'goals', 0).remove('countsInvestments');
    });
    expect(decodeBackup(older).goals.first.countsInvestments, isFalse);
  });

  test('version 4 round-trips debts, payments and links', () {
    final decoded = decodeBackup(encodedSample());

    expect(decoded.debts, sampleBackup().debts);
    expect(decoded.investmentPayments, sampleBackup().investmentPayments);
    expect(decoded.transactions, sampleBackup().transactions);
  });

  // The file the app has been writing until now.
  test('a version 3 file keeps its investments and sales', () {
    final decoded = decodeBackup(
      '{"version": 3, "createdAt": 0, '
      '"accounts": [{"id": 1, "name": "نقد", "type": 0, "openingBalance": 0}], '
      '"categories": [], '
      '"transactions": [{"id": 1, "amount": 5, "date": 0, "accountId": 1, '
      '"categoryId": null, "note": "", "type": 1, "toAccountId": null}], '
      '"recurring": [], "budgets": [], "goals": [], '
      '"investments": [{"id": 1, "amount": 900, "date": 0, "kind": 2, '
      '"coinType": 2, "coinSoot": null, "name": "", "quantity": 1, "note": ""}], '
      '"sales": [{"id": 1, "amount": 100, "date": 0, "kind": 2, '
      '"coinType": 2, "coinSoot": null, "name": "", "quantity": 1, "note": ""}]}',
    );

    expect(decoded.version, 3);
    expect(decoded.investments.single.amount, 900);
    expect(decoded.sales.single.amount, 100);
    expect(decoded.transactions.single.debtId, isNull);
    expect(decoded.debts, isEmpty);
    expect(decoded.investmentPayments, isEmpty);
  });

  test('a whole quantity written without a point is read', () {
    final decoded = decodeBackup(
      broken((j) => row(j, 'investments', 0)['quantity'] = 10),
    );

    expect(decoded.investments.first.quantity, 10.0);
  });

  test('round trips a part settled claim', () {
    final decoded = decodeBackup(encodedSample());
    expect(decoded.claims, sampleBackup().claims);
    expect(decoded.claimPayments, sampleBackup().claimPayments);
  });

  test('a version 4 file has no claims and keeps debts and investments', () {
    final decoded = decodeBackup(
      broken(
        (j) => j
          ..['version'] = 4
          ..remove('claims')
          ..remove('claimPayments'),
      ),
    );

    expect(decoded.claims, isEmpty);
    expect(decoded.claimPayments, isEmpty);
    expect(decoded.debts, sampleBackup().debts);
    expect(decoded.investments, sampleBackup().investments);
  });

  test('version 2 round trips budgets and goals', () {
    final decoded = decodeBackup(encodedSample());
    expect(decoded.budgets, sampleBackup().budgets);
    expect(decoded.goals, sampleBackup().goals);
  });

  test('a version 1 file has no budgets or goals', () {
    final decoded = decodeBackup(
      broken(
        (j) => j
          ..['version'] = 1
          ..remove('budgets')
          ..remove('goals'),
      ),
    );

    expect(decoded.version, 1);
    expect(decoded.budgets, isEmpty);
    expect(decoded.goals, isEmpty);
    expect(decoded.accounts, hasLength(2));
  });

  test('dates are stored as epoch seconds', () {
    final json = jsonDecode(encodedSample()) as Map<String, dynamic>;
    expect(
      row(json, 'transactions', 0)['date'],
      DateTime(2026, 12, 1, 14, 30).millisecondsSinceEpoch ~/ 1000,
    );
  });

  test('a leading byte order mark is accepted', () {
    expect(decodeBackup('\uFEFF${encodedSample()}').accounts, hasLength(2));
  });

  final invalid = <String, String>{
    'truncated text': '{',
    'not an object': '[]',
    'unknown version': broken((j) => j['version'] = 14),
    'zero quantity': broken((j) => row(j, 'sales', 0)['quantity'] = 0),
    'negative quantity': broken(
      (j) => row(j, 'investments', 0)['quantity'] = -1,
    ),
    'quantity as text': broken(
      (j) => row(j, 'investments', 0)['quantity'] = '10',
    ),
    'endless quantity': encodedSample().replaceFirst(
      RegExp(r'"quantity":10(\.0)?'),
      '"quantity":1e999',
    ),
    'half a coin': broken((j) => row(j, 'sales', 0)['quantity'] = 1.5),
    'sale without quantity': broken(
      (j) => row(j, 'sales', 0)['quantity'] = null,
    ),
    'zero investment amount': broken(
      (j) => row(j, 'investments', 0)['amount'] = 0,
    ),
    'duplicate investment id': broken(
      (j) => row(j, 'investments', 1)['id'] = 4,
    ),
    'budget for an unknown category': broken(
      (j) => row(j, 'budgets', 0)['categoryId'] = 99,
    ),
    'budget for an income category': broken(
      (j) => row(j, 'categories', 0)['kind'] = CategoryKind.income.index,
    ),
    'two budgets for a category': broken(
      (j) => (j['budgets'] as List).add(row(j, 'budgets', 0)),
    ),
    'zero limit': broken((j) => row(j, 'budgets', 0)['monthlyLimit'] = 0),
    'zero goal target': broken((j) => row(j, 'goals', 0)['targetAmount'] = 0),
    'negative saved amount': broken(
      (j) => row(j, 'goals', 0)['savedAmount'] = -1,
    ),
    'duplicate goal id': broken(
      (j) => (j['goals'] as List).add(row(j, 'goals', 0)),
    ),
    'missing list': broken((j) => j.remove('recurring')),
    'wrong field type': broken((j) => row(j, 'accounts', 0)['name'] = 5),
    'unknown account': broken(
      (j) => row(j, 'transactions', 0)['accountId'] = 99,
    ),
    'unknown destination account': broken(
      (j) => row(j, 'transactions', 1)['toAccountId'] = 99,
    ),
    'unknown category': broken(
      (j) => row(j, 'recurring', 0)['categoryId'] = 99,
    ),
    'enum out of range': broken((j) => row(j, 'accounts', 0)['type'] = 9),
    'zero amount': broken((j) => row(j, 'transactions', 0)['amount'] = 0),
    'recurring transfer': broken(
      (j) => row(j, 'recurring', 0)['type'] = TransactionType.transfer.index,
    ),
    'transfer without destination': broken(
      (j) => row(j, 'transactions', 1)['toAccountId'] = null,
    ),
    'duplicate id': broken((j) => row(j, 'accounts', 1)['id'] = 1),
  };

  invalid.addAll({
    'payment of a missing claim': broken(
      (j) => row(j, 'claimPayments', 0)['claimId'] = 99,
    ),
    'claim paid above its amount': broken(
      (j) => row(j, 'claimPayments', 0)['amount'] = 301,
    ),
    'claim of zero': broken((j) => row(j, 'claims', 0)['amount'] = 0),
    'claim payment of zero': broken(
      (j) => row(j, 'claimPayments', 0)['amount'] = 0,
    ),
    'claim without a name': broken((j) => row(j, 'claims', 0)['person'] = '  '),
    'unknown debt': broken((j) => row(j, 'transactions', 0)['debtId'] = 99),
    'payment of an unknown debt': broken(
      (j) => row(j, 'investmentPayments', 0)['debtId'] = 99,
    ),
    'debt on an unknown investment': broken(
      (j) => row(j, 'debts', 1)['investmentId'] = 99,
    ),
    'two debts on one investment': broken(
      (j) => (j['debts'] as List).add({...row(j, 'debts', 1), 'id': 13}),
    ),
    'a loan paid more than owed': broken(
      (j) => row(j, 'debts', 0)['total'] = 149,
    ),
    'a coin paid more than its price': broken(
      (j) => row(j, 'investmentPayments', 0)['amount'] = 4001,
    ),
    'zero installment': broken((j) => row(j, 'debts', 0)['monthly'] = 0),
    'installment without a date': broken(
      (j) => row(j, 'debts', 0)['firstDue'] = null,
    ),
    'date without an installment': broken(
      (j) => row(j, 'debts', 0)['monthly'] = null,
    ),
    'loan without a total': broken((j) => row(j, 'debts', 0)['total'] = null),
    'loan without a date': broken((j) => row(j, 'debts', 0)['date'] = null),
    'investment debt without an investment': broken(
      (j) => row(j, 'debts', 1)['investmentId'] = null,
    ),
    'negative paid before': broken(
      (j) => row(j, 'debts', 0)['paidBefore'] = -1,
    ),
    'zero payment': broken(
      (j) => row(j, 'investmentPayments', 0)['amount'] = 0,
    ),
    'duplicate debt id': broken((j) => row(j, 'debts', 1)['id'] = 11),
    'duplicate payment id': broken(
      (j) => (j['investmentPayments'] as List).add(
        row(j, 'investmentPayments', 0),
      ),
    ),
  });

  invalid.forEach((name, source) {
    test('rejects $name', () {
      expect(() => decodeBackup(source), throwsA(isA<BackupFormatException>()));
    });
  });
}
