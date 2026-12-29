import 'dart:convert';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/fold_name.dart';
import '../../claims/domain/claim_math.dart';
import '../../debts/domain/debt_math.dart';
import '../../debts/domain/installment_plan.dart';
import '../../gifts/domain/received_kind.dart';
import '../../outings/domain/outing_math.dart';
import '../../recurring/domain/recurring_schedule.dart';

/// Version 2 added budgets and goals, version 3 investments and their sales,
/// version 4 debts and their payments, version 5 claims and their payments,
/// version 6 outings, version 7 the goal that counts the investments and money
/// added to purchases, version 8 gifts, version 9 the descriptions of
/// investments and sales, version 10 received gifts and the occasion, version 11
/// amounts in hundredths, version 12 installments that differ each month,
/// version 13 the recurring costs that have come due, version 14 the prices,
/// the monthly saving and the bought goals, version 15 credit services, version
/// 16 when each transaction and investment row was entered, 17 the kind and
/// stars of goals. Older files are
/// still read.
const backupVersion = 17;

class BackupData {
  const BackupData({
    required this.accounts,
    required this.categories,
    required this.transactions,
    required this.recurring,
    this.recurringDues = const [],
    this.budgets = const [],
    this.goals = const [],
    this.prices = const [],
    this.monthlySaving,
    this.investments = const [],
    this.sales = const [],
    this.investmentTopUps = const [],
    this.gifts = const [],
    this.creditServices = const [],
    this.debts = const [],
    this.investmentPayments = const [],
    this.claims = const [],
    this.claimPayments = const [],
    this.outings = const [],
    this.outingPeople = const [],
    this.outingCosts = const [],
    this.outingShares = const [],
    this.version = backupVersion,
  });

  final List<Account> accounts;
  final List<Category> categories;
  final List<TransactionEntry> transactions;
  final List<RecurringTransaction> recurring;
  final List<RecurringDue> recurringDues;
  final List<Budget> budgets;
  final List<Goal> goals;
  final List<ItemPrice> prices;

  /// The monthly saving the user wrote; null when it is worked out.
  final int? monthlySaving;
  final List<Investment> investments;
  final List<InvestmentSale> sales;
  final List<InvestmentTopUp> investmentTopUps;
  final List<Gift> gifts;
  final List<CreditService> creditServices;
  final List<Debt> debts;
  final List<InvestmentPayment> investmentPayments;
  final List<Claim> claims;
  final List<ClaimPayment> claimPayments;
  final List<Outing> outings;
  final List<OutingPerson> outingPeople;
  final List<OutingCost> outingCosts;
  final List<OutingShare> outingShares;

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
int? _secondsOrNull(DateTime? date) => date == null ? null : _seconds(date);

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
          'debtId': t.debtId,
          'beforeSchedule': t.beforeSchedule,
          'outingId': t.outingId,
          'giftId': t.giftId,
          'dueId': t.dueId,
          'goalId': t.goalId,
          'enteredAt': _secondsOrNull(t.enteredAt),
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
          'startIsDue': r.startIsDue,
        },
    ],
    'recurringDues': [
      for (final d in data.recurringDues)
        {
          'id': d.id,
          'recurringId': d.recurringId,
          'day': d.day,
          'amount': d.amount,
          'skipped': d.skipped,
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
          'countsInvestments': g.countsInvestments,
          'savedAmount': g.savedAmount,
          'targetDate': _seconds(g.targetDate),
          'doneAt': g.doneAt == null ? null : _seconds(g.doneAt!),
          'salePending': g.salePending,
          'isBig': g.isBig,
          'stars': g.stars,
        },
    ],
    'prices': [
      for (final p in data.prices)
        {'key': p.key, 'price': p.price, 'date': _seconds(p.date)},
    ],
    'monthlySaving': data.monthlySaving,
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
          'description': i.description,
          'enteredAt': _secondsOrNull(i.enteredAt),
        },
    ],
    'gifts': [
      for (final g in data.gifts)
        {
          'id': g.id,
          'person': g.person,
          'title': g.title,
          'source': g.source.index,
          'date': g.date == null ? null : _seconds(g.date!),
          'amount': g.amount,
          'kind': g.kind?.index,
          'coinType': g.coinType?.index,
          'coinSoot': g.coinSoot,
          'name': g.name,
          'quantity': g.quantity,
          'occasion': g.occasion,
          'toInvestments': g.toInvestments,
        },
    ],
    'investmentTopUps': [
      for (final t in data.investmentTopUps)
        {
          'id': t.id,
          'investmentId': t.investmentId,
          'amount': t.amount,
          'date': _seconds(t.date),
          'quantity': t.quantity,
          'enteredAt': _secondsOrNull(t.enteredAt),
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
          'description': s.description,
          'enteredAt': _secondsOrNull(s.enteredAt),
        },
    ],
    'creditServices': [
      for (final c in data.creditServices)
        {'id': c.id, 'name': c.name, 'creditLimit': c.creditLimit},
    ],
    'debts': [
      for (final d in data.debts)
        {
          'id': d.id,
          'kind': d.kind.index,
          'name': d.name,
          'total': d.total,
          'date': d.date == null ? null : _seconds(d.date!),
          'paidBefore': d.paidBefore,
          'monthly': d.monthly,
          'firstDue': d.firstDue == null ? null : _seconds(d.firstDue!),
          'investmentId': d.investmentId,
          'installments': d.installments,
          'serviceId': d.serviceId,
          'cashPart': d.cashPart,
        },
    ],
    'investmentPayments': [
      for (final p in data.investmentPayments)
        {
          'id': p.id,
          'debtId': p.debtId,
          'amount': p.amount,
          'date': _seconds(p.date),
          'note': p.note,
          'beforeSchedule': p.beforeSchedule,
          'enteredAt': _secondsOrNull(p.enteredAt),
        },
    ],
    'claims': [
      for (final c in data.claims)
        {
          'id': c.id,
          'person': c.person,
          'direction': c.direction.index,
          'amount': c.amount,
          'date': _seconds(c.date),
          'note': c.note,
          'outingPersonId': c.outingPersonId,
        },
    ],
    'claimPayments': [
      for (final p in data.claimPayments)
        {
          'id': p.id,
          'claimId': p.claimId,
          'amount': p.amount,
          'date': _seconds(p.date),
        },
    ],
    'outings': [
      for (final o in data.outings)
        {
          'id': o.id,
          'title': o.title,
          'date': _seconds(o.date),
          'categoryId': o.categoryId,
        },
    ],
    'outingPeople': [
      for (final p in data.outingPeople)
        {'id': p.id, 'outingId': p.outingId, 'name': p.name, 'isMe': p.isMe},
    ],
    'outingCosts': [
      for (final c in data.outingCosts)
        {
          'id': c.id,
          'outingId': c.outingId,
          'payerId': c.payerId,
          'amount': c.amount,
          'note': c.note,
        },
    ],
    'outingShares': [
      for (final s in data.outingShares)
        {
          'id': s.id,
          'costId': s.costId,
          'personId': s.personId,
          'amount': s.amount,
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
  if (version is! int || version < 1 || version > backupVersion) {
    throw const BackupFormatException('unknown backup version');
  }
  if (version < 11) _storeHundredths(json);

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
      debtId: version >= 4 ? _read<int?>(row, 'debtId') : null,
      beforeSchedule: version >= 4 ? _read<bool?>(row, 'beforeSchedule') : null,
      outingId: version >= 6 ? _read<int?>(row, 'outingId') : null,
      giftId: version >= 8 ? _read<int?>(row, 'giftId') : null,
      dueId: version >= 13 ? _read<int?>(row, 'dueId') : null,
      goalId: version >= 14 ? _read<int?>(row, 'goalId') : null,
      enteredAt: _enteredAt(row, version),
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
      startIsDue: version >= 13 ? _read<bool>(row, 'startIsDue') : false,
    );
    checkReferences(rule.accountId, rule.categoryId, rule.amount);
    if (rule.type == TransactionType.transfer) {
      throw const BackupFormatException(
        'recurring transfers are not supported',
      );
    }
    recurring.add(rule);
  }

  final dues = <RecurringDue>[
    if (version >= 13)
      for (final row in _rows(json, 'recurringDues'))
        RecurringDue(
          id: _read<int>(row, 'id'),
          recurringId: _read<int>(row, 'recurringId'),
          day: _read<int>(row, 'day'),
          amount: _money(row),
          skipped: _read<bool>(row, 'skipped'),
        ),
  ];
  _checkDueRows(dues, recurring, transactions);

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
      for (final row in _rows(json, 'goals')) _goal(row, version),
  ];
  if (goals.any((g) => g.targetAmount <= 0 || g.savedAmount < 0)) {
    throw const BackupFormatException('bad goal amount');
  }
  final goalIds = _uniqueIds(goals.map((g) => g.id));
  if (transactions.any(
    (t) => t.goalId != null && !goalIds.contains(t.goalId),
  )) {
    throw const BackupFormatException('unknown goal');
  }

  final prices = [
    if (version >= 14)
      for (final row in _rows(json, 'prices'))
        ItemPrice(
          key: _read<String>(row, 'key'),
          price: _read<int>(row, 'price'),
          date: _date(row, 'date'),
        ),
  ];
  if (prices.any((p) => p.price <= 0) ||
      {for (final p in prices) p.key}.length != prices.length) {
    throw const BackupFormatException('bad price');
  }
  final monthlySaving = version >= 14
      ? _read<int?>(json, 'monthlySaving')
      : null;
  if (monthlySaving != null && monthlySaving <= 0) {
    throw const BackupFormatException('bad monthly saving');
  }

  final investments = <Investment>[
    if (version >= 3)
      for (final row in _rows(json, 'investments')) _investment(row, version),
  ];
  final sales = <InvestmentSale>[
    if (version >= 3)
      for (final row in _rows(json, 'sales')) _sale(row, version),
  ];
  _uniqueIds(investments.map((i) => i.id));
  _uniqueIds(sales.map((s) => s.id));

  final gifts = <Gift>[
    if (version >= 8)
      for (final row in _rows(json, 'gifts')) _gift(row, version),
  ];
  _uniqueIds(gifts.map((g) => g.id));
  final giftIds = {for (final g in gifts) g.id};
  if (transactions.any(
    (t) => t.giftId != null && !giftIds.contains(t.giftId),
  )) {
    throw const BackupFormatException('bad gift link');
  }
  _checkReceivedMoney(gifts, transactions);

  final topUps = <InvestmentTopUp>[
    if (version >= 7)
      for (final row in _rows(json, 'investmentTopUps'))
        InvestmentTopUp(
          id: _read<int>(row, 'id'),
          investmentId: _read<int>(row, 'investmentId'),
          amount: _read<int>(row, 'amount'),
          date: _date(row, 'date'),
          quantity: _read<num?>(row, 'quantity')?.toDouble(),
          enteredAt: _enteredAt(row, version),
        ),
  ];
  _uniqueIds(topUps.map((t) => t.id));
  final purchaseIds = {for (final i in investments) i.id};
  if (topUps.any(
    (t) =>
        !purchaseIds.contains(t.investmentId) ||
        t.amount <= 0 ||
        (t.quantity ?? 1) <= 0,
  )) {
    throw const BackupFormatException('bad added money');
  }

  _uniqueIds(transactions.map((t) => t.id));
  _uniqueIds(recurring.map((r) => r.id));

  final creditServices = <CreditService>[
    if (version >= 15)
      for (final row in _rows(json, 'creditServices'))
        CreditService(
          id: _read<int>(row, 'id'),
          name: _read<String>(row, 'name'),
          creditLimit: _read<int>(row, 'creditLimit'),
        ),
  ];
  final serviceIds = _uniqueIds(creditServices.map((c) => c.id));
  if (creditServices.any((c) => c.creditLimit < 0)) {
    throw const BackupFormatException('bad credit limit');
  }
  final debts = <Debt>[
    if (version >= 4)
      for (final row in _rows(json, 'debts')) _debt(row, version),
  ];
  final payments = <InvestmentPayment>[
    if (version >= 4)
      for (final row in _rows(json, 'investmentPayments'))
        InvestmentPayment(
          id: _read<int>(row, 'id'),
          debtId: _read<int>(row, 'debtId'),
          amount: _money(row),
          date: _date(row, 'date'),
          note: _read<String>(row, 'note'),
          beforeSchedule: _read<bool?>(row, 'beforeSchedule'),
          enteredAt: _enteredAt(row, version),
        ),
  ];
  _checkDebtRows(debts, payments, investments, transactions);
  if (debts.any(
    (d) => d.serviceId != null && !serviceIds.contains(d.serviceId),
  )) {
    throw const BackupFormatException('unknown credit service');
  }

  final claims = <Claim>[
    if (version >= 5)
      for (final row in _rows(json, 'claims'))
        Claim(
          id: _read<int>(row, 'id'),
          person: _read<String>(row, 'person'),
          direction: _enum(ClaimDirection.values, row, 'direction'),
          amount: _money(row),
          date: _date(row, 'date'),
          note: _read<String>(row, 'note'),
          outingPersonId: version >= 6
              ? _read<int?>(row, 'outingPersonId')
              : null,
        ),
  ];
  final claimPayments = <ClaimPayment>[
    if (version >= 5)
      for (final row in _rows(json, 'claimPayments'))
        ClaimPayment(
          id: _read<int>(row, 'id'),
          claimId: _read<int>(row, 'claimId'),
          amount: _money(row),
          date: _date(row, 'date'),
        ),
  ];
  _checkClaimRows(claims, claimPayments);

  final outings = <Outing>[
    if (version >= 6)
      for (final row in _rows(json, 'outings'))
        Outing(
          id: _read<int>(row, 'id'),
          title: _read<String>(row, 'title'),
          date: _date(row, 'date'),
          categoryId: _read<int>(row, 'categoryId'),
        ),
  ];
  final outingPeople = <OutingPerson>[
    if (version >= 6)
      for (final row in _rows(json, 'outingPeople'))
        OutingPerson(
          id: _read<int>(row, 'id'),
          outingId: _read<int>(row, 'outingId'),
          name: _read<String>(row, 'name'),
          isMe: _read<bool>(row, 'isMe'),
        ),
  ];
  final outingCosts = <OutingCost>[
    if (version >= 6)
      for (final row in _rows(json, 'outingCosts'))
        OutingCost(
          id: _read<int>(row, 'id'),
          outingId: _read<int>(row, 'outingId'),
          payerId: _read<int>(row, 'payerId'),
          amount: _money(row),
          note: _read<String>(row, 'note'),
        ),
  ];
  final outingShares = <OutingShare>[
    if (version >= 6)
      for (final row in _rows(json, 'outingShares'))
        OutingShare(
          id: _read<int>(row, 'id'),
          costId: _read<int>(row, 'costId'),
          personId: _read<int>(row, 'personId'),
          amount: _read<int?>(row, 'amount'),
        ),
  ];
  _checkOutingRows(
    outings,
    outingPeople,
    outingCosts,
    outingShares,
    expenseIds: expenseIds,
    transactions: transactions,
    claims: claims,
  );

  return BackupData(
    accounts: accounts,
    categories: categories,
    transactions: transactions,
    recurring: recurring,
    recurringDues: dues,
    budgets: budgets,
    goals: goals,
    prices: prices,
    monthlySaving: monthlySaving,
    investments: investments,
    sales: sales,
    investmentTopUps: topUps,
    gifts: gifts,
    creditServices: creditServices,
    debts: debts,
    investmentPayments: payments,
    claims: claims,
    claimPayments: claimPayments,
    outings: outings,
    outingPeople: outingPeople,
    outingCosts: outingCosts,
    outingShares: outingShares,
    version: version,
  );
}

/// Each due is one day of an expense rule, and one expense pays it at most.
void _checkDueRows(
  List<RecurringDue> dues,
  List<RecurringTransaction> rules,
  List<TransactionEntry> transactions,
) {
  final ids = _uniqueIds(dues.map((d) => d.id));
  final ruleIds = {for (final r in rules) r.id};
  final days = <(int, int)>{};
  for (final due in dues) {
    if (!ruleIds.contains(due.recurringId) ||
        dayKey(dayOfKey(due.day)) != due.day ||
        !days.add((due.recurringId, due.day))) {
      throw const BackupFormatException('bad recurring due');
    }
  }
  final paid = <int>{};
  for (final entry in transactions) {
    final dueId = entry.dueId;
    if (dueId == null) continue;
    if (!ids.contains(dueId) ||
        !paid.add(dueId) ||
        entry.type != TransactionType.expense) {
      throw const BackupFormatException('bad payment of a due');
    }
  }
}

/// Received cash is exactly one income; no other received gift is money.
void _checkReceivedMoney(
  List<Gift> gifts,
  List<TransactionEntry> transactions,
) {
  for (final gift in gifts) {
    if (gift.source != GiftSource.received) continue;
    final own = [
      for (final t in transactions)
        if (t.giftId == gift.id) t,
    ];
    final ok = receivedKind(gift) == ReceivedKind.cash
        ? own.length == 1 && own.single.type == TransactionType.income
        : own.isEmpty;
    if (!ok) throw const BackupFormatException('bad income of a gift');
  }
}

Goal _goal(Map<String, dynamic> row, int version) {
  final saved = _read<int>(row, 'savedAmount');
  final counts = version >= 7 && _read<bool>(row, 'countsInvestments');
  final done = version >= 14 ? _read<int?>(row, 'doneAt') : null;
  return Goal(
    id: _read<int>(row, 'id'),
    name: _read<String>(row, 'name'),
    targetAmount: _read<int>(row, 'targetAmount'),
    savedAmount: saved,
    // As the upgrade does: an older goal with nothing saved in it can only
    // be saved for through the investments.
    countsInvestments: counts || (version < 14 && saved == 0),
    targetDate: _date(row, 'targetDate'),
    doneAt: done == null ? null : _date(row, 'doneAt'),
    salePending: version >= 14 && _read<bool>(row, 'salePending'),
    isBig: version < 17 || _read<bool>(row, 'isBig'),
    stars: version < 17 ? 1 : _read<int>(row, 'stars').clamp(1, 3),
  );
}

Gift _gift(Map<String, dynamic> row, int version) {
  final kind = row['kind'] == null
      ? null
      : _enum(InvestmentKind.values, row, 'kind');
  final source = _enum(GiftSource.values, row, 'source');
  // A received coin or gold is held like a purchase, so it is read like one.
  final held = source == GiftSource.received && kind != null;
  final gift = Gift(
    id: _read<int>(row, 'id'),
    person: _read<String>(row, 'person'),
    title: _read<String>(row, 'title'),
    source: source,
    date: row['date'] == null ? null : _date(row, 'date'),
    amount: _read<int?>(row, 'amount'),
    kind: kind,
    coinType: row['coinType'] == null
        ? null
        : _enum(CoinType.values, row, 'coinType'),
    coinSoot: held ? _coinSoot(row) : _read<int?>(row, 'coinSoot'),
    name: _read<String>(row, 'name'),
    quantity: held && row['quantity'] != null
        ? _quantity(row, kind)
        : _read<num?>(row, 'quantity')?.toDouble(),
    occasion: version >= 10 ? _read<String>(row, 'occasion') : '',
    toInvestments: version >= 10 ? _read<bool>(row, 'toInvestments') : false,
  );
  if (source == GiftSource.received && !receivedIsComplete(gift)) {
    throw const BackupFormatException('bad received gift');
  }
  // Holdings are worked out from these, so they must all be there.
  if (gift.source == GiftSource.investment &&
      (gift.date == null || gift.kind == null || (gift.quantity ?? 0) <= 0)) {
    throw const BackupFormatException('bad gift');
  }
  return gift;
}

Investment _investment(Map<String, dynamic> row, int version) {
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
    description: version >= 9 ? _read<String?>(row, 'description') : null,
    enteredAt: _enteredAt(row, version),
  );
}

InvestmentSale _sale(Map<String, dynamic> row, int version) {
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
    description: version >= 9 ? _read<String?>(row, 'description') : null,
    enteredAt: _enteredAt(row, version),
  );
}

Debt _debt(Map<String, dynamic> row, int version) {
  final kind = _enum(DebtKind.values, row, 'kind');
  final total = _read<int?>(row, 'total');
  final date = row['date'] == null ? null : _date(row, 'date');
  final paidBefore = _read<int>(row, 'paidBefore');
  final monthly = _read<int?>(row, 'monthly');
  final firstDue = row['firstDue'] == null ? null : _date(row, 'firstDue');
  final investmentId = _read<int?>(row, 'investmentId');
  final ofInvestment = kind == DebtKind.investment;
  if (ofInvestment != (investmentId != null) ||
      (!ofInvestment && (total == null || total <= 0 || date == null))) {
    throw const BackupFormatException('incomplete debt');
  }
  if (paidBefore < 0 ||
      (monthly != null && monthly <= 0) ||
      (monthly == null) != (firstDue == null)) {
    throw const BackupFormatException('bad debt amounts');
  }
  final installments = version >= 12
      ? _read<String?>(row, 'installments')
      : null;
  if (installments != null) {
    // What was paid before covers the first of them.
    var sum = 0;
    try {
      for (final i in decodePlan(installments)) {
        sum += i.amount;
      }
    } on FormatException {
      throw const BackupFormatException('bad installments');
    }
    if (kind != DebtKind.purchase ||
        monthly != null ||
        sum != total ||
        paidBefore > sum) {
      throw const BackupFormatException('bad installments');
    }
  }
  final serviceId = version >= 15 ? _read<int?>(row, 'serviceId') : null;
  final cashPart = version >= 15 ? _read<int>(row, 'cashPart') : 0;
  if (cashPart < 0 || (serviceId != null && kind != DebtKind.purchase)) {
    throw const BackupFormatException('bad credit purchase');
  }
  return Debt(
    id: _read<int>(row, 'id'),
    kind: kind,
    name: _read<String>(row, 'name'),
    total: total,
    date: date,
    paidBefore: paidBefore,
    monthly: monthly,
    firstDue: firstDue,
    installments: installments,
    investmentId: investmentId,
    serviceId: serviceId,
    cashPart: cashPart,
  );
}

/// Every link has its other end, and nothing is paid more than is owed.
void _checkDebtRows(
  List<Debt> debts,
  List<InvestmentPayment> payments,
  List<Investment> investments,
  List<TransactionEntry> transactions,
) {
  final debtIds = _uniqueIds(debts.map((d) => d.id));
  _uniqueIds(payments.map((p) => p.id));
  if (transactions.any(
        (t) => t.debtId != null && !debtIds.contains(t.debtId),
      ) ||
      payments.any((p) => !debtIds.contains(p.debtId))) {
    throw const BackupFormatException('unknown debt');
  }
  final investmentIds = {for (final i in investments) i.id};
  final owing = <int>{};
  for (final id in debts.map((d) => d.investmentId).nonNulls) {
    if (!investmentIds.contains(id) || !owing.add(id)) {
      throw const BackupFormatException('bad investment of a debt');
    }
  }
  final states = debtStates(
    debts: debts,
    investments: investments,
    transactions: transactions,
    payments: payments,
    now: DateTime(2000),
  );
  if (states.any((s) => s.remaining < 0)) {
    throw const BackupFormatException('paid more than owed');
  }
}

/// Every payment has its claim, and nothing is paid more than is owed.
void _checkClaimRows(List<Claim> claims, List<ClaimPayment> payments) {
  final ids = _uniqueIds(claims.map((c) => c.id));
  _uniqueIds(payments.map((p) => p.id));
  if (claims.any((c) => c.person.trim().isEmpty)) {
    throw const BackupFormatException('claim without a name');
  }
  if (payments.any((p) => !ids.contains(p.claimId))) {
    throw const BackupFormatException('unknown claim');
  }
  if (claimStates(
    claims: claims,
    payments: payments,
  ).any((s) => s.remaining < 0)) {
    throw const BackupFormatException('paid more than owed');
  }
}

/// Every link of an outing stays inside it, and its costs can be shared out.
void _checkOutingRows(
  List<Outing> outings,
  List<OutingPerson> people,
  List<OutingCost> costs,
  List<OutingShare> shares, {
  required Set<int> expenseIds,
  required List<TransactionEntry> transactions,
  required List<Claim> claims,
}) {
  Never fail(String message) => throw BackupFormatException(message);
  final outingIds = _uniqueIds(outings.map((o) => o.id));
  _uniqueIds(people.map((p) => p.id));
  final costIds = _uniqueIds(costs.map((c) => c.id));
  _uniqueIds(shares.map((s) => s.id));

  if (outings.any((o) => !expenseIds.contains(o.categoryId))) {
    fail('outing without expense category');
  }
  if (people.any((p) => !outingIds.contains(p.outingId)) ||
      costs.any((c) => !outingIds.contains(c.outingId)) ||
      shares.any((s) => !costIds.contains(s.costId))) {
    fail('unknown outing row');
  }
  for (final outing in outings) {
    final own = [
      for (final p in people)
        if (p.outingId == outing.id) p,
    ];
    if (own.where((p) => p.isMe).length != 1) fail('outing without one me');
    final names = {for (final p in own) foldName(p.name)};
    if (own.any((p) => p.name.trim().isEmpty) || names.length != own.length) {
      fail('bad names in an outing');
    }
    final ids = [for (final p in own) p.id];
    for (final cost in costs.where((c) => c.outingId == outing.id)) {
      final taking = [
        for (final s in shares)
          if (s.costId == cost.id) s,
      ];
      final typed = {for (final s in taking) s.personId: s.amount};
      if (!ids.contains(cost.payerId) ||
          typed.length != taking.length ||
          !typed.keys.every(ids.contains)) {
        fail('bad people of a cost');
      }
      final split = CostSplit(
        payer: cost.payerId,
        amount: cost.amount,
        shares: typed,
      );
      if (costShares(ids, split) == null) fail('bad shares of a cost');
    }
  }

  final friendIds = {
    for (final p in people)
      if (!p.isMe) p.id,
  };
  final claimed = <(int, ClaimDirection)>{};
  for (final claim in claims) {
    final personId = claim.outingPersonId;
    if (personId == null) continue;
    if (!friendIds.contains(personId) ||
        !claimed.add((personId, claim.direction))) {
      fail('bad claim of an outing');
    }
  }
  final paid = <int>{};
  for (final entry in transactions) {
    final outingId = entry.outingId;
    if (outingId == null) continue;
    if (!outingIds.contains(outingId) || !paid.add(outingId)) {
      fail('bad expense of an outing');
    }
  }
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

const _moneyKeys = {
  'accounts': ['openingBalance'],
  'transactions': ['amount'],
  'recurring': ['amount'],
  'recurringDues': ['amount'],
  'budgets': ['monthlyLimit'],
  'goals': ['targetAmount', 'savedAmount'],
  'prices': ['price'],
  'investments': ['amount'],
  'investmentTopUps': ['amount'],
  'sales': ['amount'],
  'gifts': ['amount'],
  'creditServices': ['creditLimit'],
  'debts': ['total', 'paidBefore', 'monthly', 'cashPart'],
  'investmentPayments': ['amount'],
  'claims': ['amount'],
  'claimPayments': ['amount'],
  'outingCosts': ['amount'],
  'outingShares': ['amount'],
};

/// Older files hold whole units. Anything that is not a whole number is left
/// for the checks that follow to refuse.
void _storeHundredths(Map<String, dynamic> json) {
  for (final MapEntry(key: list, value: keys) in _moneyKeys.entries) {
    final rows = json[list];
    if (rows is! List) continue;
    for (final row in rows) {
      if (row is! Map<String, dynamic>) continue;
      for (final key in keys) {
        final value = row[key];
        if (value is int) row[key] = value * moneyScale;
      }
    }
  }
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

T _enum<T extends Enum>(List<T> values, Map<String, dynamic> row, String key) {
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

DateTime? _enteredAt(Map<String, dynamic> row, int version) =>
    version >= 16 && row['enteredAt'] != null
    ? _date(row, 'enteredAt')
    : null;

Set<int> _uniqueIds(Iterable<int> ids) {
  final seen = <int>{};
  for (final id in ids) {
    if (!seen.add(id)) throw const BackupFormatException('duplicate id');
  }
  return seen;
}
