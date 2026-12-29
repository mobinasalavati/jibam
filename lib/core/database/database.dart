import '../utils/currency_format.dart';
import 'package:drift/drift.dart';

import 'connection/connection.dart';
import 'gold_migration.dart';

part 'database.g.dart';

// Persisted by index via intEnum<T>() — append-only, never reorder or remove values.
enum AccountType { cash, bank }

// Persisted by index via intEnum<T>() — append-only, never reorder or remove values.
enum CategoryKind { income, expense }

// Persisted by index via intEnum<T>() — append-only, never reorder or remove values.
enum TransactionType { income, expense, transfer }

// Persisted by index via intEnum<T>() — append-only, never reorder or remove values.
enum RecurrenceFrequency { daily, weekly, monthly, yearly }

// Persisted by index via intEnum<T>() — append-only, never reorder or remove values.
enum InvestmentKind { goldMelted, goldJewelry, coin, currency, crypto, stock }

// Persisted by index via intEnum<T>() — append-only, never reorder or remove values.
enum CoinType { emami, azadi, half, quarter, gram, parsian }

// Persisted by index via intEnum<T>() — append-only, never reorder or remove values.
enum DebtKind { loan, purchase, investment }

// Persisted by index via intEnum<T>() — append-only, never reorder or remove values.
enum ClaimDirection { theyOwe, iOwe }

class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get type => intEnum<AccountType>()();
  IntColumn get openingBalance => integer().withDefault(const Constant(0))();
}

@DataClassName('Category')
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get icon => text()();
  IntColumn get kind => intEnum<CategoryKind>()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
}

@DataClassName('TransactionEntry')
class TransactionEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get amount => integer()();
  DateTimeColumn get date => dateTime()();
  IntColumn get accountId => integer().references(Accounts, #id)();
  IntColumn get categoryId =>
      integer().nullable().references(Categories, #id)();
  TextColumn get note => text().withDefault(const Constant(''))();
  IntColumn get type => intEnum<TransactionType>()();
  IntColumn get toAccountId => integer().nullable().references(Accounts, #id)();

  /// My share of an outing. It changes only through the outing.
  IntColumn get outingId => integer().nullable().references(Outings, #id)();

  /// The gift this expense is. A bought gift's expense changes only through
  /// the gift; a [GiftSource.picked] one stays the user's own.
  IntColumn get giftId => integer().nullable().references(Gifts, #id)();

  /// The loan or installment purchase this expense pays off.
  IntColumn get debtId => integer().nullable().references(Debts, #id)();

  /// Paid before the current schedule was set, so it covers no installment.
  BoolColumn get beforeSchedule => boolean().nullable()();

  /// The goal this expense bought. It counts in reports, not in limits.
  IntColumn get goalId => integer().nullable().references(Goals, #id)();

  /// The recurring cost this expense pays. One expense at most for each,
  /// held by the index `one_payment_per_due`.
  IntColumn get dueId => integer().nullable().references(RecurringDues, #id)();

  /// When it was typed in, which orders the rows of one day. Null for rows
  /// from before version 17.
  DateTimeColumn get enteredAt =>
      dateTime().nullable().clientDefault(DateTime.now)();
}

/// Recurring transfers are not supported: `type` must be `income` or
/// `expense`. There is no `toAccountId` here (unlike `TransactionEntries`),
/// so a `transfer` row would have nowhere to credit the transferred amount.
class RecurringTransactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get amount => integer()();
  IntColumn get accountId => integer().references(Accounts, #id)();
  IntColumn get categoryId =>
      integer().nullable().references(Categories, #id)();
  TextColumn get note => text().withDefault(const Constant(''))();
  IntColumn get type => intEnum<TransactionType>()();
  IntColumn get frequency => intEnum<RecurrenceFrequency>()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get lastGeneratedDate => dateTime()();

  /// The start date is itself the first time due, not one period before it.
  BoolColumn get startIsDue => boolean().withDefault(const Constant(false))();
}

/// One time a recurring cost has come due. It is paid when an expense points
/// at it; recurring income has no such rows.
class RecurringDues extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get recurringId => integer().references(RecurringTransactions, #id)();

  /// The calendar day as yyyymmdd, so that no time zone can move it.
  IntColumn get day => integer()();
  IntColumn get amount => integer()();

  /// Set aside without an expense.
  BoolColumn get skipped => boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {recurringId, day},
  ];
}

/// The monthly limit of an expense category. A row without a limit only
/// marks the category as fixed.
class Budgets extends Table {
  IntColumn get categoryId => integer().references(Categories, #id)();
  IntColumn get monthlyLimit => integer().nullable()();

  /// A cost such as rent: no early notice, and never cut by a suggestion.
  BoolColumn get isFixed => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {categoryId};
}

class Goals extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get targetAmount => integer()();
  IntColumn get savedAmount => integer().withDefault(const Constant(0))();
  DateTimeColumn get targetDate => dateTime()();

  /// Whether the money in investments is part of what is saved for this goal.
  BoolColumn get countsInvestments =>
      boolean().withDefault(const Constant(false))();

  /// When it was bought; null while it is still being saved for.
  DateTimeColumn get doneAt => dateTime().nullable()();

  /// Investments are to be sold for it and no sale is recorded yet.
  BoolColumn get salePending => boolean().withDefault(const Constant(false))();

  /// A house or a car, apart from the everyday things.
  BoolColumn get isBig => boolean().withDefault(const Constant(true))();

  /// 1 to 3: how much it is wanted. It orders the goals, nothing else.
  IntColumn get stars => integer().withDefault(const Constant(1))();
}

/// Today's price of one unit of a held item, typed by the user. [key] is
/// `priceKey`.
class ItemPrices extends Table {
  TextColumn get key => text()();
  IntColumn get price => integer()();
  DateTimeColumn get date => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}

/// The monthly saving the user wrote (row 1); no row means it is worked out.
class SavingPlans extends Table {
  IntColumn get id => integer()();
  IntColumn get monthly => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Something bought to keep its value. It is not an expense, so it is kept
/// apart from the transactions.
class Investments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get amount => integer()();
  DateTimeColumn get date => dateTime()();
  IntColumn get kind => intEnum<InvestmentKind>()();
  IntColumn get coinType => intEnum<CoinType>().nullable()();

  /// The weight of one Parsian coin in soot.
  IntColumn get coinSoot => integer().nullable()();
  TextColumn get name => text().withDefault(const Constant(''))();

  /// Soot of gold, a number of coins, or units of what [name] says.
  RealColumn get quantity => real().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// Anything else to remember, such as the price of gold that day.
  TextColumn get description => text().nullable()();

  /// When it was typed in, which orders the rows of one day. Null for rows
  /// from before version 17.
  DateTimeColumn get enteredAt =>
      dateTime().nullable().clientDefault(DateTime.now)();
}

/// More money paid later for a purchase, such as a bracelet that was resized.
/// It is part of that purchase, but counts on its own date.
class InvestmentTopUps extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get investmentId => integer().references(Investments, #id)();
  IntColumn get amount => integer()();
  DateTimeColumn get date => dateTime()();

  /// Added to the purchase's quantity, in the same unit.
  RealColumn get quantity => real().nullable()();

  /// When it was typed in, which orders the rows of one day. Null for rows
  /// from before version 17.
  DateTimeColumn get enteredAt =>
      dateTime().nullable().clientDefault(DateTime.now)();
}

/// Where a gift came from. Persisted by index: append only.
enum GiftSource { bought, investment, earlier, picked, received }

/// Something given to someone, or got from them ([GiftSource.received]).
class Gifts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get person => text()();
  TextColumn get title => text()();
  IntColumn get source => intEnum<GiftSource>()();

  /// Unknown for some gifts given before the app.
  DateTimeColumn get date => dateTime().nullable()();
  IntColumn get amount => integer().nullable()();

  /// What left the investments, or the coin or gold received.
  IntColumn get kind => intEnum<InvestmentKind>().nullable()();
  IntColumn get coinType => intEnum<CoinType>().nullable()();
  IntColumn get coinSoot => integer().nullable()();
  TextColumn get name => text().withDefault(const Constant(''))();
  RealColumn get quantity => real().nullable()();
  TextColumn get occasion => text().withDefault(const Constant(''))();

  /// A received coin or gold that counts among the investments.
  BoolColumn get toInvestments =>
      boolean().withDefault(const Constant(false))();
}

/// A sale of an item, not of one purchase. [amount] is the money received.
class InvestmentSales extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get amount => integer()();
  DateTimeColumn get date => dateTime()();
  IntColumn get kind => intEnum<InvestmentKind>()();
  IntColumn get coinType => intEnum<CoinType>().nullable()();
  IntColumn get coinSoot => integer().nullable()();
  TextColumn get name => text().withDefault(const Constant(''))();
  RealColumn get quantity => real()();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get description => text().nullable()();

  /// When it was typed in, which orders the rows of one day. Null for rows
  /// from before version 17.
  DateTimeColumn get enteredAt =>
      dateTime().nullable().clientDefault(DateTime.now)();
}

/// A service that sells on credit up to a limit, such as SnapPay. What is left
/// of the limit is never stored (`debts/domain/credit_math.dart`).
class CreditServices extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get creditLimit => integer()();
}

/// A loan or an installment purchase. What remains is never stored.
class Debts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get kind => intEnum<DebtKind>()();

  /// For an investment debt, the name, total and date are the investment's.
  TextColumn get name => text().withDefault(const Constant(''))();
  IntColumn get total => integer().nullable()();
  DateTimeColumn get date => dateTime().nullable()();

  /// Paid before it was recorded here.
  IntColumn get paidBefore => integer().withDefault(const Constant(0))();
  IntColumn get monthly => integer().nullable()();
  DateTimeColumn get firstDue => dateTime().nullable()();

  /// Installments that differ from month to month (`installment_plan.dart`),
  /// in place of [monthly] and [firstDue].
  TextColumn get installments => text().nullable()();
  IntColumn get investmentId =>
      integer().nullable().unique().references(Investments, #id)();

  /// The credit service a purchase was made with.
  IntColumn get serviceId =>
      integer().nullable().references(CreditServices, #id)();

  /// The part of such a purchase paid in cash, which takes no credit.
  IntColumn get cashPart => integer().withDefault(const Constant(0))();
}

/// An installment of an investment. Unlike other payments it is no expense.
class InvestmentPayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get debtId => integer().references(Debts, #id)();
  IntColumn get amount => integer()();
  DateTimeColumn get date => dateTime()();
  TextColumn get note => text().withDefault(const Constant(''))();
  BoolColumn get beforeSchedule => boolean().nullable()();

  /// When it was typed in, which orders the rows of one day. Null for rows
  /// from before version 17.
  DateTimeColumn get enteredAt =>
      dateTime().nullable().clientDefault(DateTime.now)();
}

/// Money owed to or by a person. It is never a transaction, and what remains
/// is never stored.
class Claims extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get person => text()();
  IntColumn get direction => intEnum<ClaimDirection>()();
  IntColumn get amount => integer()();
  DateTimeColumn get date => dateTime()();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// The friend of an outing this claim is with. It changes only through the
  /// outing, settling excepted.
  IntColumn get outingPersonId =>
      integer().nullable().references(OutingPeople, #id)();
}

/// Part or all of a claim being settled.
class ClaimPayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get claimId => integer().references(Claims, #id)();
  IntColumn get amount => integer()();
  DateTimeColumn get date => dateTime()();
}

/// An outing several people paid for.
class Outings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  DateTimeColumn get date => dateTime()();
  IntColumn get categoryId => integer().references(Categories, #id)();
}

/// The order of an outing's people is their id order: they are only appended.
@DataClassName('OutingPerson')
class OutingPeople extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get outingId => integer().references(Outings, #id)();
  TextColumn get name => text()();
  BoolColumn get isMe => boolean()();
}

class OutingCosts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get outingId => integer().references(Outings, #id)();
  IntColumn get payerId => integer().references(OutingPeople, #id)();
  IntColumn get amount => integer()();
  TextColumn get note => text().withDefault(const Constant(''))();
}

/// Who took part in a cost. No amount means an equal share.
class OutingShares extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get costId => integer().references(OutingCosts, #id)();
  IntColumn get personId => integer().references(OutingPeople, #id)();
  IntColumn get amount => integer().nullable()();
}

/// Things to tell the user once. A row goes away when they close it.
class Notices extends Table {
  TextColumn get key => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    Accounts,
    Categories,
    TransactionEntries,
    RecurringTransactions,
    RecurringDues,
    Budgets,
    Goals,
    ItemPrices,
    SavingPlans,
    Investments,
    InvestmentSales,
    InvestmentTopUps,
    Gifts,
    Notices,
    CreditServices,
    Debts,
    InvestmentPayments,
    Claims,
    ClaimPayments,
    Outings,
    OutingPeople,
    OutingCosts,
    OutingShares,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? openConnection());

  @override
  int get schemaVersion => 18;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(_onePaymentPerDue);
      await _seedDefaultCategories();
    },
    // Not one transaction, and the version is saved last: every step has
    // to be safe to run again.
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(budgets);
        await m.createTable(goals);
      }
      if (from < 3) await _updateDefaultCategories();
      if (from < 4) {
        await m.createTable(investments);
        await m.createTable(investmentSales);
        await m.createTable(notices);
      }
      if (from < 5) {
        await m.createTable(debts);
        await m.createTable(investmentPayments);
        await _addMissingColumn(
          m,
          transactionEntries,
          transactionEntries.debtId,
        );
        await _addMissingColumn(
          m,
          transactionEntries,
          transactionEntries.beforeSchedule,
        );
      }
      if (from < 6) {
        await m.createTable(claims);
        await m.createTable(claimPayments);
      }
      if (from < 7) {
        await m.createTable(outings);
        await m.createTable(outingPeople);
        await m.createTable(outingCosts);
        await m.createTable(outingShares);
        await _addMissingColumn(
          m,
          transactionEntries,
          transactionEntries.outingId,
        );
        await _addMissingColumn(m, claims, claims.outingPersonId);
      }
      if (from < 8) {
        await _addMissingColumn(m, goals, goals.countsInvestments);
        await m.createTable(investmentTopUps);
      }
      if (from < 9) {
        await m.createTable(gifts);
        await _addMissingColumn(
          m,
          transactionEntries,
          transactionEntries.giftId,
        );
      }
      if (from < 10) {
        await _addMissingColumn(m, investments, investments.description);
        await _addMissingColumn(
          m,
          investmentSales,
          investmentSales.description,
        );
      }
      // Last, as it reads transactions with all their current columns.
      if (from < 11) {
        await _addMissingColumn(m, gifts, gifts.occasion);
        await _addMissingColumn(m, gifts, gifts.toInvestments);
      }
      if (from < 13) {
        await _addMissingColumn(m, debts, debts.installments);
      }
      // Before the gold move, which reads transactions and rules whole.
      if (from < 14) {
        await m.createTable(recurringDues);
        await _addMissingColumn(
          m,
          transactionEntries,
          transactionEntries.dueId,
        );
        await _addMissingColumn(
          m,
          recurringTransactions,
          recurringTransactions.startIsDue,
        );
        await customStatement(_onePaymentPerDue);
      }
      if (from < 15) {
        await m.createTable(itemPrices);
        await m.createTable(savingPlans);
        await _addMissingColumn(m, goals, goals.doneAt);
        await _addMissingColumn(m, goals, goals.salePending);
        await _addMissingColumn(
          m,
          transactionEntries,
          transactionEntries.goalId,
        );
        // A goal with no saved amount of its own can only be saved for
        // through the investments, so it counts them.
        await customStatement(
          'UPDATE goals SET counts_investments = 1 WHERE saved_amount = 0',
        );
      }
      // Before the gold move too. Older than 5, `debts` was just created whole.
      if (from < 16) {
        await m.createTable(creditServices);
        await _addMissingColumn(m, debts, debts.serviceId);
        await _addMissingColumn(m, debts, debts.cashPart);
      }
      // Before the gold move too. Tables made just above have it already.
      if (from < 17) {
        await _addMissingColumn(
          m,
          transactionEntries,
          transactionEntries.enteredAt,
        );
        await _addMissingColumn(m, investments, investments.enteredAt);
        await _addMissingColumn(m, investmentTopUps, investmentTopUps.enteredAt);
        await _addMissingColumn(m, investmentSales, investmentSales.enteredAt);
        await _addMissingColumn(
          m,
          investmentPayments,
          investmentPayments.enteredAt,
        );
      }
      // Before the gold move too. Older than 2, `goals` was just created whole.
      if (from < 18) {
        await _addMissingColumn(m, goals, goals.isBig);
        await _addMissingColumn(m, goals, goals.stars);
      }
      if (from < 4) await moveGoldToInvestments(this);
      // After everything that copies amounts.
      if (from < 12) await _storeHundredths();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON;');
    },
  );

  static const _onePaymentPerDue =
      'CREATE UNIQUE INDEX IF NOT EXISTS one_payment_per_due '
      'ON transaction_entries (due_id)';

  static const _moneyColumns = {
    'accounts': ['opening_balance'],
    'transaction_entries': ['amount'],
    'recurring_transactions': ['amount'],
    'recurring_dues': ['amount'],
    'budgets': ['monthly_limit'],
    'goals': ['target_amount', 'saved_amount'],
    'item_prices': ['price'],
    'saving_plans': ['monthly'],
    'investments': ['amount'],
    'investment_top_ups': ['amount'],
    'investment_sales': ['amount'],
    'gifts': ['amount'],
    'credit_services': ['credit_limit'],
    'debts': ['total', 'paid_before', 'monthly', 'cash_part'],
    'investment_payments': ['amount'],
    'claims': ['amount'],
    'claim_payments': ['amount'],
    'outing_costs': ['amount'],
    'outing_shares': ['amount'],
  };

  /// Money moves from whole units to hundredths. The version is written in the
  /// same transaction, so a half-done upgrade can never multiply twice.
  Future<void> _storeHundredths() => transaction(() async {
    for (final MapEntry(key: table, value: columns) in _moneyColumns.entries) {
      final changes = [for (final c in columns) '$c = $c * $moneyScale'];
      await customStatement('UPDATE $table SET ${changes.join(', ')}');
    }
    await customStatement('PRAGMA user_version = 12');
  });

  Future<void> _addMissingColumn(
    Migrator m,
    TableInfo table,
    GeneratedColumn column,
  ) async {
    final columns = await customSelect(
      'PRAGMA table_info(${table.actualTableName})',
    ).get();
    if (columns.any((c) => c.read<String>('name') == column.name)) return;
    await m.addColumn(table, column);
  }

  static const _expenseCategories = [
    ('خوراک و کافه', 'food'),
    ('حمل‌ونقل', 'transport'),
    ('خرید و لوازم', 'shopping'),
    ('آرایشی و بهداشتی', 'cosmetics'),
    ('لیزر', 'laser'),
    ('آرایشگاه', 'salon'),
    ('پزشک و درمان', 'health'),
    ('ورزش', 'sport'),
    ('آموزش و فرهنگ', 'education'),
    ('اینترنت و اشتراک', 'internet'),
    ('اقساط', 'installments'),
    ('هدیه', 'gift'),
    ('کمک و خیریه', 'charity'),
    ('قبض', 'bills'),
    ('مسکن', 'housing'),
    ('سرگرمی', 'entertainment'),
    ('سایر', 'other'),
  ];
  static const _incomeCategories = [
    ('حقوق', 'salary'),
    ('هدیه', 'gift'),
    ('سایر', 'other'),
  ];

  Future<void> _seedDefaultCategories() async {
    for (final (name, icon) in _expenseCategories) {
      await _addDefaultCategory(name, icon, CategoryKind.expense);
    }
    for (final (name, icon) in _incomeCategories) {
      await _addDefaultCategory(name, icon, CategoryKind.income);
    }
  }

  Future<void> _addDefaultCategory(
    String name,
    String icon,
    CategoryKind kind,
  ) => into(categories).insert(
    CategoriesCompanion.insert(
      name: name,
      icon: icon,
      kind: kind,
      isDefault: const Value(true),
    ),
  );

  /// Brings the default categories of schema 2 up to the current list. Those
  /// the user made or renamed are left alone.
  Future<void> _updateDefaultCategories() async {
    const renamed = {
      'خوراکی': 'خوراک و کافه',
      'سلامت': 'پزشک و درمان',
      'خرید': 'خرید و لوازم',
      'متفرقه': 'سایر',
    };
    var all = await select(categories).get();
    if (!all.any((c) => c.isDefault)) return;
    bool taken(String name, CategoryKind kind) =>
        all.any((c) => c.name == name && c.kind == kind);

    for (final category in all) {
      final name = renamed[category.name];
      if (!category.isDefault || name == null || taken(name, category.kind)) {
        continue;
      }
      await (update(categories)..where((c) => c.id.equals(category.id))).write(
        CategoriesCompanion(name: Value(name)),
      );
    }
    all = await select(categories).get();
    for (final (name, icon) in _expenseCategories) {
      if (!taken(name, CategoryKind.expense)) {
        await _addDefaultCategory(name, icon, CategoryKind.expense);
      }
    }
  }
}
