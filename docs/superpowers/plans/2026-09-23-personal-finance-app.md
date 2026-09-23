# اپلیکیشن مدیریت امور مالی شخصی — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a Flutter app (Android-first, iOS-ready) that lets the user track income/expense/transfer transactions across multiple accounts, manage categories, automate recurring transactions, view monthly reports, and lock the app with PIN/biometrics — all stored locally with no backend.

**Architecture:** Flutter + Riverpod for state, Drift (SQLite) for local storage with reactive streams, feature-first folder structure. Financial math (account balances, monthly summaries, category totals, recurring-occurrence scheduling) lives in small pure Dart functions that are unit-tested in isolation from the database and UI.

**Tech Stack:** Flutter, flutter_riverpod, drift + sqlite3_flutter_libs, path_provider, local_auth, flutter_secure_storage, crypto, fl_chart, intl

**Reference spec:** [docs/superpowers/specs/2026-09-23-personal-finance-app-design.md](../specs/2026-09-23-personal-finance-app-design.md)

---

## Naming & design decisions locked in by this plan

These fill gaps the spec left open. If any of these turn out wrong, fix them before starting the affected task, not silently mid-task.

- **Project name:** `financial_management` (Dart identifier; the folder stays `financial-management`). Android org: `com.mobinasalavati` — change later in `android/app/build.gradle` (`applicationId`) and `MainActivity.kt`'s package if you want a different one.
- **Amounts** are stored as whole integers (Toman has no subunit worth tracking) — a `Transaction`/`Account` amount field is `int`, never `double`, to avoid floating point rounding.
- **Numbers are displayed with Latin digits** (`1,250,000 تومان`), not Persian-Indic digits — keeps the amount `TextFormField` (numeric keyboard) trivial to parse. Labels/UI text are Persian.
- **Dates use the Gregorian calendar** internally and in date pickers (`showDatePicker` with default Gregorian). Jalali calendar support was not requested in the spec and is out of scope for V1.
- **Account opening balance is set once at creation and is not editable afterward** — editing an account only changes its name/type. This keeps "current balance" derivable purely from `openingBalance + transactions`, with a single source of truth (no cache to keep in sync).
- **Security is opt-in, disabled by default.** A fresh install has no PIN and is never locked. The user turns it on from Settings, at which point PIN (and biometrics, if available) is required from then on. This avoids ever locking the user out of a fresh install with no PIN configured.
- **Category icons** are stored as a short string key (e.g. `"food"`) that maps to a fixed `IconData` in code — not a raw icon codepoint, which is fragile across Flutter/Material icon font versions.

---

## Phase A — Project setup

### Task 1: Create the Flutter project and add dependencies

**Files:**
- Create: entire Flutter project skeleton (via `flutter create`)
- Modify: `pubspec.yaml`

- [ ] **Step 1: Scaffold the Flutter project in the current directory**

Run (from `C:\Users\Mobina\Desktop\Projects\Flutter\financial-management`):

```bash
flutter create --org com.mobinasalavati --project-name financial_management --platforms=android,ios .
```

Expected: Flutter prints `Wrote N files.` and creates `lib/`, `android/`, `ios/`, `test/`, `pubspec.yaml`, etc. It will not touch the existing `docs/` folder.

- [ ] **Step 2: Add runtime dependencies**

```bash
flutter pub add flutter_riverpod drift sqlite3_flutter_libs path_provider path local_auth flutter_secure_storage crypto fl_chart intl
```

Expected: `pubspec.yaml` gains these under `dependencies:` and `flutter pub get` runs automatically with no errors.

- [ ] **Step 3: Add dev dependencies for Drift code generation**

```bash
flutter pub add --dev build_runner drift_dev
```

Expected: `pubspec.yaml` gains `build_runner` and `drift_dev` under `dev_dependencies:`.

- [ ] **Step 4: Verify the default counter app builds**

```bash
flutter analyze
```

Expected: `No issues found!` (the stock `flutter create` template is clean).

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "chore: scaffold Flutter project with core dependencies"
```

---

### Task 2: Configure Android and iOS for biometric authentication

`local_auth` requires `MainActivity` to extend `FlutterFragmentActivity` (not the default `FlutterActivity`) on Android, plus a manifest permission. iOS needs a usage-description string. Doing this now avoids a confusing runtime crash later when the security feature is wired up.

**Files:**
- Modify: `android/app/src/main/kotlin/com/mobinasalavati/financial_management/MainActivity.kt`
- Modify: `android/app/src/main/AndroidManifest.xml`
- Modify: `ios/Runner/Info.plist`

- [ ] **Step 1: Change MainActivity to FlutterFragmentActivity**

Replace the contents of `android/app/src/main/kotlin/com/mobinasalavati/financial_management/MainActivity.kt` with:

```kotlin
package com.mobinasalavati.financial_management

import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity()
```

- [ ] **Step 2: Add the biometric permission to the manifest**

In `android/app/src/main/AndroidManifest.xml`, add this line as a direct child of `<manifest>`, before `<application>`:

```xml
<uses-permission android:name="android.permission.USE_BIOMETRIC" />
```

- [ ] **Step 3: Add the Face ID usage description to iOS (for when a Mac becomes available)**

In `ios/Runner/Info.plist`, add this key/value pair inside the top-level `<dict>`:

```xml
<key>NSFaceIDUsageDescription</key>
<string>برای باز کردن قفل اپلیکیشن از Face ID استفاده می‌شود</string>
```

- [ ] **Step 4: Verify Android still builds**

```bash
flutter build apk --debug
```

Expected: `Built build\app\outputs\flutter-apk\app-debug.apk`.

- [ ] **Step 5: Commit**

```bash
git add android ios
git commit -m "chore: configure Android/iOS for local_auth biometrics"
```

---

## Phase B — Core database and pure financial logic

### Task 3: Define the Drift database schema

**Files:**
- Create: `lib/core/database/database.dart`

- [ ] **Step 1: Write the schema, enums, and seed data**

```dart
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

enum AccountType { cash, bank }

enum CategoryKind { income, expense }

enum TransactionType { income, expense, transfer }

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

@DriftDatabase(
  tables: [Accounts, Categories, TransactionEntries, RecurringTransactions],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedDefaultCategories();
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

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'app.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }
}
```

Note: `AppDatabase`'s constructor accepts an optional `QueryExecutor` so tests can pass `NativeDatabase.memory()` instead of hitting the real file system.

- [ ] **Step 2: Commit**

```bash
git add lib/core/database/database.dart
git commit -m "feat: define Drift schema for accounts, categories, transactions, recurring transactions"
```

(Nothing to run yet — `database.g.dart` doesn't exist, so this file won't compile until Task 4 generates it.)

---

### Task 4: Generate Drift code and verify category seeding

**Files:**
- Create: `lib/core/database/database.g.dart` (generated, do not hand-edit)
- Create: `lib/core/database/database_provider.dart`
- Test: `test/core/database/database_test.dart`

- [ ] **Step 1: Run code generation**

```bash
dart run build_runner build --delete-conflicting-outputs
```

Expected: ends with `[INFO] Succeeded after ...` and `lib/core/database/database.g.dart` now exists.

- [ ] **Step 2: Write the seeding test**

```dart
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('seeds 8 default expense categories and 3 default income categories', () async {
    final allCategories = await db.select(db.categories).get();

    expect(allCategories.length, 11);
    expect(
      allCategories.where((c) => c.kind == CategoryKind.expense).length,
      8,
    );
    expect(
      allCategories.where((c) => c.kind == CategoryKind.income).length,
      3,
    );
    expect(allCategories.every((c) => c.isDefault), isTrue);
  });
}
```

- [ ] **Step 3: Run the test**

```bash
flutter test test/core/database/database_test.dart
```

Expected: `All tests passed!`

- [ ] **Step 4: Add the Riverpod database provider**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
```

- [ ] **Step 5: Commit**

```bash
git add lib/core/database test/core/database
git commit -m "feat: generate Drift code, add database provider, verify default category seeding"
```

---

### Task 5: Pure financial calculation functions (TDD)

These functions are the single source of truth for every number shown in the app (account balances, dashboard totals, report figures). They take plain data in and return plain numbers out — no database, no widgets — so they're fast and trivial to test exhaustively.

**Files:**
- Create: `lib/core/finance/finance_calculator.dart`
- Test: `test/core/finance/finance_calculator_test.dart`

- [ ] **Step 1: Write the failing tests**

```dart
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/finance/finance_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionEntry _tx({
  required int amount,
  required TransactionType type,
  required int accountId,
  int? toAccountId,
  int? categoryId,
  DateTime? date,
}) {
  return TransactionEntry(
    id: 0,
    amount: amount,
    date: date ?? DateTime(2026, 1, 15),
    accountId: accountId,
    categoryId: categoryId,
    note: '',
    type: type,
    toAccountId: toAccountId,
  );
}

void main() {
  group('calculateAccountBalance', () {
    test('adds income and subtracts expense for the given account', () {
      final balance = calculateAccountBalance(
        openingBalance: 1000,
        accountId: 1,
        transactions: [
          _tx(amount: 500, type: TransactionType.income, accountId: 1),
          _tx(amount: 200, type: TransactionType.expense, accountId: 1),
        ],
      );
      expect(balance, 1300);
    });

    test('subtracts a transfer from the source account and ignores unrelated accounts', () {
      final balance = calculateAccountBalance(
        openingBalance: 1000,
        accountId: 1,
        transactions: [
          _tx(amount: 300, type: TransactionType.transfer, accountId: 1, toAccountId: 2),
          _tx(amount: 999, type: TransactionType.expense, accountId: 99),
        ],
      );
      expect(balance, 700);
    });

    test('adds a transfer to the destination account', () {
      final balance = calculateAccountBalance(
        openingBalance: 0,
        accountId: 2,
        transactions: [
          _tx(amount: 300, type: TransactionType.transfer, accountId: 1, toAccountId: 2),
        ],
      );
      expect(balance, 300);
    });
  });

  group('calculateTotalBalance', () {
    test('sums opening balances plus income minus expense, ignoring transfers', () {
      final total = calculateTotalBalance(
        accounts: [
          Account(id: 1, name: 'نقدی', type: AccountType.cash, openingBalance: 1000),
          Account(id: 2, name: 'بانک', type: AccountType.bank, openingBalance: 2000),
        ],
        transactions: [
          _tx(amount: 500, type: TransactionType.income, accountId: 1),
          _tx(amount: 200, type: TransactionType.expense, accountId: 2),
          _tx(amount: 300, type: TransactionType.transfer, accountId: 1, toAccountId: 2),
        ],
      );
      expect(total, 1000 + 2000 + 500 - 200);
    });
  });

  group('calculateMonthlySummary', () {
    test('sums income and expense within the given month, excluding transfers and other months', () {
      final summary = calculateMonthlySummary(
        transactions: [
          _tx(amount: 1000, type: TransactionType.income, accountId: 1, date: DateTime(2026, 3, 5)),
          _tx(amount: 400, type: TransactionType.expense, accountId: 1, date: DateTime(2026, 3, 20)),
          _tx(amount: 999, type: TransactionType.transfer, accountId: 1, toAccountId: 2, date: DateTime(2026, 3, 20)),
          _tx(amount: 5000, type: TransactionType.income, accountId: 1, date: DateTime(2026, 2, 1)),
        ],
        year: 2026,
        month: 3,
      );
      expect(summary.totalIncome, 1000);
      expect(summary.totalExpense, 400);
    });
  });

  group('calculateCategoryTotals', () {
    test('sums expense amounts per category within the given month', () {
      final totals = calculateCategoryTotals(
        transactions: [
          _tx(amount: 100, type: TransactionType.expense, accountId: 1, categoryId: 1, date: DateTime(2026, 3, 1)),
          _tx(amount: 50, type: TransactionType.expense, accountId: 1, categoryId: 1, date: DateTime(2026, 3, 2)),
          _tx(amount: 200, type: TransactionType.expense, accountId: 1, categoryId: 2, date: DateTime(2026, 3, 3)),
          _tx(amount: 999, type: TransactionType.income, accountId: 1, categoryId: 3, date: DateTime(2026, 3, 4)),
          _tx(amount: 999, type: TransactionType.expense, accountId: 1, categoryId: 1, date: DateTime(2026, 4, 1)),
        ],
        year: 2026,
        month: 3,
      );
      expect(totals, {1: 150, 2: 200});
    });
  });
}
```

- [ ] **Step 2: Run the tests to see them fail**

```bash
flutter test test/core/finance/finance_calculator_test.dart
```

Expected: fails to compile — `finance_calculator.dart` doesn't exist yet.

- [ ] **Step 3: Implement the calculator**

```dart
import '../database/database.dart';

int calculateAccountBalance({
  required int openingBalance,
  required int accountId,
  required List<TransactionEntry> transactions,
}) {
  var balance = openingBalance;
  for (final t in transactions) {
    if (t.accountId == accountId) {
      switch (t.type) {
        case TransactionType.income:
          balance += t.amount;
        case TransactionType.expense:
        case TransactionType.transfer:
          balance -= t.amount;
      }
    }
    if (t.toAccountId == accountId && t.type == TransactionType.transfer) {
      balance += t.amount;
    }
  }
  return balance;
}

/// Sums every account's opening balance plus all income minus all expense.
/// Transfers between the user's own accounts are intentionally excluded:
/// they debit one account and credit another, netting to zero across the
/// total.
int calculateTotalBalance({
  required List<Account> accounts,
  required List<TransactionEntry> transactions,
}) {
  var total = accounts.fold<int>(0, (sum, a) => sum + a.openingBalance);
  for (final t in transactions) {
    if (t.type == TransactionType.income) total += t.amount;
    if (t.type == TransactionType.expense) total -= t.amount;
    // Transfers move money between the user's own accounts, so they net
    // to zero across the total.
  }
  return total;
}

class MonthlySummary {
  const MonthlySummary({required this.totalIncome, required this.totalExpense});
  final int totalIncome;
  final int totalExpense;
}

MonthlySummary calculateMonthlySummary({
  required List<TransactionEntry> transactions,
  required int year,
  required int month,
}) {
  var income = 0;
  var expense = 0;
  for (final t in transactions) {
    if (t.date.year != year || t.date.month != month) continue;
    if (t.type == TransactionType.income) income += t.amount;
    if (t.type == TransactionType.expense) expense += t.amount;
  }
  return MonthlySummary(totalIncome: income, totalExpense: expense);
}

Map<int, int> calculateCategoryTotals({
  required List<TransactionEntry> transactions,
  required int year,
  required int month,
}) {
  final totals = <int, int>{};
  for (final t in transactions) {
    if (t.date.year != year || t.date.month != month) continue;
    if (t.type != TransactionType.expense) continue;
    final categoryId = t.categoryId;
    if (categoryId == null) continue;
    totals[categoryId] = (totals[categoryId] ?? 0) + t.amount;
  }
  return totals;
}
```

- [ ] **Step 4: Run the tests again**

```bash
flutter test test/core/finance/finance_calculator_test.dart
```

Expected: `All tests passed!`

- [ ] **Step 5: Commit**

```bash
git add lib/core/finance test/core/finance
git commit -m "feat: add pure financial calculation functions with unit tests"
```

---

### Task 6: Recurring-occurrence scheduling function (TDD)

Given a recurring transaction's `lastGeneratedDate` and how far forward to check, this pure function returns every date an occurrence is due — the one piece of recurring-transaction logic worth testing in isolation from the database.

**Files:**
- Create: `lib/features/recurring/domain/recurring_schedule.dart`
- Test: `test/features/recurring/domain/recurring_schedule_test.dart`

- [ ] **Step 1: Write the failing tests**

```dart
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/recurring/domain/recurring_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('dueOccurrences', () {
    test('daily: returns one date per day strictly after lastGeneratedDate up to asOf', () {
      final result = dueOccurrences(
        lastGeneratedDate: DateTime(2026, 1, 1),
        asOf: DateTime(2026, 1, 4),
        frequency: RecurrenceFrequency.daily,
      );
      expect(result, [
        DateTime(2026, 1, 2),
        DateTime(2026, 1, 3),
        DateTime(2026, 1, 4),
      ]);
    });

    test('weekly: steps by 7 days', () {
      final result = dueOccurrences(
        lastGeneratedDate: DateTime(2026, 1, 1),
        asOf: DateTime(2026, 1, 22),
        frequency: RecurrenceFrequency.weekly,
      );
      expect(result, [
        DateTime(2026, 1, 8),
        DateTime(2026, 1, 15),
        DateTime(2026, 1, 22),
      ]);
    });

    test('monthly: preserves day-of-month across month boundaries, clamping to the shorter month', () {
      final result = dueOccurrences(
        lastGeneratedDate: DateTime(2026, 1, 31),
        asOf: DateTime(2026, 4, 1),
        frequency: RecurrenceFrequency.monthly,
      );
      // Jan 31 clamps to Feb 28 (2026 is not a leap year), then to Mar 28
      // (28 <= days in March), then Apr 28 is past asOf and excluded.
      expect(result, [DateTime(2026, 2, 28), DateTime(2026, 3, 28)]);
    });

    test('monthly: clamps Jan 31 to Feb 29 in a leap year', () {
      final result = dueOccurrences(
        lastGeneratedDate: DateTime(2024, 1, 31),
        asOf: DateTime(2024, 2, 29),
        frequency: RecurrenceFrequency.monthly,
      );
      expect(result, [DateTime(2024, 2, 29)]);
    });

    test('monthly: rolls over a year boundary', () {
      final result = dueOccurrences(
        lastGeneratedDate: DateTime(2026, 12, 15),
        asOf: DateTime(2027, 1, 15),
        frequency: RecurrenceFrequency.monthly,
      );
      expect(result, [DateTime(2027, 1, 15)]);
    });

    test('yearly: steps by 1 year', () {
      final result = dueOccurrences(
        lastGeneratedDate: DateTime(2024, 6, 1),
        asOf: DateTime(2026, 6, 1),
        frequency: RecurrenceFrequency.yearly,
      );
      expect(result, [DateTime(2025, 6, 1), DateTime(2026, 6, 1)]);
    });

    test('returns an empty list when nothing is due yet', () {
      final result = dueOccurrences(
        lastGeneratedDate: DateTime(2026, 1, 1),
        asOf: DateTime(2026, 1, 1),
        frequency: RecurrenceFrequency.daily,
      );
      expect(result, isEmpty);
    });
  });
}
```

- [ ] **Step 2: Run the tests to see them fail**

```bash
flutter test test/features/recurring/domain/recurring_schedule_test.dart
```

Expected: fails to compile — `recurring_schedule.dart` doesn't exist yet.

- [ ] **Step 3: Implement the scheduler**

> **Correction found during implementation:** the naive `DateTime(date.year, date.month + 1, date.day)` for the monthly case does not "clamp" an invalid day — Dart's `DateTime` constructor *overflows* it, so `DateTime(2026, 2, 31)` doesn't land near the end of February, it rolls all the way to **March 3, 2026** (28 days past Feb 1). For a day-31 monthly recurrence this silently skips generating a transaction in February and produces a surprising early-March date instead. The corrected version below clamps to the target month's last valid day instead (Jan 31 → Feb 28), which is what the test in Step 1 actually assumes. This does introduce a known, accepted limitation: once a short month forces a clamp, the day-of-month does not recover in later, longer months (a day-31 recurrence becomes day-28 from February onward) — documented in the code, not fixed, since fixing it would require threading the original anchor day through separately.

```dart
import '../../../core/database/database.dart';

/// Advances [date] by one period of [frequency].
///
/// For [RecurrenceFrequency.monthly], the day-of-month is clamped to the
/// target month's last valid day when it doesn't have enough days (e.g.
/// Jan 31 -> Feb 28). Once a short month forces a clamp, the day-of-month
/// does not recover in later, longer months (e.g. a day-31 recurrence
/// becomes day-28 from February onward) — an accepted V1 limitation.
DateTime nextOccurrence(DateTime date, RecurrenceFrequency frequency) {
  switch (frequency) {
    case RecurrenceFrequency.daily:
      return date.add(const Duration(days: 1));
    case RecurrenceFrequency.weekly:
      return date.add(const Duration(days: 7));
    case RecurrenceFrequency.monthly:
      return _clampedMonthlyOccurrence(date);
    case RecurrenceFrequency.yearly:
      return DateTime(date.year + 1, date.month, date.day);
  }
}

/// Advances one month, clamping to the last day of the target month when
/// the current day-of-month doesn't exist there (e.g. Jan 31 -> Feb 28).
DateTime _clampedMonthlyOccurrence(DateTime date) {
  final firstOfNextMonth = DateTime(date.year, date.month + 1, 1);
  final daysInNextMonth =
      DateTime(firstOfNextMonth.year, firstOfNextMonth.month + 1, 0).day;
  final day = date.day > daysInNextMonth ? daysInNextMonth : date.day;
  return DateTime(firstOfNextMonth.year, firstOfNextMonth.month, day);
}

List<DateTime> dueOccurrences({
  required DateTime lastGeneratedDate,
  required DateTime asOf,
  required RecurrenceFrequency frequency,
}) {
  final occurrences = <DateTime>[];
  var next = nextOccurrence(lastGeneratedDate, frequency);
  while (!next.isAfter(asOf)) {
    occurrences.add(next);
    next = nextOccurrence(next, frequency);
  }
  return occurrences;
}
```

- [ ] **Step 4: Run the tests again**

```bash
flutter test test/features/recurring/domain/recurring_schedule_test.dart
```

Expected: `All tests passed!`

- [ ] **Step 5: Commit**

```bash
git add lib/features/recurring/domain test/features/recurring/domain
git commit -m "feat: add recurring occurrence scheduler with unit tests"
```

---

## Phase C — App shell

### Task 7: App entry point with Persian locale and RTL

**Files:**
- Create: `lib/app.dart`
- Modify: `lib/main.dart`

- [ ] **Step 1: Write the root widget**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'features/shell/app_shell.dart';

class FinanceApp extends StatelessWidget {
  const FinanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مدیریت مالی',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa'),
      supportedLocales: const [Locale('fa')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const AppShell(),
    );
  }
}
```

- [ ] **Step 2: Add the `flutter_localizations` SDK dependency**

In `pubspec.yaml`, under `dependencies:`, add (this is an SDK package, not a pub.dev version):

```yaml
  flutter_localizations:
    sdk: flutter
```

- [ ] **Step 3: Replace `lib/main.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

void main() {
  runApp(const ProviderScope(child: FinanceApp()));
}
```

- [ ] **Step 4: Verify it builds** (this will fail until Task 8 creates `AppShell` — that's expected and fixed in the next task)

```bash
flutter analyze
```

Expected: one error, `Target of URI doesn't exist: 'features/shell/app_shell.dart'`. Continue to Task 8 before running the app.

- [ ] **Step 5: Commit**

```bash
git add lib/app.dart lib/main.dart pubspec.yaml
git commit -m "feat: add app root widget with Persian locale and RTL support"
```

---

### Task 8: Bottom navigation shell

**Files:**
- Create: `lib/features/shell/app_shell.dart`
- Create: `lib/features/home/presentation/home_screen.dart` (placeholder, filled in by Task 19)
- Create: `lib/features/transactions/presentation/transactions_screen.dart` (placeholder, filled in by Task 17)
- Create: `lib/features/reports/presentation/reports_screen.dart` (placeholder, filled in by Task 25)
- Create: `lib/features/settings/presentation/settings_screen.dart` (placeholder, filled in by Task 30)

- [ ] **Step 1: Create placeholder screens**

`lib/features/home/presentation/home_screen.dart`:

```dart
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('خانه')));
  }
}
```

`lib/features/transactions/presentation/transactions_screen.dart`:

```dart
import 'package:flutter/material.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('تراکنش‌ها')));
  }
}
```

`lib/features/reports/presentation/reports_screen.dart`:

```dart
import 'package:flutter/material.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('گزارش')));
  }
}
```

`lib/features/settings/presentation/settings_screen.dart`:

```dart
import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('تنظیمات')));
  }
}
```

- [ ] **Step 2: Write the shell with bottom navigation**

```dart
import 'package:flutter/material.dart';

import '../home/presentation/home_screen.dart';
import '../reports/presentation/reports_screen.dart';
import '../settings/presentation/settings_screen.dart';
import '../transactions/presentation/transactions_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  static const _screens = [
    HomeScreen(),
    TransactionsScreen(),
    ReportsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'خانه'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'تراکنش‌ها'),
          NavigationDestination(icon: Icon(Icons.pie_chart_outline), selectedIcon: Icon(Icons.pie_chart), label: 'گزارش'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'تنظیمات'),
        ],
      ),
    );
  }
}
```

- [ ] **Step 3: Run the app on Android and confirm the shell renders**

```bash
flutter run -d android
```

Expected: app launches showing the "خانه" screen with a 4-tab bottom bar; tapping each tab switches screens, text reads right-to-left.

- [ ] **Step 4: Commit**

```bash
git add lib/features
git commit -m "feat: add bottom navigation shell with placeholder screens"
```

---

## Phase D — Accounts

### Task 9: Account repository and provider

**Files:**
- Create: `lib/features/accounts/data/account_repository.dart`
- Create: `lib/features/accounts/presentation/providers/accounts_provider.dart`

- [ ] **Step 1: Write the repository**

```dart
import 'package:drift/drift.dart';

import '../../../core/database/database.dart';

class AccountRepository {
  AccountRepository(this._db);
  final AppDatabase _db;

  Stream<List<Account>> watchAll() => _db.select(_db.accounts).watch();

  Future<int> add({
    required String name,
    required AccountType type,
    required int openingBalance,
  }) {
    return _db.into(_db.accounts).insert(
          AccountsCompanion.insert(
            name: name,
            type: type,
            openingBalance: Value(openingBalance),
          ),
        );
  }

  Future<void> updateNameAndType({
    required int id,
    required String name,
    required AccountType type,
  }) {
    return (_db.update(_db.accounts)..where((a) => a.id.equals(id))).write(
      AccountsCompanion(name: Value(name), type: Value(type)),
    );
  }

  Future<void> delete(int id) =>
      (_db.delete(_db.accounts)..where((a) => a.id.equals(id))).go();

  Stream<List<TransactionEntry>> watchAccountTransactions(int accountId) {
    return (_db.select(_db.transactionEntries)
          ..where((t) => t.accountId.equals(accountId) | t.toAccountId.equals(accountId)))
        .watch();
  }
}
```

- [ ] **Step 2: Write the providers**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../core/finance/finance_calculator.dart';
import '../../data/account_repository.dart';

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return AccountRepository(ref.watch(databaseProvider));
});

final accountsProvider = StreamProvider<List<Account>>((ref) {
  return ref.watch(accountRepositoryProvider).watchAll();
});

final accountBalanceProvider = StreamProvider.family<int, Account>((ref, account) {
  return ref
      .watch(accountRepositoryProvider)
      .watchAccountTransactions(account.id)
      .map((transactions) => calculateAccountBalance(
            openingBalance: account.openingBalance,
            accountId: account.id,
            transactions: transactions,
          ));
});
```

- [ ] **Step 3: Verify it compiles**

```bash
flutter analyze
```

Expected: no errors from the new files.

- [ ] **Step 4: Commit**

```bash
git add lib/features/accounts
git commit -m "feat: add account repository and Riverpod providers"
```

---

### Task 10: Accounts list screen

**Files:**
- Create: `lib/features/accounts/presentation/accounts_screen.dart`
- Create: `lib/core/utils/currency_format.dart`

- [ ] **Step 1: Add the currency formatter**

```dart
import 'package:intl/intl.dart';

final _formatter = NumberFormat('#,###', 'en_US');

String formatToman(int amount) => '${_formatter.format(amount)} تومان';
```

- [ ] **Step 2: Write the accounts list screen**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import 'account_form_screen.dart';
import 'providers/accounts_provider.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('حساب‌ها')),
      body: accountsAsync.when(
        data: (accounts) {
          if (accounts.isEmpty) {
            return const Center(child: Text('هنوز حسابی اضافه نکرده‌اید'));
          }
          return ListView.builder(
            itemCount: accounts.length,
            itemBuilder: (context, index) {
              final account = accounts[index];
              final balanceAsync = ref.watch(accountBalanceProvider(account));
              return ListTile(
                leading: Icon(
                  account.type == AccountType.cash ? Icons.payments_outlined : Icons.credit_card,
                ),
                title: Text(account.name),
                subtitle: balanceAsync.when(
                  data: (balance) => Text(formatToman(balance)),
                  loading: () => const Text('...'),
                  error: (_, __) => const Text('خطا'),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => AccountFormScreen(account: account)),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('خطا: $error')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AccountFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/features/accounts/presentation/accounts_screen.dart lib/core/utils/currency_format.dart
git commit -m "feat: add accounts list screen"
```

(This won't compile until Task 11 creates `AccountFormScreen` — continue directly to Task 11.)

---

### Task 11: Account add/edit form screen

**Files:**
- Create: `lib/features/accounts/presentation/account_form_screen.dart`

- [ ] **Step 1: Write the form**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import 'providers/accounts_provider.dart';

class AccountFormScreen extends ConsumerStatefulWidget {
  const AccountFormScreen({super.key, this.account});
  final Account? account;

  @override
  ConsumerState<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends ConsumerState<AccountFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _openingBalanceController;
  AccountType _type = AccountType.cash;

  bool get _isEditing => widget.account != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.account?.name ?? '');
    _openingBalanceController = TextEditingController(
      text: widget.account?.openingBalance.toString() ?? '0',
    );
    _type = widget.account?.type ?? AccountType.cash;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _openingBalanceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repository = ref.read(accountRepositoryProvider);
    if (_isEditing) {
      await repository.updateNameAndType(
        id: widget.account!.id,
        name: _nameController.text.trim(),
        type: _type,
      );
    } else {
      await repository.add(
        name: _nameController.text.trim(),
        type: _type,
        openingBalance: int.parse(_openingBalanceController.text.trim()),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await ref.read(accountRepositoryProvider).delete(widget.account!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'ویرایش حساب' : 'حساب جدید'),
        actions: [
          if (_isEditing)
            IconButton(onPressed: _delete, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'نام حساب'),
              validator: (value) => (value == null || value.trim().isEmpty) ? 'نام را وارد کنید' : null,
            ),
            const SizedBox(height: 16),
            SegmentedButton<AccountType>(
              segments: const [
                ButtonSegment(value: AccountType.cash, label: Text('نقدی')),
                ButtonSegment(value: AccountType.bank, label: Text('بانکی')),
              ],
              selected: {_type},
              onSelectionChanged: (selection) => setState(() => _type = selection.first),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _openingBalanceController,
              enabled: !_isEditing,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'موجودی اولیه (تومان)'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'مبلغ را وارد کنید';
                if (int.tryParse(value.trim()) == null) return 'عدد معتبر وارد کنید';
                return null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('ذخیره')),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Run the app and manually verify**

```bash
flutter run -d android
```

Expected: from the (still unreachable via nav — wired in Task 30) Accounts screen you can add a cash account with an opening balance, see it in the list with the correct balance, edit its name/type, and delete it. For now, verify by temporarily setting `AccountsScreen` as `home:` in `app.dart`, or wait for Task 30 which wires navigation from Settings. Prefer waiting for Task 30 to avoid throwaway wiring; revisit this manual check then.

- [ ] **Step 3: Commit**

```bash
git add lib/features/accounts/presentation/account_form_screen.dart
git commit -m "feat: add account create/edit/delete form"
```

---

## Phase E — Categories

### Task 12: Category repository and provider

**Files:**
- Create: `lib/features/categories/data/category_repository.dart`
- Create: `lib/features/categories/presentation/providers/categories_provider.dart`
- Create: `lib/core/utils/category_icons.dart`

- [ ] **Step 1: Add the icon lookup map**

```dart
import 'package:flutter/material.dart';

const categoryIconMap = <String, IconData>{
  'food': Icons.restaurant,
  'transport': Icons.directions_car,
  'bills': Icons.receipt_long,
  'housing': Icons.home,
  'entertainment': Icons.movie,
  'health': Icons.local_hospital,
  'shopping': Icons.shopping_bag,
  'salary': Icons.attach_money,
  'gift': Icons.card_giftcard,
  'other': Icons.category,
};

IconData iconForCategory(String key) => categoryIconMap[key] ?? Icons.category;
```

- [ ] **Step 2: Write the repository**

```dart
import 'package:drift/drift.dart';

import '../../../core/database/database.dart';

class CategoryRepository {
  CategoryRepository(this._db);
  final AppDatabase _db;

  Stream<List<Category>> watchByKind(CategoryKind kind) {
    return (_db.select(_db.categories)..where((c) => c.kind.equalsValue(kind))).watch();
  }

  Stream<List<Category>> watchAll() => _db.select(_db.categories).watch();

  Future<int> add({
    required String name,
    required String icon,
    required CategoryKind kind,
  }) {
    return _db.into(_db.categories).insert(
          CategoriesCompanion.insert(name: name, icon: icon, kind: kind),
        );
  }

  Future<void> update({
    required int id,
    required String name,
    required String icon,
  }) {
    return (_db.update(_db.categories)..where((c) => c.id.equals(id))).write(
      CategoriesCompanion(name: Value(name), icon: Value(icon)),
    );
  }

  Future<void> delete(int id) =>
      (_db.delete(_db.categories)..where((c) => c.id.equals(id))).go();
}
```

- [ ] **Step 3: Write the providers**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database.dart';
import '../../../../core/database/database_provider.dart';
import '../../data/category_repository.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.watch(databaseProvider));
});

final expenseCategoriesProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(categoryRepositoryProvider).watchByKind(CategoryKind.expense);
});

final incomeCategoriesProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(categoryRepositoryProvider).watchByKind(CategoryKind.income);
});
```

- [ ] **Step 4: Verify it compiles**

```bash
flutter analyze
```

Expected: no errors from the new files.

- [ ] **Step 5: Commit**

```bash
git add lib/features/categories lib/core/utils/category_icons.dart
git commit -m "feat: add category repository, providers, and icon lookup"
```

---

### Task 13: Categories list screen

**Files:**
- Create: `lib/features/categories/presentation/categories_screen.dart`

- [ ] **Step 1: Write the screen (tabs for expense/income)**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/category_icons.dart';
import 'category_form_screen.dart';
import 'providers/categories_provider.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('دسته‌ها'),
          bottom: const TabBar(tabs: [Tab(text: 'هزینه'), Tab(text: 'درآمد')]),
        ),
        body: TabBarView(
          children: [
            _CategoryList(kindProvider: expenseCategoriesProvider, kind: CategoryKind.expense),
            _CategoryList(kindProvider: incomeCategoriesProvider, kind: CategoryKind.income),
          ],
        ),
        floatingActionButton: Builder(
          builder: (context) {
            final controller = DefaultTabController.of(context);
            return AnimatedBuilder(
              animation: controller,
              builder: (context, _) {
                final kind = controller.index == 0 ? CategoryKind.expense : CategoryKind.income;
                return FloatingActionButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => CategoryFormScreen(kind: kind)),
                  ),
                  child: const Icon(Icons.add),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
```

class _CategoryList extends ConsumerWidget {
  const _CategoryList({required this.kindProvider, required this.kind});
  final StreamProvider<List<Category>> kindProvider;
  final CategoryKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(kindProvider);
    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) {
          return const Center(child: Text('هنوز دسته‌ای اضافه نکرده‌اید'));
        }
        return ListView.builder(
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            return ListTile(
              leading: Icon(iconForCategory(category.icon)),
              title: Text(category.name),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => CategoryFormScreen(kind: kind, category: category)),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('خطا: $error')),
    );
  }
}
```

**Corrections found during implementation:** (1) the FAB originally read `DefaultTabController.of(context).index` inside a plain `Builder`. `DefaultTabController` exposes its `TabController` via an `InheritedWidget`, but changing `TabController.index` (by tapping a tab or swiping) mutates that same controller object without changing the `InheritedWidget`'s identity — so nothing depending on it via `.of(context)` alone gets rebuilt; only `TabBar`/`TabBarView` update, since they subscribe directly via `addListener`. The FAB would silently keep using whichever tab was selected at first build. Fixed by wrapping the FAB in an `AnimatedBuilder` listening to the controller directly, as shown above. (2) Added an empty-state message to `_CategoryList` for parity with the accounts list screen's convention.

- [ ] **Step 2: Commit**

```bash
git add lib/features/categories/presentation/categories_screen.dart
git commit -m "feat: add categories list screen with expense/income tabs"
```

(Won't compile until Task 14 creates `CategoryFormScreen`.)

---

### Task 14: Category add/edit form screen

**Files:**
- Create: `lib/features/categories/presentation/category_form_screen.dart`

- [ ] **Step 1: Write the form**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/category_icons.dart';
import 'providers/categories_provider.dart';

class CategoryFormScreen extends ConsumerStatefulWidget {
  const CategoryFormScreen({super.key, required this.kind, this.category});
  final CategoryKind kind;
  final Category? category;

  @override
  ConsumerState<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends ConsumerState<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String _icon;

  bool get _isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _icon = widget.category?.icon ?? categoryIconMap.keys.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repository = ref.read(categoryRepositoryProvider);
    if (_isEditing) {
      await repository.update(id: widget.category!.id, name: _nameController.text.trim(), icon: _icon);
    } else {
      await repository.add(name: _nameController.text.trim(), icon: _icon, kind: widget.kind);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await ref.read(categoryRepositoryProvider).delete(widget.category!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'ویرایش دسته' : 'دسته جدید'),
        actions: [
          if (_isEditing && !(widget.category!.isDefault))
            IconButton(onPressed: _delete, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'نام دسته'),
              validator: (value) => (value == null || value.trim().isEmpty) ? 'نام را وارد کنید' : null,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              children: categoryIconMap.entries.map((entry) {
                final selected = entry.key == _icon;
                return ChoiceChip(
                  label: Icon(entry.value),
                  selected: selected,
                  onSelected: (_) => setState(() => _icon = entry.key),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('ذخیره')),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Run the app and manually verify** (once Task 30 wires navigation): add an expense category, edit it, confirm default categories cannot be deleted (no delete icon shown), add an income category.

- [ ] **Step 3: Commit**

```bash
git add lib/features/categories/presentation/category_form_screen.dart
git commit -m "feat: add category create/edit/delete form"
```

---

## Phase F — Transactions

### Task 15: Transaction repository and provider

**Files:**
- Create: `lib/features/transactions/data/transaction_repository.dart`
- Create: `lib/features/transactions/presentation/providers/transactions_provider.dart`

- [ ] **Step 1: Write the repository**

```dart
import 'package:drift/drift.dart';

import '../../../core/database/database.dart';

class TransactionFilter {
  const TransactionFilter({this.accountId, this.categoryId, this.from, this.to});
  final int? accountId;
  final int? categoryId;
  final DateTime? from;
  final DateTime? to;
}

class TransactionRepository {
  TransactionRepository(this._db);
  final AppDatabase _db;

  Stream<List<TransactionEntry>> watchFiltered(TransactionFilter filter) {
    final query = _db.select(_db.transactionEntries)
      ..orderBy([(t) => OrderingTerm.desc(t.date)]);
    if (filter.accountId != null) {
      query.where((t) => t.accountId.equals(filter.accountId!));
    }
    if (filter.categoryId != null) {
      query.where((t) => t.categoryId.equals(filter.categoryId!));
    }
    if (filter.from != null) {
      query.where((t) => t.date.isBiggerOrEqualValue(filter.from!));
    }
    if (filter.to != null) {
      query.where((t) => t.date.isSmallerOrEqualValue(filter.to!));
    }
    return query.watch();
  }

  Stream<List<TransactionEntry>> watchRecent(int limit) {
    return (_db.select(_db.transactionEntries)
          ..orderBy([(t) => OrderingTerm.desc(t.date)])
          ..limit(limit))
        .watch();
  }

  Stream<List<TransactionEntry>> watchAll() => _db.select(_db.transactionEntries).watch();

  Future<int> add({
    required int amount,
    required DateTime date,
    required int accountId,
    int? categoryId,
    String note = '',
    required TransactionType type,
    int? toAccountId,
  }) {
    return _db.into(_db.transactionEntries).insert(
          TransactionEntriesCompanion.insert(
            amount: amount,
            date: date,
            accountId: accountId,
            categoryId: Value(categoryId),
            note: Value(note),
            type: type,
            toAccountId: Value(toAccountId),
          ),
        );
  }

  Future<void> update(TransactionEntry entry) =>
      _db.update(_db.transactionEntries).replace(entry);

  Future<void> delete(int id) =>
      (_db.delete(_db.transactionEntries)..where((t) => t.id.equals(id))).go();
}
```

- [ ] **Step 2: Write the providers**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database.dart';
import '../../../../core/database/database_provider.dart';
import '../../data/transaction_repository.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(ref.watch(databaseProvider));
});

final transactionFilterProvider = StateProvider<TransactionFilter>((ref) {
  return const TransactionFilter();
});

final filteredTransactionsProvider = StreamProvider<List<TransactionEntry>>((ref) {
  final filter = ref.watch(transactionFilterProvider);
  return ref.watch(transactionRepositoryProvider).watchFiltered(filter);
});

final allTransactionsProvider = StreamProvider<List<TransactionEntry>>((ref) {
  return ref.watch(transactionRepositoryProvider).watchAll();
});
```

- [ ] **Step 3: Verify it compiles**

```bash
flutter analyze
```

Expected: no errors from the new files.

- [ ] **Step 4: Commit**

```bash
git add lib/features/transactions/data lib/features/transactions/presentation/providers
git commit -m "feat: add transaction repository with filtering and providers"
```

---

### Task 16: Transaction add/edit form screen

**Files:**
- Create: `lib/features/transactions/presentation/transaction_form_screen.dart`

- [ ] **Step 1: Write the form**

```dart
import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../accounts/presentation/providers/accounts_provider.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import 'providers/transactions_provider.dart';

class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({super.key, this.entry});
  final TransactionEntry? entry;

  @override
  ConsumerState<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late TransactionType _type;
  late DateTime _date;
  int? _accountId;
  int? _categoryId;
  int? _toAccountId;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _amountController = TextEditingController(text: entry?.amount.toString() ?? '');
    _noteController = TextEditingController(text: entry?.note ?? '');
    _type = entry?.type ?? TransactionType.expense;
    _date = entry?.date ?? DateTime.now();
    _accountId = entry?.accountId;
    _categoryId = entry?.categoryId;
    _toAccountId = entry?.toAccountId;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_accountId == null) return;
    if (_type == TransactionType.transfer && _toAccountId == null) return;

    final repository = ref.read(transactionRepositoryProvider);
    final amount = int.parse(_amountController.text.trim());

    if (_isEditing) {
      await repository.update(widget.entry!.copyWith(
        amount: amount,
        date: _date,
        accountId: _accountId!,
        categoryId: Value(_type == TransactionType.transfer ? null : _categoryId),
        note: _noteController.text.trim(),
        type: _type,
        toAccountId: Value(_type == TransactionType.transfer ? _toAccountId : null),
      ));
    } else {
      await repository.add(
        amount: amount,
        date: _date,
        accountId: _accountId!,
        categoryId: _type == TransactionType.transfer ? null : _categoryId,
        note: _noteController.text.trim(),
        type: _type,
        toAccountId: _type == TransactionType.transfer ? _toAccountId : null,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await ref.read(transactionRepositoryProvider).delete(widget.entry!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountsProvider);
    final categoriesAsync = ref.watch(
      _type == TransactionType.income ? incomeCategoriesProvider : expenseCategoriesProvider,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'ویرایش تراکنش' : 'تراکنش جدید'),
        actions: [
          if (_isEditing)
            IconButton(onPressed: _delete, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(value: TransactionType.expense, label: Text('هزینه')),
                ButtonSegment(value: TransactionType.income, label: Text('درآمد')),
                ButtonSegment(value: TransactionType.transfer, label: Text('انتقال')),
              ],
              selected: {_type},
              onSelectionChanged: (selection) => setState(() {
                _type = selection.first;
                _categoryId = null;
              }),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'مبلغ (تومان)'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'مبلغ را وارد کنید';
                if (int.tryParse(value.trim()) == null) return 'عدد معتبر وارد کنید';
                return null;
              },
            ),
            const SizedBox(height: 16),
            accountsAsync.when(
              data: (accounts) => DropdownButtonFormField<int>(
                value: _accountId,
                decoration: InputDecoration(
                  labelText: _type == TransactionType.transfer ? 'از حساب' : 'حساب',
                ),
                items: accounts
                    .map((a) => DropdownMenuItem(value: a.id, child: Text(a.name)))
                    .toList(),
                onChanged: (value) => setState(() => _accountId = value),
                validator: (value) => value == null ? 'حساب را انتخاب کنید' : null,
              ),
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => const Text('خطا در بارگذاری حساب‌ها'),
            ),
            if (_type == TransactionType.transfer) ...[
              const SizedBox(height: 16),
              accountsAsync.when(
                data: (accounts) => DropdownButtonFormField<int>(
                  value: _toAccountId,
                  decoration: const InputDecoration(labelText: 'به حساب'),
                  items: accounts
                      .where((a) => a.id != _accountId)
                      .map((a) => DropdownMenuItem(value: a.id, child: Text(a.name)))
                      .toList(),
                  onChanged: (value) => setState(() => _toAccountId = value),
                  validator: (value) => value == null ? 'حساب مقصد را انتخاب کنید' : null,
                ),
                loading: () => const LinearProgressIndicator(),
                error: (_, __) => const Text('خطا در بارگذاری حساب‌ها'),
              ),
            ] else ...[
              const SizedBox(height: 16),
              categoriesAsync.when(
                data: (categories) => DropdownButtonFormField<int>(
                  value: _categoryId,
                  decoration: const InputDecoration(labelText: 'دسته'),
                  items: categories
                      .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                      .toList(),
                  onChanged: (value) => setState(() => _categoryId = value),
                  validator: (value) => value == null ? 'دسته را انتخاب کنید' : null,
                ),
                loading: () => const LinearProgressIndicator(),
                error: (_, __) => const Text('خطا در بارگذاری دسته‌ها'),
              ),
            ],
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('تاریخ'),
              subtitle: Text('${_date.year}/${_date.month}/${_date.day}'),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: _pickDate,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'یادداشت (اختیاری)'),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('ذخیره')),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/features/transactions/presentation/transaction_form_screen.dart
git commit -m "feat: add transaction create/edit/delete form with transfer support"
```

---

### Task 17: Transactions list screen with filters

**Files:**
- Modify: `lib/features/transactions/presentation/transactions_screen.dart`

- [ ] **Step 1: Replace the placeholder with the real screen**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../accounts/presentation/providers/accounts_provider.dart';
import '../data/transaction_repository.dart';
import 'providers/transactions_provider.dart';
import 'transaction_form_screen.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  Color _amountColor(TransactionType type) {
    switch (type) {
      case TransactionType.income:
        return Colors.green;
      case TransactionType.expense:
        return Colors.red;
      case TransactionType.transfer:
        return Colors.blueGrey;
    }
  }

  String _sign(TransactionType type) {
    switch (type) {
      case TransactionType.income:
        return '+';
      case TransactionType.expense:
        return '-';
      case TransactionType.transfer:
        return '';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(filteredTransactionsProvider);
    final accountsAsync = ref.watch(accountsProvider);
    final filter = ref.watch(transactionFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('تراکنش‌ها'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: accountsAsync.when(
              data: (accounts) => DropdownButton<int?>(
                isExpanded: true,
                value: filter.accountId,
                hint: const Text('همه حساب‌ها'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('همه حساب‌ها')),
                  ...accounts.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))),
                ],
                onChanged: (value) => ref.read(transactionFilterProvider.notifier).state =
                    TransactionFilter(accountId: value, categoryId: filter.categoryId, from: filter.from, to: filter.to),
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
      body: transactionsAsync.when(
        data: (transactions) {
          if (transactions.isEmpty) {
            return const Center(child: Text('تراکنشی ثبت نشده است'));
          }
          return ListView.builder(
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final entry = transactions[index];
              return ListTile(
                title: Text('${entry.date.year}/${entry.date.month}/${entry.date.day}'),
                subtitle: entry.note.isEmpty ? null : Text(entry.note),
                trailing: Text(
                  '${_sign(entry.type)}${formatToman(entry.amount)}',
                  style: TextStyle(color: _amountColor(entry.type), fontWeight: FontWeight.bold),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => TransactionFormScreen(entry: entry)),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('خطا: $error')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const TransactionFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

- [ ] **Step 2: Run the app and manually verify**

```bash
flutter run -d android
```

Expected: switching to the "تراکنش‌ها" tab shows the list (empty state initially), the FAB opens the transaction form, saving a transaction shows it in the list with correct color/sign, the account dropdown filters the list, and tapping a row opens it for editing.

- [ ] **Step 3: Commit**

```bash
git add lib/features/transactions/presentation/transactions_screen.dart
git commit -m "feat: add transactions list screen with account filter"
```

---

## Phase G — Home dashboard

### Task 18: Home dashboard provider

**Files:**
- Create: `lib/features/home/presentation/providers/home_provider.dart`

- [ ] **Step 1: Write the combined dashboard provider**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database.dart';
import '../../../../core/finance/finance_calculator.dart';
import '../../../accounts/presentation/providers/accounts_provider.dart';
import '../../../transactions/presentation/providers/transactions_provider.dart';

class HomeDashboard {
  const HomeDashboard({
    required this.totalBalance,
    required this.monthlySummary,
    required this.recentTransactions,
  });

  final int totalBalance;
  final MonthlySummary monthlySummary;
  final List<TransactionEntry> recentTransactions;
}

final homeDashboardProvider = StreamProvider<HomeDashboard>((ref) async* {
  final accountsAsync = ref.watch(accountsProvider);
  final transactionsAsync = ref.watch(allTransactionsProvider);

  final accounts = accountsAsync.valueOrNull;
  final transactions = transactionsAsync.valueOrNull;
  if (accounts == null || transactions == null) return;

  final now = DateTime.now();
  final sortedByDateDesc = [...transactions]..sort((a, b) => b.date.compareTo(a.date));

  yield HomeDashboard(
    totalBalance: calculateTotalBalance(accounts: accounts, transactions: transactions),
    monthlySummary: calculateMonthlySummary(
      transactions: transactions,
      year: now.year,
      month: now.month,
    ),
    recentTransactions: sortedByDateDesc.take(5).toList(),
  );
});
```

- [ ] **Step 2: Verify it compiles**

```bash
flutter analyze
```

Expected: no errors from the new file.

- [ ] **Step 3: Commit**

```bash
git add lib/features/home/presentation/providers
git commit -m "feat: add home dashboard provider combining balance, summary, and recent transactions"
```

---

### Task 19: Home dashboard screen

**Files:**
- Modify: `lib/features/home/presentation/home_screen.dart`

- [ ] **Step 1: Replace the placeholder with the real dashboard**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../transactions/presentation/transaction_form_screen.dart';
import 'providers/home_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(homeDashboardProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('خانه')),
      body: dashboardAsync.when(
        data: (dashboard) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text('موجودی کل'),
                    const SizedBox(height: 8),
                    Text(
                      formatToman(dashboard.totalBalance),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    label: 'درآمد این ماه',
                    amount: dashboard.monthlySummary.totalIncome,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryCard(
                    label: 'هزینه این ماه',
                    amount: dashboard.monthlySummary.totalExpense,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('آخرین تراکنش‌ها', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (dashboard.recentTransactions.isEmpty)
              const Text('تراکنشی ثبت نشده است')
            else
              ...dashboard.recentTransactions.map(
                (entry) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('${entry.date.year}/${entry.date.month}/${entry.date.day}'),
                  subtitle: entry.note.isEmpty ? null : Text(entry.note),
                  trailing: Text(formatToman(entry.amount)),
                ),
              ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('خطا: $error')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const TransactionFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.amount, required this.color});
  final String label;
  final int amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: color)),
            const SizedBox(height: 8),
            Text(formatToman(amount), style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Run the app and manually verify**

```bash
flutter run -d android
```

Expected: home tab shows total balance across all accounts, this month's income/expense cards, and the 5 most recent transactions; the FAB opens the transaction form and the dashboard updates immediately after saving.

- [ ] **Step 3: Commit**

```bash
git add lib/features/home/presentation/home_screen.dart
git commit -m "feat: build home dashboard with balance, monthly summary, and recent transactions"
```

---

## Phase H — Recurring transactions

### Task 20: Recurring repository and generation service

**Files:**
- Create: `lib/features/recurring/data/recurring_repository.dart`
- Create: `lib/features/recurring/domain/recurring_generation_service.dart`

- [ ] **Step 1: Write the repository**

```dart
import 'package:drift/drift.dart';

import '../../../core/database/database.dart';

class RecurringRepository {
  RecurringRepository(this._db);
  final AppDatabase _db;

  Stream<List<RecurringTransaction>> watchAll() =>
      _db.select(_db.recurringTransactions).watch();

  Future<List<RecurringTransaction>> getAll() =>
      _db.select(_db.recurringTransactions).get();

  Future<int> add({
    required int amount,
    required int accountId,
    int? categoryId,
    String note = '',
    required TransactionType type,
    required RecurrenceFrequency frequency,
    required DateTime startDate,
  }) {
    return _db.into(_db.recurringTransactions).insert(
          RecurringTransactionsCompanion.insert(
            amount: amount,
            accountId: accountId,
            categoryId: Value(categoryId),
            note: Value(note),
            type: type,
            frequency: frequency,
            startDate: startDate,
            lastGeneratedDate: startDate,
          ),
        );
  }

  Future<void> update(RecurringTransaction recurring) =>
      _db.update(_db.recurringTransactions).replace(recurring);

  Future<void> delete(int id) =>
      (_db.delete(_db.recurringTransactions)..where((r) => r.id.equals(id))).go();
}
```

- [ ] **Step 2: Write the generation service**

```dart
import '../../../core/database/database.dart';
import 'recurring_schedule.dart';

class RecurringGenerationService {
  RecurringGenerationService(this._db);
  final AppDatabase _db;

  /// For every recurring transaction, inserts a real [TransactionEntry] for
  /// each occurrence due between its `lastGeneratedDate` and [asOf], then
  /// advances `lastGeneratedDate` to the last occurrence generated.
  Future<void> generateDueTransactions({DateTime? asOf}) async {
    final now = asOf ?? DateTime.now();
    final recurringList = await _db.select(_db.recurringTransactions).get();

    for (final recurring in recurringList) {
      final occurrences = dueOccurrences(
        lastGeneratedDate: recurring.lastGeneratedDate,
        asOf: now,
        frequency: recurring.frequency,
      );
      if (occurrences.isEmpty) continue;

      for (final date in occurrences) {
        await _db.into(_db.transactionEntries).insert(
              TransactionEntriesCompanion.insert(
                amount: recurring.amount,
                date: date,
                accountId: recurring.accountId,
                categoryId: drift.Value(recurring.categoryId),
                note: drift.Value(recurring.note),
                type: recurring.type,
              ),
            );
      }

      await (_db.update(_db.recurringTransactions)..where((r) => r.id.equals(recurring.id)))
          .write(RecurringTransactionsCompanion(lastGeneratedDate: drift.Value(occurrences.last)));
    }
  }
}
```

- [ ] **Step 3: Fix the missing `drift` import**

Add this import at the top of `recurring_generation_service.dart` (the `drift.Value`/`drift.` prefix used above needs it):

```dart
import 'package:drift/drift.dart' as drift;
```

- [ ] **Step 4: Verify it compiles**

```bash
flutter analyze
```

Expected: no errors from the new files.

- [ ] **Step 5: Commit**

```bash
git add lib/features/recurring/data lib/features/recurring/domain/recurring_generation_service.dart
git commit -m "feat: add recurring repository and due-transaction generation service"
```

---

### Task 21: Wire recurring generation into app startup

**Files:**
- Modify: `lib/main.dart`

- [ ] **Step 1: Run generation once before the app renders**

Replace `lib/main.dart` with:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/database/database.dart';
import 'features/recurring/domain/recurring_generation_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase();
  await RecurringGenerationService(db).generateDueTransactions();

  runApp(
    ProviderScope(
      overrides: [databaseProviderOverride(db)],
      child: const FinanceApp(),
    ),
  );
}
```

- [ ] **Step 2: Add the override helper so the app reuses this same database instance**

In `lib/core/database/database_provider.dart`, add below the existing `databaseProvider`:

```dart
Override databaseProviderOverride(AppDatabase db) {
  return databaseProvider.overrideWithValue(db);
}
```

This requires importing `package:flutter_riverpod/flutter_riverpod.dart` for the `Override` type, which is already imported in that file from Task 4.

- [ ] **Step 3: Run the app and manually verify**

```bash
flutter run -d android
```

Expected: app still launches normally (no visible change with zero recurring transactions configured yet — this is exercised end-to-end in Task 23).

- [ ] **Step 4: Commit**

```bash
git add lib/main.dart lib/core/database/database_provider.dart
git commit -m "feat: generate due recurring transactions once on app startup"
```

---

### Task 22: Recurring provider and list screen

**Files:**
- Create: `lib/features/recurring/presentation/providers/recurring_provider.dart`
- Create: `lib/features/recurring/presentation/recurring_screen.dart`

- [ ] **Step 1: Write the provider**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database.dart';
import '../../../../core/database/database_provider.dart';
import '../../data/recurring_repository.dart';

final recurringRepositoryProvider = Provider<RecurringRepository>((ref) {
  return RecurringRepository(ref.watch(databaseProvider));
});

final recurringTransactionsProvider = StreamProvider<List<RecurringTransaction>>((ref) {
  return ref.watch(recurringRepositoryProvider).watchAll();
});
```

- [ ] **Step 2: Write the list screen**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import 'providers/recurring_provider.dart';
import 'recurring_form_screen.dart';

const _frequencyLabels = {
  RecurrenceFrequency.daily: 'روزانه',
  RecurrenceFrequency.weekly: 'هفتگی',
  RecurrenceFrequency.monthly: 'ماهانه',
  RecurrenceFrequency.yearly: 'سالانه',
};

class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recurringAsync = ref.watch(recurringTransactionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('تراکنش‌های تکراری')),
      body: recurringAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('تراکنش تکراری‌ای ثبت نشده است'));
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                title: Text(item.note.isEmpty ? formatToman(item.amount) : item.note),
                subtitle: Text(_frequencyLabels[item.frequency]!),
                trailing: Text(formatToman(item.amount)),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => RecurringFormScreen(recurring: item)),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('خطا: $error')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const RecurringFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/features/recurring/presentation/providers lib/features/recurring/presentation/recurring_screen.dart
git commit -m "feat: add recurring transactions list screen"
```

(Won't compile until Task 23 creates `RecurringFormScreen`.)

---

### Task 23: Recurring add/edit form screen

**Files:**
- Create: `lib/features/recurring/presentation/recurring_form_screen.dart`

- [ ] **Step 1: Write the form**

```dart
import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../accounts/presentation/providers/accounts_provider.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import 'providers/recurring_provider.dart';

class RecurringFormScreen extends ConsumerStatefulWidget {
  const RecurringFormScreen({super.key, this.recurring});
  final RecurringTransaction? recurring;

  @override
  ConsumerState<RecurringFormScreen> createState() => _RecurringFormScreenState();
}

class _RecurringFormScreenState extends ConsumerState<RecurringFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late TransactionType _type;
  late RecurrenceFrequency _frequency;
  late DateTime _startDate;
  int? _accountId;
  int? _categoryId;

  bool get _isEditing => widget.recurring != null;

  @override
  void initState() {
    super.initState();
    final recurring = widget.recurring;
    _amountController = TextEditingController(text: recurring?.amount.toString() ?? '');
    _noteController = TextEditingController(text: recurring?.note ?? '');
    _type = recurring?.type ?? TransactionType.expense;
    _frequency = recurring?.frequency ?? RecurrenceFrequency.monthly;
    _startDate = recurring?.startDate ?? DateTime.now();
    _accountId = recurring?.accountId;
    _categoryId = recurring?.categoryId;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _accountId == null) return;
    final repository = ref.read(recurringRepositoryProvider);
    final amount = int.parse(_amountController.text.trim());

    if (_isEditing) {
      await repository.update(widget.recurring!.copyWith(
        amount: amount,
        accountId: _accountId!,
        categoryId: Value(_categoryId),
        note: _noteController.text.trim(),
        type: _type,
        frequency: _frequency,
        startDate: _startDate,
      ));
    } else {
      await repository.add(
        amount: amount,
        accountId: _accountId!,
        categoryId: _categoryId,
        note: _noteController.text.trim(),
        type: _type,
        frequency: _frequency,
        startDate: _startDate,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await ref.read(recurringRepositoryProvider).delete(widget.recurring!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountsProvider);
    final categoriesAsync = ref.watch(
      _type == TransactionType.income ? incomeCategoriesProvider : expenseCategoriesProvider,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'ویرایش تراکنش تکراری' : 'تراکنش تکراری جدید'),
        actions: [
          if (_isEditing)
            IconButton(onPressed: _delete, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(value: TransactionType.expense, label: Text('هزینه')),
                ButtonSegment(value: TransactionType.income, label: Text('درآمد')),
              ],
              selected: {_type},
              onSelectionChanged: (selection) => setState(() {
                _type = selection.first;
                _categoryId = null;
              }),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'مبلغ (تومان)'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'مبلغ را وارد کنید';
                if (int.tryParse(value.trim()) == null) return 'عدد معتبر وارد کنید';
                return null;
              },
            ),
            const SizedBox(height: 16),
            accountsAsync.when(
              data: (accounts) => DropdownButtonFormField<int>(
                value: _accountId,
                decoration: const InputDecoration(labelText: 'حساب'),
                items: accounts.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))).toList(),
                onChanged: (value) => setState(() => _accountId = value),
                validator: (value) => value == null ? 'حساب را انتخاب کنید' : null,
              ),
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => const Text('خطا در بارگذاری حساب‌ها'),
            ),
            const SizedBox(height: 16),
            categoriesAsync.when(
              data: (categories) => DropdownButtonFormField<int>(
                value: _categoryId,
                decoration: const InputDecoration(labelText: 'دسته'),
                items: categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                onChanged: (value) => setState(() => _categoryId = value),
                validator: (value) => value == null ? 'دسته را انتخاب کنید' : null,
              ),
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => const Text('خطا در بارگذاری دسته‌ها'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<RecurrenceFrequency>(
              value: _frequency,
              decoration: const InputDecoration(labelText: 'دوره تکرار'),
              items: const [
                DropdownMenuItem(value: RecurrenceFrequency.daily, child: Text('روزانه')),
                DropdownMenuItem(value: RecurrenceFrequency.weekly, child: Text('هفتگی')),
                DropdownMenuItem(value: RecurrenceFrequency.monthly, child: Text('ماهانه')),
                DropdownMenuItem(value: RecurrenceFrequency.yearly, child: Text('سالانه')),
              ],
              onChanged: (value) => setState(() => _frequency = value!),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('تاریخ شروع'),
              subtitle: Text('${_startDate.year}/${_startDate.month}/${_startDate.day}'),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: _pickDate,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'یادداشت (اختیاری)'),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('ذخیره')),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Run the app and manually verify the full recurring flow**

```bash
flutter run -d android
```

Expected: create a recurring transaction with `startDate` a few days in the past and `frequency: daily`; fully close and relaunch the app (`flutter run` again, or stop and restart from the device); confirm the missed days now appear as real transactions in the "تراکنش‌ها" tab and the recurring item's implicit last-generated date has advanced (re-launching again produces no duplicates).

- [ ] **Step 3: Commit**

```bash
git add lib/features/recurring/presentation/recurring_form_screen.dart
git commit -m "feat: add recurring transaction create/edit/delete form"
```

---

## Phase I — Reports

### Task 24: Reports provider

**Files:**
- Create: `lib/features/reports/presentation/providers/reports_provider.dart`

- [ ] **Step 1: Write the provider**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/finance/finance_calculator.dart';
import '../../../transactions/presentation/providers/transactions_provider.dart';

class SelectedReportMonth {
  const SelectedReportMonth({required this.year, required this.month});
  final int year;
  final int month;
}

final selectedReportMonthProvider = StateProvider<SelectedReportMonth>((ref) {
  final now = DateTime.now();
  return SelectedReportMonth(year: now.year, month: now.month);
});

class ReportData {
  const ReportData({required this.summary, required this.categoryTotals});
  final MonthlySummary summary;
  final Map<int, int> categoryTotals;
}

final reportDataProvider = Provider<AsyncValue<ReportData>>((ref) {
  final transactionsAsync = ref.watch(allTransactionsProvider);
  final selectedMonth = ref.watch(selectedReportMonthProvider);

  return transactionsAsync.whenData((transactions) {
    return ReportData(
      summary: calculateMonthlySummary(
        transactions: transactions,
        year: selectedMonth.year,
        month: selectedMonth.month,
      ),
      categoryTotals: calculateCategoryTotals(
        transactions: transactions,
        year: selectedMonth.year,
        month: selectedMonth.month,
      ),
    );
  });
});
```

- [ ] **Step 2: Verify it compiles**

```bash
flutter analyze
```

Expected: no errors from the new file.

- [ ] **Step 3: Commit**

```bash
git add lib/features/reports/presentation/providers
git commit -m "feat: add reports provider for monthly summary and category totals"
```

---

### Task 25: Reports screen with pie chart

**Files:**
- Modify: `lib/features/reports/presentation/reports_screen.dart`

- [ ] **Step 1: Replace the placeholder with the real report**

```dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/currency_format.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import 'providers/reports_provider.dart';

const _pieColors = [
  Colors.teal,
  Colors.orange,
  Colors.purple,
  Colors.blue,
  Colors.brown,
  Colors.pink,
  Colors.indigo,
  Colors.amber,
];

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportAsync = ref.watch(reportDataProvider);
    final categoriesAsync = ref.watch(expenseCategoriesProvider);
    final selectedMonth = ref.watch(selectedReportMonthProvider);

    return Scaffold(
      appBar: AppBar(title: Text('گزارش ${selectedMonth.year}/${selectedMonth.month}')),
      body: reportAsync.when(
        data: (report) {
          return categoriesAsync.when(
            data: (categories) {
              final categoryNames = {for (final c in categories) c.id: c.name};
              final entries = report.categoryTotals.entries.toList();

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text('درآمد: ${formatToman(report.summary.totalIncome)}', style: const TextStyle(color: Colors.green)),
                      Text('هزینه: ${formatToman(report.summary.totalExpense)}', style: const TextStyle(color: Colors.red)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (entries.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: Text('هزینه‌ای در این ماه ثبت نشده است')),
                    )
                  else ...[
                    SizedBox(
                      height: 220,
                      child: PieChart(
                        PieChartData(
                          sections: [
                            for (var i = 0; i < entries.length; i++)
                              PieChartSectionData(
                                value: entries[i].value.toDouble(),
                                title: categoryNames[entries[i].key] ?? '؟',
                                color: _pieColors[i % _pieColors.length],
                                radius: 80,
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...entries.map(
                      (entry) => ListTile(
                        title: Text(categoryNames[entry.key] ?? '؟'),
                        trailing: Text(formatToman(entry.value)),
                      ),
                    ),
                  ],
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('خطا: $error')),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('خطا: $error')),
      ),
    );
  }
}
```

- [ ] **Step 2: Run the app and manually verify**

```bash
flutter run -d android
```

Expected: report tab shows this month's income/expense totals and a pie chart of expense categories that matches the transactions you've entered; a month with no expenses shows the empty-state message instead of a broken chart.

- [ ] **Step 3: Commit**

```bash
git add lib/features/reports/presentation/reports_screen.dart
git commit -m "feat: build reports screen with monthly summary and category pie chart"
```

---

## Phase J — Security

### Task 26: PIN storage and hashing (TDD)

**Files:**
- Create: `lib/features/security/data/pin_storage.dart`
- Test: `test/features/security/data/pin_storage_test.dart`

- [ ] **Step 1: Write the failing test for the pure hashing function**

```dart
import 'package:financial_management/features/security/data/pin_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PinStorage.hashPin', () {
    test('produces the same hash for the same PIN and salt', () {
      final a = PinStorage.hashPin('1234', 'salt-a');
      final b = PinStorage.hashPin('1234', 'salt-a');
      expect(a, b);
    });

    test('produces a different hash for a different PIN with the same salt', () {
      final a = PinStorage.hashPin('1234', 'salt-a');
      final b = PinStorage.hashPin('4321', 'salt-a');
      expect(a, isNot(b));
    });

    test('produces a different hash for the same PIN with a different salt', () {
      final a = PinStorage.hashPin('1234', 'salt-a');
      final b = PinStorage.hashPin('1234', 'salt-b');
      expect(a, isNot(b));
    });
  });
}
```

- [ ] **Step 2: Run the test to see it fail**

```bash
flutter test test/features/security/data/pin_storage_test.dart
```

Expected: fails to compile — `pin_storage.dart` doesn't exist yet.

- [ ] **Step 3: Implement PIN storage**

```dart
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PinStorage {
  PinStorage(this._storage);
  final FlutterSecureStorage _storage;

  static const _saltKey = 'pin_salt';
  static const _hashKey = 'pin_hash';

  Future<bool> isPinSet() async => (await _storage.read(key: _hashKey)) != null;

  Future<void> setPin(String pin) async {
    final salt = _generateSalt();
    await _storage.write(key: _saltKey, value: salt);
    await _storage.write(key: _hashKey, value: hashPin(pin, salt));
  }

  Future<bool> verifyPin(String pin) async {
    final salt = await _storage.read(key: _saltKey);
    final storedHash = await _storage.read(key: _hashKey);
    if (salt == null || storedHash == null) return false;
    return hashPin(pin, salt) == storedHash;
  }

  Future<void> clearPin() async {
    await _storage.delete(key: _saltKey);
    await _storage.delete(key: _hashKey);
  }

  String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64Url.encode(bytes);
  }

  static String hashPin(String pin, String salt) {
    return sha256.convert(utf8.encode('$salt:$pin')).toString();
  }
}
```

- [ ] **Step 4: Run the test again**

```bash
flutter test test/features/security/data/pin_storage_test.dart
```

Expected: `All tests passed!`

- [ ] **Step 5: Commit**

```bash
git add lib/features/security/data test/features/security/data
git commit -m "feat: add salted PIN hashing and secure storage with unit tests"
```

---

### Task 27: Biometric auth service

**Files:**
- Create: `lib/features/security/domain/auth_service.dart`

- [ ] **Step 1: Write the service**

```dart
import 'package:local_auth/local_auth.dart';

class AuthService {
  AuthService(this._localAuth);
  final LocalAuthentication _localAuth;

  Future<bool> canUseBiometrics() async {
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      return supported && canCheck;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate() async {
    try {
      return await _localAuth.authenticate(
        localizedReason: 'برای ورود به اپلیکیشن هویت خود را تایید کنید',
        options: const AuthenticationOptions(biometricOnly: true, stickyAuth: true),
      );
    } catch (_) {
      return false;
    }
  }
}
```

- [ ] **Step 2: Verify it compiles**

```bash
flutter analyze
```

Expected: no errors from the new file.

- [ ] **Step 3: Commit**

```bash
git add lib/features/security/domain/auth_service.dart
git commit -m "feat: add biometric authentication service wrapper"
```

---

### Task 28: Lock gate, lock screen, and app-lifecycle wiring

**Files:**
- Create: `lib/features/security/presentation/providers/security_provider.dart`
- Create: `lib/features/security/presentation/lock_screen.dart`
- Create: `lib/features/security/presentation/lock_gate.dart`
- Modify: `lib/app.dart`

- [ ] **Step 1: Write the security providers**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

import '../../data/pin_storage.dart';
import '../../domain/auth_service.dart';

final pinStorageProvider = Provider<PinStorage>((ref) {
  return PinStorage(const FlutterSecureStorage());
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(LocalAuthentication());
});

final securityEnabledProvider = FutureProvider<bool>((ref) {
  return ref.watch(pinStorageProvider).isPinSet();
});

/// Starts `true` so a cold start of an app with security enabled always
/// requires unlocking; flipped to `false` once the user authenticates.
final isLockedProvider = StateProvider<bool>((ref) => true);
```

- [ ] **Step 2: Write the lock screen**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/security_provider.dart';

class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  final _pinController = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryBiometric());
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _tryBiometric() async {
    final authService = ref.read(authServiceProvider);
    if (await authService.canUseBiometrics()) {
      final success = await authService.authenticate();
      if (success && mounted) {
        ref.read(isLockedProvider.notifier).state = false;
      }
    }
  }

  Future<void> _submitPin() async {
    final valid = await ref.read(pinStorageProvider).verifyPin(_pinController.text.trim());
    if (valid) {
      ref.read(isLockedProvider.notifier).state = false;
    } else {
      setState(() => _error = 'رمز نادرست است');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 48),
              const SizedBox(height: 16),
              const Text('برای ادامه رمز عبور را وارد کنید'),
              const SizedBox(height: 16),
              TextField(
                controller: _pinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: InputDecoration(labelText: 'رمز عبور', errorText: _error),
                onSubmitted: (_) => _submitPin(),
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _submitPin, child: const Text('ورود')),
              TextButton.icon(
                onPressed: _tryBiometric,
                icon: const Icon(Icons.fingerprint),
                label: const Text('ورود با اثرانگشت/چهره'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 3: Write the lock gate**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'lock_screen.dart';
import 'providers/security_provider.dart';

class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      ref.read(isLockedProvider.notifier).state = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final securityEnabledAsync = ref.watch(securityEnabledProvider);
    return securityEnabledAsync.when(
      data: (enabled) {
        if (!enabled) return widget.child;
        final locked = ref.watch(isLockedProvider);
        return locked ? const LockScreen() : widget.child;
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => widget.child,
    );
  }
}
```

- [ ] **Step 4: Wrap the shell with the lock gate in `app.dart`**

In `lib/app.dart`, change the import and `home:` line:

```dart
import 'features/security/presentation/lock_gate.dart';
```

```dart
      home: const LockGate(child: AppShell()),
```

- [ ] **Step 5: Run the app and manually verify**

```bash
flutter run -d android
```

Expected: with no PIN set, the app opens straight to the home screen with no lock (Task 29 adds the UI to enable a PIN — until then this always shows `enabled: false`). Re-run after Task 29 to verify the locked path.

- [ ] **Step 6: Commit**

```bash
git add lib/features/security/presentation/providers lib/features/security/presentation/lock_screen.dart lib/features/security/presentation/lock_gate.dart lib/app.dart
git commit -m "feat: add lock gate that locks the app on background/resume when security is enabled"
```

---

### Task 29: PIN setup screen

**Files:**
- Create: `lib/features/security/presentation/pin_setup_screen.dart`

- [ ] **Step 1: Write the screen**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/security_provider.dart';

class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key});

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _enable() async {
    final pin = _pinController.text.trim();
    if (pin.length < 4) {
      setState(() => _error = 'رمز باید حداقل ۴ رقم باشد');
      return;
    }
    if (pin != _confirmController.text.trim()) {
      setState(() => _error = 'رمزها یکسان نیستند');
      return;
    }
    await ref.read(pinStorageProvider).setPin(pin);
    ref.invalidate(securityEnabledProvider);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _disable() async {
    await ref.read(pinStorageProvider).clearPin();
    ref.invalidate(securityEnabledProvider);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final securityEnabledAsync = ref.watch(securityEnabledProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('قفل امنیتی')),
      body: securityEnabledAsync.when(
        data: (enabled) {
          if (enabled) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('قفل امنیتی فعال است'),
                  const SizedBox(height: 16),
                  OutlinedButton(onPressed: _disable, child: const Text('غیرفعال کردن قفل')),
                ],
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _pinController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'رمز جدید'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _confirmController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'تکرار رمز', errorText: _error),
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: _enable, child: const Text('فعال کردن قفل')),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('خطا: $error')),
      ),
    );
  }
}
```

- [ ] **Step 2: Run the app and manually verify the full security flow**

```bash
flutter run -d android
```

Expected (once Task 30 wires navigation from Settings): enabling a PIN, then backgrounding and resuming the app (or fully restarting it), shows the lock screen; the correct PIN unlocks it, an incorrect one shows an error and stays locked; disabling the lock returns the app to always-unlocked.

- [ ] **Step 3: Commit**

```bash
git add lib/features/security/presentation/pin_setup_screen.dart
git commit -m "feat: add PIN setup/disable screen"
```

---

## Phase K — Settings and final wiring

### Task 30: Settings screen

**Files:**
- Modify: `lib/features/settings/presentation/settings_screen.dart`

- [ ] **Step 1: Replace the placeholder with real navigation links**

```dart
import 'package:flutter/material.dart';

import '../../accounts/presentation/accounts_screen.dart';
import '../../categories/presentation/categories_screen.dart';
import '../../recurring/presentation/recurring_screen.dart';
import '../../security/presentation/pin_setup_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تنظیمات')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: const Text('حساب‌ها'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AccountsScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: const Text('دسته‌ها'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CategoriesScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.repeat),
            title: const Text('تراکنش‌های تکراری'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const RecurringScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('قفل امنیتی'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PinSetupScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Run full analysis**

```bash
flutter analyze
```

Expected: `No issues found!` — every screen created as a placeholder in Task 8 is now reachable and every file in the project compiles.

- [ ] **Step 3: Run the full test suite**

```bash
flutter test
```

Expected: `All tests passed!` (database, finance calculator, recurring schedule, PIN hashing).

- [ ] **Step 4: Commit**

```bash
git add lib/features/settings/presentation/settings_screen.dart
git commit -m "feat: wire settings screen to accounts, categories, recurring, and security"
```

---

### Task 31: Full manual verification pass on Android

No new files — this is the end-to-end walkthrough confirming every spec requirement actually works together on a real or emulated device, per the design spec's testing strategy (unit tests for financial logic, manual verification for the rest).

- [ ] **Step 1: Run on a connected Android device or emulator**

```bash
flutter run -d android
```

- [ ] **Step 2: Walk through this checklist on-device**

  - [ ] Create at least 2 accounts (one cash, one bank) with different opening balances
  - [ ] Confirm each account's balance on the Accounts screen equals its opening balance before any transactions
  - [ ] Add an expense category and an income category from Settings → دسته‌ها
  - [ ] Add an income transaction to account A; confirm A's balance and the home screen's total balance both increase by that amount
  - [ ] Add an expense transaction to account A; confirm both balances decrease accordingly
  - [ ] Add a transfer from account A to account B; confirm A decreases, B increases, and the home screen's total balance is unchanged
  - [ ] Confirm the transactions list shows all entries with correct color coding (green income, red expense, neutral transfer) and the account filter works
  - [ ] Add a recurring monthly expense with a start date a few days in the past; fully stop and relaunch the app; confirm the missed occurrence now appears as a real transaction and relaunching again does not duplicate it
  - [ ] Open the Reports tab; confirm the pie chart segments match the expense categories and amounts entered, and the income/expense totals match the current month's entries
  - [ ] Enable the PIN lock in Settings, then send the app to the background and bring it back; confirm the lock screen appears and the correct PIN unlocks it
  - [ ] If the test device has a fingerprint/face unlock configured, confirm the biometric prompt appears on the lock screen and successfully unlocks the app
  - [ ] Disable the PIN lock and confirm the app no longer locks on resume

- [ ] **Step 3: Fix any issues found during the walkthrough**, adding a regression test first if the bug is in the financial calculation or recurring scheduling logic (per `superpowers:systematic-debugging` / `superpowers:test-driven-development`), otherwise fixing the UI directly and re-verifying by hand.

- [ ] **Step 4: Commit** (only if fixes were needed)

```bash
git add -A
git commit -m "fix: address issues found during end-to-end manual verification"
```

---

## What's deliberately out of scope for this plan

Per the spec's "خارج از محدوده V1" section: cloud sync, bank account linking, budget alerts, multi-user/sharing, multi-currency, and the actual iOS build/run (blocked on Mac access — no code changes are needed for it later, per Task 2's biometric setup already covering both platforms).
