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
    'unknown version': broken((j) => j['version'] = 2),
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
