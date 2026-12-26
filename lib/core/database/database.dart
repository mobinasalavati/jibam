import 'package:drift/drift.dart';

import 'connection/connection.dart';

part 'database.g.dart';

// Persisted by index via intEnum<T>() — append-only, never reorder or remove values.
enum AccountType { cash, bank }

// Persisted by index via intEnum<T>() — append-only, never reorder or remove values.
enum CategoryKind { income, expense }

// Persisted by index via intEnum<T>() — append-only, never reorder or remove values.
enum TransactionType { income, expense, transfer }

// Persisted by index via intEnum<T>() — append-only, never reorder or remove values.
enum RecurrenceFrequency { daily, weekly, monthly, yearly }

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
  IntColumn get toAccountId =>
      integer().nullable().references(Accounts, #id)();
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
}

@DriftDatabase(
  tables: [
    Accounts,
    Categories,
    TransactionEntries,
    RecurringTransactions,
    Budgets,
    Goals,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedDefaultCategories();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(budgets);
            await m.createTable(goals);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  Future<void> _seedDefaultCategories() async {
    const expenseCategories = [
      ('خوراکی', 'food'),
      ('حمل‌ونقل', 'transport'),
      ('قبض', 'bills'),
      ('مسکن', 'housing'),
      ('سرگرمی', 'entertainment'),
      ('سلامت', 'health'),
      ('خرید', 'shopping'),
      ('متفرقه', 'other'),
    ];
    const incomeCategories = [
      ('حقوق', 'salary'),
      ('هدیه', 'gift'),
      ('متفرقه', 'other'),
    ];

    for (final (name, icon) in expenseCategories) {
      await into(categories).insert(
        CategoriesCompanion.insert(
          name: name,
          icon: icon,
          kind: CategoryKind.expense,
          isDefault: const Value(true),
        ),
      );
    }
    for (final (name, icon) in incomeCategories) {
      await into(categories).insert(
        CategoriesCompanion.insert(
          name: name,
          icon: icon,
          kind: CategoryKind.income,
          isDefault: const Value(true),
        ),
      );
    }
  }
}
