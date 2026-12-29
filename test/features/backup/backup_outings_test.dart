import 'dart:convert';

import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/backup/data/backup_repository.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sample_backup.dart';

final date = DateTime(2026, 12, 6);

/// The sample with one outing: من paid 200 for من and سارا.
BackupData outingBackup() {
  final base = sampleBackup();
  return BackupData(
    accounts: base.accounts,
    categories: base.categories,
    transactions: [
      ...base.transactions,
      TransactionEntry(
        id: 9,
        amount: 100,
        date: date,
        accountId: 1,
        categoryId: 40,
        note: 'شام',
        type: TransactionType.expense,
        outingId: 51,
      ),
    ],
    recurring: base.recurring,
    budgets: base.budgets,
    goals: base.goals,
    investments: base.investments,
    sales: base.sales,
    debts: base.debts,
    investmentPayments: base.investmentPayments,
    claims: [
      ...base.claims,
      Claim(
        id: 22,
        person: 'سارا',
        direction: ClaimDirection.theyOwe,
        amount: 100,
        date: date,
        note: 'شام',
        outingPersonId: 62,
      ),
    ],
    claimPayments: base.claimPayments,
    outings: [Outing(id: 51, title: 'شام', date: date, categoryId: 40)],
    outingPeople: const [
      OutingPerson(id: 61, outingId: 51, name: 'من', isMe: true),
      OutingPerson(id: 62, outingId: 51, name: 'سارا', isMe: false),
    ],
    outingCosts: const [
      OutingCost(id: 71, outingId: 51, payerId: 61, amount: 200, note: ''),
    ],
    outingShares: const [
      OutingShare(id: 81, costId: 71, personId: 61),
      OutingShare(id: 82, costId: 71, personId: 62),
    ],
  );
}

void main() {
  String encoded(void Function(Map<String, dynamic> json) change) {
    final json = jsonDecode(
      encodeBackup(outingBackup(), createdAt: date),
    ) as Map<String, dynamic>;
    change(json);
    return jsonEncode(json);
  }

  Map<String, dynamic> row(Map<String, dynamic> json, String key, int index) =>
      (json[key] as List)[index] as Map<String, dynamic>;

  void add(
    Map<String, dynamic> json,
    String key,
    int index,
    Map<String, dynamic> change,
  ) => (json[key] as List).add({...row(json, key, index), ...change});

  test('version 6 round trip keeps an outing and its links', () {
    final data = decodeBackup(encoded((_) {}));
    final sample = outingBackup();

    expect(data.version, 14);
    expect(data.outings, sample.outings);
    expect(data.outingPeople, sample.outingPeople);
    expect(data.outingCosts, sample.outingCosts);
    expect(data.outingShares, sample.outingShares);
    expect(data.transactions, sample.transactions);
    expect(data.claims, sample.claims);
  });

  test('a version 5 file has no outings and no links to one', () {
    final data = decodeBackup(
      encoded(
        (j) => j
          ..['version'] = 5
          ..remove('outings')
          ..remove('outingPeople')
          ..remove('outingCosts')
          ..remove('outingShares'),
      ),
    );

    expect(data.outings, isEmpty);
    expect(data.transactions.map((t) => t.outingId), everyElement(isNull));
    expect(data.claims.map((c) => c.outingPersonId), everyElement(isNull));
  });

  /// A second outing with its own «من», for links that cross outings.
  void secondOuting(Map<String, dynamic> j) {
    add(j, 'outings', 0, {'id': 52});
    add(j, 'outingPeople', 0, {'id': 63, 'outingId': 52});
  }

  final bad = <String, void Function(Map<String, dynamic>)>{
    'an expense of a missing outing': (j) =>
        row(j, 'transactions', 2)['outingId'] = 99,
    'a claim of a missing person': (j) =>
        row(j, 'claims', 1)['outingPersonId'] = 99,
    'a person of a missing outing': (j) =>
        add(j, 'outingPeople', 1, {'id': 64, 'outingId': 99, 'name': 'ع'}),
    'a cost of a missing outing': (j) =>
        row(j, 'outingCosts', 0)['outingId'] = 99,
    'a share of a missing cost': (j) =>
        row(j, 'outingShares', 0)['costId'] = 99,
    'a payer from another outing': (j) {
      secondOuting(j);
      row(j, 'outingCosts', 0)['payerId'] = 63;
    },
    'a participant from another outing': (j) {
      secondOuting(j);
      row(j, 'outingShares', 1)['personId'] = 63;
    },
    'an income category': (j) {
      add(j, 'categories', 0, {'id': 41, 'kind': 0});
      row(j, 'outings', 0)['categoryId'] = 41;
    },
    'an outing without me': (j) => row(j, 'outingPeople', 0)['isMe'] = false,
    'two of me': (j) => row(j, 'outingPeople', 1)['isMe'] = true,
    'an empty name': (j) => row(j, 'outingPeople', 1)['name'] = ' ',
    'a repeated name': (j) => row(j, 'outingPeople', 1)['name'] = 'من',
    'a cost of zero': (j) => row(j, 'outingCosts', 0)['amount'] = 0,
    'a cost without participants': (j) => j['outingShares'] = <dynamic>[],
    'a repeated participant': (j) => row(j, 'outingShares', 1)['personId'] = 61,
    'shares above the cost': (j) => row(j, 'outingShares', 0)['amount'] = 201,
    'a claim on me': (j) => row(j, 'claims', 1)['outingPersonId'] = 61,
    'two claims of one direction for one person': (j) =>
        add(j, 'claims', 1, {'id': 23}),
    'two expenses for one outing': (j) => add(j, 'transactions', 2, {'id': 10}),
  };

  for (final MapEntry(key: name, value: change) in bad.entries) {
    test('rejects $name', () {
      expect(
        () => decodeBackup(encoded(change)),
        throwsA(isA<BackupFormatException>()),
      );
    });
  }

  group('restore', () {
    late AppDatabase db;
    late BackupRepository repo;
    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = BackupRepository(db);
    });
    tearDown(() => db.close());

    test('a version 6 file brings the outing back, over itself too', () async {
      final data = decodeBackup(encoded((_) {}));
      await repo.replaceAll(data);
      await repo.replaceAll(data);

      final read = await repo.read();
      expect(read.outings, data.outings);
      expect(read.outingPeople, data.outingPeople);
      expect(read.outingCosts, data.outingCosts);
      expect(read.outingShares, data.outingShares);
      expect(read.claims, data.claims);
    });

    test('a version 5 file clears outings', () async {
      await repo.replaceAll(outingBackup());

      await repo.replaceAll(
        decodeBackup(
          encodeBackup(
            sampleBackup(),
            createdAt: date,
          ).replaceFirst('"version":6', '"version":5'),
        ),
      );

      final read = await repo.read();
      expect(read.outings, isEmpty);
      expect(read.outingPeople, isEmpty);
      expect(read.outingCosts, isEmpty);
      expect(read.outingShares, isEmpty);
    });
  });
}
