import 'dart:convert';

import '../../../core/database/database.dart';

/// Version 2 added budgets and goals, version 3 investments and their sales.
/// Older files are still read.
const backupVersion = 3;

class BackupData {
  const BackupData({
    required this.accounts,
    required this.categories,
    required this.transactions,
    required this.recurring,
    this.budgets = const [],
    this.goals = const [],
    this.investments = const [],
    this.sales = const [],
    this.version = backupVersion,
  });

  final List<Account> accounts;
  final List<Category> categories;
  final List<TransactionEntry> transactions;
  final List<RecurringTransaction> recurring;
  final List<Budget> budgets;
  final List<Goal> goals;
  final List<Investment> investments;
  final List<InvestmentSale> sales;

  /// The version of the file this was read from.
  final int version;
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
    'budgets': [
      for (final b in data.budgets)
        {
          'categoryId': b.categoryId,
          'monthlyLimit': b.monthlyLimit,
          'isFixed': b.isFixed,
        },
    ],
    'goals': [
      for (final g in data.goals)
        {
          'id': g.id,
          'name': g.name,
          'targetAmount': g.targetAmount,
          'savedAmount': g.savedAmount,
          'targetDate': _seconds(g.targetDate),
        },
    ],
    'investments': [
      for (final i in data.investments)
        {
          'id': i.id,
          'amount': i.amount,
          'date': _seconds(i.date),
          'kind': i.kind.index,
          'coinType': i.coinType?.index,
          'coinSoot': i.coinSoot,
          'name': i.name,
          'quantity': i.quantity,
          'note': i.note,
        },
    ],
    'sales': [
      for (final s in data.sales)
        {
          'id': s.id,
          'amount': s.amount,
          'date': _seconds(s.date),
          'kind': s.kind.index,
          'coinType': s.coinType?.index,
          'coinSoot': s.coinSoot,
          'name': s.name,
          'quantity': s.quantity,
          'note': s.note,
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
  final version = json['version'];
  if (version != 1 && version != 2 && version != backupVersion) {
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

  final budgets = <Budget>[
    if (version != 1)
      for (final row in _rows(json, 'budgets'))
        Budget(
          categoryId: _read<int>(row, 'categoryId'),
          monthlyLimit: _read<int?>(row, 'monthlyLimit'),
          isFixed: _read<bool>(row, 'isFixed'),
        ),
  ];
  final expenseIds = {
    for (final c in categories)
      if (c.kind == CategoryKind.expense) c.id,
  };
  for (final budget in budgets) {
    if (!expenseIds.contains(budget.categoryId)) {
      throw const BackupFormatException('budget without expense category');
    }
    final limit = budget.monthlyLimit;
    if (limit != null && limit <= 0) {
      throw const BackupFormatException('limit must be positive');
    }
  }
  _uniqueIds(budgets.map((b) => b.categoryId));

  final goals = <Goal>[
    if (version != 1)
      for (final row in _rows(json, 'goals'))
        Goal(
          id: _read<int>(row, 'id'),
          name: _read<String>(row, 'name'),
          targetAmount: _read<int>(row, 'targetAmount'),
          savedAmount: _read<int>(row, 'savedAmount'),
          targetDate: _date(row, 'targetDate'),
        ),
  ];
  if (goals.any((g) => g.targetAmount <= 0 || g.savedAmount < 0)) {
    throw const BackupFormatException('bad goal amount');
  }
  _uniqueIds(goals.map((g) => g.id));

  final investments = <Investment>[
    if (version == backupVersion)
      for (final row in _rows(json, 'investments'))
        _investment(row),
  ];
  final sales = <InvestmentSale>[
    if (version == backupVersion)
      for (final row in _rows(json, 'sales'))
        _sale(row),
  ];
  _uniqueIds(investments.map((i) => i.id));
  _uniqueIds(sales.map((s) => s.id));

  _uniqueIds(transactions.map((t) => t.id));
  _uniqueIds(recurring.map((r) => r.id));

  return BackupData(
    accounts: accounts,
    categories: categories,
    transactions: transactions,
    recurring: recurring,
    budgets: budgets,
    goals: goals,
    investments: investments,
    sales: sales,
    version: version as int,
  );
}

Investment _investment(Map<String, dynamic> row) {
  final kind = _enum(InvestmentKind.values, row, 'kind');
  return Investment(
    id: _read<int>(row, 'id'),
    amount: _money(row),
    date: _date(row, 'date'),
    kind: kind,
    coinType: _coinType(row),
    coinSoot: _coinSoot(row),
    name: _read<String>(row, 'name'),
    quantity: row['quantity'] == null ? null : _quantity(row, kind),
    note: _read<String>(row, 'note'),
  );
}

InvestmentSale _sale(Map<String, dynamic> row) {
  final kind = _enum(InvestmentKind.values, row, 'kind');
  return InvestmentSale(
    id: _read<int>(row, 'id'),
    amount: _money(row),
    date: _date(row, 'date'),
    kind: kind,
    coinType: _coinType(row),
    coinSoot: _coinSoot(row),
    name: _read<String>(row, 'name'),
    quantity: _quantity(row, kind),
    note: _read<String>(row, 'note'),
  );
}

int _money(Map<String, dynamic> row) {
  final amount = _read<int>(row, 'amount');
  if (amount <= 0) throw const BackupFormatException('amount must be positive');
  return amount;
}

CoinType? _coinType(Map<String, dynamic> row) =>
    row['coinType'] == null ? null : _enum(CoinType.values, row, 'coinType');

int? _coinSoot(Map<String, dynamic> row) {
  final soot = _read<int?>(row, 'coinSoot');
  if (soot != null && soot <= 0) {
    throw const BackupFormatException('bad value for "coinSoot"');
  }
  return soot;
}

/// Gold is counted in soot and coins in pieces, so both are whole numbers.
double _quantity(Map<String, dynamic> row, InvestmentKind kind) {
  final value = _read<num>(row, 'quantity').toDouble();
  final whole = switch (kind) {
    InvestmentKind.goldMelted ||
    InvestmentKind.goldJewelry ||
    InvestmentKind.coin => true,
    _ => false,
  };
  if (!value.isFinite ||
      value <= 0 ||
      (whole && value != value.roundToDouble())) {
    throw const BackupFormatException('bad value for "quantity"');
  }
  return value;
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
