import 'dart:convert';

import '../../../core/database/database.dart';

const backupVersion = 1;

class BackupData {
  const BackupData({
    required this.accounts,
    required this.categories,
    required this.transactions,
    required this.recurring,
  });

  final List<Account> accounts;
  final List<Category> categories;
  final List<TransactionEntry> transactions;
  final List<RecurringTransaction> recurring;
}

class BackupFormatException implements Exception {
  const BackupFormatException(this.message);
  final String message;

  @override
  String toString() => 'BackupFormatException: $message';
}

/// Dates are epoch seconds, which is exactly what Drift stores.
int _seconds(DateTime date) => date.millisecondsSinceEpoch ~/ 1000;

String encodeBackup(BackupData data, {required DateTime createdAt}) {
  return jsonEncode({
    'version': backupVersion,
    'createdAt': _seconds(createdAt),
    'accounts': [
      for (final a in data.accounts)
        {
          'id': a.id,
          'name': a.name,
          'type': a.type.index,
          'openingBalance': a.openingBalance,
        },
    ],
    'categories': [
      for (final c in data.categories)
        {
          'id': c.id,
          'name': c.name,
          'icon': c.icon,
          'kind': c.kind.index,
          'isDefault': c.isDefault,
        },
    ],
    'transactions': [
      for (final t in data.transactions)
        {
          'id': t.id,
          'amount': t.amount,
          'date': _seconds(t.date),
          'accountId': t.accountId,
          'categoryId': t.categoryId,
          'note': t.note,
          'type': t.type.index,
          'toAccountId': t.toAccountId,
        },
    ],
    'recurring': [
      for (final r in data.recurring)
        {
          'id': r.id,
          'amount': r.amount,
          'accountId': r.accountId,
          'categoryId': r.categoryId,
          'note': r.note,
          'type': r.type.index,
          'frequency': r.frequency.index,
          'startDate': _seconds(r.startDate),
          'lastGeneratedDate': _seconds(r.lastGeneratedDate),
        },
    ],
  });
}

/// Parses and fully validates a backup file, so that a restore never has to
/// delete anything before knowing the whole file is usable.
BackupData decodeBackup(String source) {
  final text = source.startsWith('\uFEFF') ? source.substring(1) : source;
  final Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException {
    throw const BackupFormatException('not a JSON file');
  }
  if (json is! Map<String, dynamic>) {
    throw const BackupFormatException('not a backup file');
  }
  if (json['version'] != backupVersion) {
    throw const BackupFormatException('unknown backup version');
  }

  final accounts = [
    for (final row in _rows(json, 'accounts'))
      Account(
        id: _read<int>(row, 'id'),
        name: _read<String>(row, 'name'),
        type: _enum(AccountType.values, row, 'type'),
        openingBalance: _read<int>(row, 'openingBalance'),
      ),
  ];
  final categories = [
    for (final row in _rows(json, 'categories'))
      Category(
        id: _read<int>(row, 'id'),
        name: _read<String>(row, 'name'),
        icon: _read<String>(row, 'icon'),
        kind: _enum(CategoryKind.values, row, 'kind'),
        isDefault: _read<bool>(row, 'isDefault'),
      ),
  ];

  final accountIds = _uniqueIds(accounts.map((a) => a.id));
  final categoryIds = _uniqueIds(categories.map((c) => c.id));

  void checkReferences(int accountId, int? categoryId, int amount) {
    if (!accountIds.contains(accountId)) {
      throw const BackupFormatException('unknown account');
    }
    if (categoryId != null && !categoryIds.contains(categoryId)) {
      throw const BackupFormatException('unknown category');
    }
    if (amount <= 0) {
      throw const BackupFormatException('amount must be positive');
    }
  }

  final transactions = <TransactionEntry>[];
  for (final row in _rows(json, 'transactions')) {
    final entry = TransactionEntry(
      id: _read<int>(row, 'id'),
      amount: _read<int>(row, 'amount'),
      date: _date(row, 'date'),
      accountId: _read<int>(row, 'accountId'),
      categoryId: _read<int?>(row, 'categoryId'),
      note: _read<String>(row, 'note'),
      type: _enum(TransactionType.values, row, 'type'),
      toAccountId: _read<int?>(row, 'toAccountId'),
    );
    checkReferences(entry.accountId, entry.categoryId, entry.amount);
    final destination = entry.toAccountId;
    if (destination != null && !accountIds.contains(destination)) {
      throw const BackupFormatException('unknown destination account');
    }
    if (entry.type == TransactionType.transfer && destination == null) {
      throw const BackupFormatException('transfer without destination');
    }
    transactions.add(entry);
  }

  final recurring = <RecurringTransaction>[];
  for (final row in _rows(json, 'recurring')) {
    final rule = RecurringTransaction(
      id: _read<int>(row, 'id'),
      amount: _read<int>(row, 'amount'),
      accountId: _read<int>(row, 'accountId'),
      categoryId: _read<int?>(row, 'categoryId'),
      note: _read<String>(row, 'note'),
      type: _enum(TransactionType.values, row, 'type'),
      frequency: _enum(RecurrenceFrequency.values, row, 'frequency'),
      startDate: _date(row, 'startDate'),
      lastGeneratedDate: _date(row, 'lastGeneratedDate'),
    );
    checkReferences(rule.accountId, rule.categoryId, rule.amount);
    if (rule.type == TransactionType.transfer) {
      throw const BackupFormatException('recurring transfers are not supported');
    }
    recurring.add(rule);
  }

  _uniqueIds(transactions.map((t) => t.id));
  _uniqueIds(recurring.map((r) => r.id));

  return BackupData(
    accounts: accounts,
    categories: categories,
    transactions: transactions,
    recurring: recurring,
  );
}

List<Map<String, dynamic>> _rows(Map<String, dynamic> json, String key) {
  final list = json[key];
  if (list is! List || list.any((row) => row is! Map<String, dynamic>)) {
    throw BackupFormatException('"$key" is missing or malformed');
  }
  return list.cast<Map<String, dynamic>>();
}

T _read<T>(Map<String, dynamic> row, String key) {
  final value = row[key];
  if (value is! T) throw BackupFormatException('bad value for "$key"');
  return value;
}

T _enum<T extends Enum>(
  List<T> values,
  Map<String, dynamic> row,
  String key,
) {
  final index = _read<int>(row, key);
  if (index < 0 || index >= values.length) {
    throw BackupFormatException('bad value for "$key"');
  }
  return values[index];
}

DateTime _date(Map<String, dynamic> row, String key) {
  final seconds = _read<int>(row, key);
  // The range DateTime accepts, in seconds.
  if (seconds.abs() > 8640000000000) {
    throw BackupFormatException('bad value for "$key"');
  }
  return DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
}

Set<int> _uniqueIds(Iterable<int> ids) {
  final seen = <int>{};
  for (final id in ids) {
    if (!seen.add(id)) throw const BackupFormatException('duplicate id');
  }
  return seen;
}
