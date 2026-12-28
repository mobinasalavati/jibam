import 'dart:convert';

import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';
import 'package:flutter_test/flutter_test.dart';

final day = DateTime(2026, 11, 1);

Gift gift(
  int id, {
  GiftSource source = GiftSource.received,
  int? amount,
  InvestmentKind? kind,
  CoinType? coinType,
  int? coinSoot,
  double? quantity,
  bool toInvestments = false,
}) => Gift(
  id: id,
  person: 'مریم',
  title: 'هدیه',
  source: source,
  date: day,
  amount: amount,
  kind: kind,
  coinType: coinType,
  coinSoot: coinSoot,
  name: '',
  quantity: quantity,
  occasion: 'تولد',
  toInvestments: toInvestments,
);

/// An item, a parsian coin, melted gold and cash with its income.
final data = BackupData(
  accounts: const [
    Account(id: 1, name: 'نقد', type: AccountType.cash, openingBalance: 0),
  ],
  categories: const [],
  recurring: const [],
  transactions: [
    TransactionEntry(
      id: 1,
      amount: 500,
      date: day,
      accountId: 1,
      note: '',
      type: TransactionType.income,
      giftId: 4,
    ),
  ],
  gifts: [
    gift(1),
    gift(
      2,
      amount: 900,
      kind: InvestmentKind.coin,
      coinType: CoinType.parsian,
      coinSoot: 100,
      quantity: 1,
      toInvestments: true,
    ),
    gift(3, kind: InvestmentKind.goldMelted, quantity: 1500),
    gift(4, amount: 500),
  ],
);

String encoded() => encodeBackup(data, createdAt: day);

String broken(void Function(Map<String, dynamic> json) change) {
  final json = jsonDecode(encoded()) as Map<String, dynamic>;
  change(json);
  return jsonEncode(json);
}

Map<String, dynamic> row(Map<String, dynamic> json, String key, int i) =>
    (json[key] as List)[i] as Map<String, dynamic>;

final unweighed = BackupData(
  accounts: const [],
  categories: const [],
  recurring: const [],
  transactions: const [],
  gifts: [gift(1, kind: InvestmentKind.goldMelted, toInvestments: true)],
);

void main() {
  test('unweighed gold survives a backup', () {
    final back = decodeBackup(encodeBackup(unweighed, createdAt: day));
    expect(back.gifts.single.quantity, null);
  });

  test('round trips item, coin, gold and cash', () {
    final decoded = decodeBackup(encoded());
    expect(decoded.gifts, data.gifts);
    expect(backupVersion, 12);
  });

  test('restores a version 9 file', () {
    final decoded = decodeBackup(
      broken((j) {
        j['version'] = 9;
        j['transactions'] = <Object>[];
        j['gifts'] = [
          row(j, 'gifts', 0)
            ..['source'] = GiftSource.earlier.index
            ..remove('occasion')
            ..remove('toInvestments'),
        ];
      }),
    );
    final old = decoded.gifts.single;
    expect((old.occasion, old.toInvestments), ('', false));
  });

  Map<String, dynamic> g(Map<String, dynamic> j, int i) => row(j, 'gifts', i);
  Map<String, dynamic> t(Map<String, dynamic> j) => row(j, 'transactions', 0);

  final bad = <String, void Function(Map<String, dynamic>)>{
    'no date': (j) => g(j, 0)['date'] = null,
    'currency': (j) => g(j, 2)['kind'] = InvestmentKind.currency.index,
    'coin without a type': (j) => g(j, 1)['coinType'] = null,
    'parsian without a weight': (j) => g(j, 1)['coinSoot'] = null,
    'parsian weighing nothing': (j) => g(j, 1)['coinSoot'] = 0,
    'no quantity': (j) => g(j, 2)['quantity'] = 0,
    'one and a half coins': (j) => g(j, 1)['quantity'] = 1.5,
    'an item in the investments': (j) => g(j, 0)['toInvestments'] = true,
    'no money': (j) => g(j, 3)['amount'] = 0,
    'cash without income': (j) => j['transactions'] = <Object>[],
    'cash with two': (j) => (j['transactions'] as List).add(
      Map.of(t(j))..['id'] = 2,
    ),
    'cash with an expense': (j) =>
        t(j)['type'] = TransactionType.expense.index,
    'an item with a transaction': (j) => (j['transactions'] as List).add(
      Map.of(t(j))
        ..['id'] = 2
        ..['giftId'] = 1,
    ),
  };

  for (final MapEntry(key: name, value: change) in bad.entries) {
    test('rejects a bad received gift: $name', () {
      expect(
        () => decodeBackup(broken(change)),
        throwsA(isA<BackupFormatException>()),
      );
    });
  }
}
