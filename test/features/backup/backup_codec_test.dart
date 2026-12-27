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

    expect(decoded.version, 3);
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

  test('a whole quantity written without a point is read', () {
    final decoded = decodeBackup(
      broken((j) => row(j, 'investments', 0)['quantity'] = 10),
    );

    expect(decoded.investments.first.quantity, 10.0);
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
    'unknown version': broken((j) => j['version'] = 4),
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
    'wrong field type': broken(
      (j) => row(j, 'accounts', 0)['name'] = 5,
    ),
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

  invalid.forEach((name, source) {
    test('rejects $name', () {
      expect(
        () => decodeBackup(source),
        throwsA(isA<BackupFormatException>()),
      );
    });
  });
}
