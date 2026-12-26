# Budgets and Goals Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Monthly category limits with warnings, savings goals, and limit suggestions from the user's own spending.

**Architecture:** Two new Drift tables (`budgets`, `goals`) with repositories in `lib/features/budget/`; all money math is pure functions in `features/budget/domain/`; Riverpod providers combine the streams with those functions. No network, no new packages.

**Tech Stack:** Flutter, Riverpod 3, Drift 2.35, shamsi_date (`JalaliMonth`).

**Spec:** `docs/superpowers/specs/2026-12-26-budget-goals-design.md`

**Precondition:** execute after `2026-12-26-pwa-telegram-backup.md` is finished, on a new branch. Task 3 modifies the backup screen that plan creates.

## Global Constraints

- Money is `int` Toman, never `double`; digits displayed Latin (`formatToman`); typed digits pass through `normalizeDigits`.
- Months are Jalali (`core/calendar/jalali_month.dart`).
- UI text is Persian, RTL, inline strings; screens use the shared widgets (`AppScaffold`, `AppCard`, `FormPage`, `PageHeader`, `DateField`, `confirmDelete`) and fit 360×760 at large text.
- Enums persisted by index are append-only. `schemaVersion` 1 → 2 with `onUpgrade`; no data loss.
- A limit is optional; transfers never count; a month's spending includes future-dated expenses of that month.
- No suggested limit is saved without the user's confirmation. No category is cut by more than 30%.
- `database.g.dart` is committed (`dart run build_runner build --delete-conflicting-outputs`).
- Before every commit: `flutter analyze` clean and `flutter test` passes.
- Ask the user before downloading a file or publishing/deploying.

## Review Focus

1. A goal dated this month: from today on it is active with 1 month remaining; an earlier day is overdue (Task 4).
2. Editing an expense downward or moving it to another month: the message reflects the saved month's new total (Task 6).
3. App kept in memory across a Jalali month change: home shows the new month after resume (Task 6).
4. Very large amounts (10¹² Toman): `spent * 100` and cuts stay exact ints (Tasks 4, 5). The web build's safe integer limit is 2⁵³.
5. A category with a limit is renamed or deleted: the budget follows or goes with it (Task 2).

---

### Task 1: Schema version 2

**Files:**
- Modify: `lib/core/database/database.dart`, `database.g.dart` (generated)
- Test: `test/core/database/migration_test.dart`, `test/core/database/v1_schema.dart`

**Interfaces:**
- Produces: table `Budgets` (`categoryId` int, primary key, references `Categories.id`; `monthlyLimit` int nullable; `isFixed` bool default false), data class `Budget`; table `Goals` (`id` autoincrement; `name` text; `targetAmount` int; `savedAmount` int default 0; `targetDate` dateTime), data class `Goal`.

- [ ] **Step 1:** Before touching the schema, capture the v1 DDL: run a temporary test that opens `AppDatabase(NativeDatabase.memory())` and prints `SELECT sql FROM sqlite_master WHERE sql IS NOT NULL`; save the statements as `const v1Schema = <String>[...]` in `v1_schema.dart`; delete the temporary test.
- [ ] **Step 2:** Failing test `upgrading v1 keeps data and adds empty budgets and goals`: open `AppDatabase(NativeDatabase.memory(setup: ...))` where setup runs `v1Schema`, inserts one account, category and transaction, then `PRAGMA user_version = 1`. Expect the three rows unchanged, `budgets` and `goals` select empty, an insert into `budgets` with an unknown `categoryId` throws, and `schemaVersion == 2`. Second test `a fresh database has budgets and goals`.
- [ ] **Step 3:** Run `flutter test test/core/database`; expected FAIL (no `budgets`).
- [ ] **Step 4:** Add the tables, `schemaVersion => 2`, `onUpgrade: (m, from, to)` creating both tables when `from < 2`; regenerate.
- [ ] **Step 5:** Tests PASS. Commit `feat: add budgets and goals tables`.

### Task 2: Repositories and providers

**Files:**
- Create: `lib/features/budget/data/budget_repository.dart`, `goal_repository.dart`, `lib/features/budget/presentation/providers/budget_provider.dart`
- Modify: `lib/features/categories/data/category_repository.dart`, `test/ui/ui_harness.dart`
- Test: `test/features/budget/budget_repository_test.dart`

**Interfaces:**
- Produces: `BudgetRepository(AppDatabase)`: `Stream<List<Budget>> watchAll()`, `Future<void> save(int categoryId, {required int? monthlyLimit, required bool isFixed})` (upsert; deletes the row when limit is null and not fixed; `ArgumentError` when limit <= 0). `GoalRepository(AppDatabase)`: `watchAll()` (by `targetDate`), `add({name, targetAmount, savedAmount, targetDate})`, `update(Goal)`, `delete(int id)`; `ArgumentError` when `targetAmount <= 0` or `savedAmount < 0`. Providers `budgetRepositoryProvider`, `goalRepositoryProvider`, `budgetsProvider`, `goalsProvider` (StreamProviders).

- [ ] **Step 1:** Failing tests: `save upserts one row per category`; `null limit and not fixed removes the row`; `null limit but fixed keeps it`; `zero limit throws`; `goal rejects zero target and negative saved`; `deleting an unused category removes its budget`; `deleting a category with transactions keeps its budget` (still `StateError`); `renaming a category keeps its budget`.
- [ ] **Step 2:** FAIL. **Step 3:** Implement. `CategoryRepository.delete` does the reference checks, budget delete and category delete inside one `_db.transaction`. Override `budgetsProvider` and `goalsProvider` with empty streams in `pumpScreen`.
- [ ] **Step 4:** PASS. **Step 5:** Commit `feat: add budget and goal repositories`.

### Task 3: Backup version 2

**Files:**
- Modify: `lib/features/backup/domain/backup_codec.dart`, `data/backup_repository.dart`, `presentation/backup_screen.dart`
- Test: `test/features/backup/backup_codec_test.dart`, `backup_repository_test.dart`, `backup_screen_test.dart`, `sample_backup.dart`

**Interfaces:**
- Produces: `backupVersion = 2`; `BackupData` gains `List<Budget> budgets` and `List<Goal> goals` (default `const []`) and `int version` (default `backupVersion`; `decodeBackup` sets the file's). JSON keys `budgets` (`categoryId`, `monthlyLimit`, `isFixed`) and `goals` (`id`, `name`, `targetAmount`, `savedAmount`, `targetDate` epoch seconds).

- [ ] **Step 1:** Failing tests: `version 2 round trips budgets and goals`; `version 1 file decodes with no budgets or goals and version 1`; `version 3 is rejected`; rejected: budget for unknown category, for an income category, duplicate `categoryId`, limit 0, goal target 0, negative saved, duplicate goal id; `restoring over a database with budgets succeeds and replaces them`; `restoring a version 1 file leaves budgets and goals empty`; screen: `confirming a version 1 file warns that limits and goals will be removed`.
- [ ] **Step 2:** FAIL. **Step 3:** Implement. `replaceAll` deletes `budgets` and `goals` before `categories`, inserts budgets after categories. Confirm-dialog extra line for version 1: `این فایل قدیمی است؛ سقف‌ها و هدف‌های فعلی پاک می‌شوند.`
- [ ] **Step 4:** PASS. **Step 5:** Commit `feat: include budgets and goals in backups`.

### Task 4: Status and goal math

**Files:**
- Create: `lib/features/budget/domain/budget_status.dart`, `goal_math.dart`
- Test: `test/features/budget/budget_status_test.dart`, `goal_math_test.dart`

**Interfaces:**
- Consumes: `calculateCategoryTotals`, `Budget`, `Goal`.
- Produces:
  - `enum BudgetLevel { ok, notice, over }`; `BudgetStatus(int categoryId, int spent, int limit, BudgetLevel level)`; `List<BudgetStatus> budgetStatuses({required List<Budget> budgets, required List<TransactionEntry> transactions, required JalaliMonth month})` (only rows with a limit); `int totalOverspend(List<BudgetStatus>)`.
  - `enum GoalState { active, completed, overdue }`; `GoalState goalState(Goal, DateTime today)`; `int monthsRemaining(DateTime targetDate, DateTime today)`; `int requiredMonthly(Goal, DateTime today)`; `int totalRequiredMonthly(List<Goal>, DateTime today)`; `int? overspendDays(int overspend, int requiredMonthly)`.

Rules: `over` when `spent > limit`; `notice` when not fixed, `spent * 100 >= limit * 80` and not over. `completed` when `savedAmount >= targetAmount` (checked first); `overdue` when the target day is before today's day. Months remaining = Jalali months from today's to the target's, inclusive, at least 1. Required = ceil of the remainder over months, 0 unless active. Days = `(overspend * 30 / required).round()`; null when required is 0 or the result is 0.

- [ ] **Step 1:** Failing tests, limit 1000: spent 799 → ok, 800 → notice, 1000 → notice, 1001 → over; fixed category 1000 → ok, 1001 → over; transfers and other months ignored; `totalOverspend` sums only the excess. Goals with today 2026-12-26 (1405/10/05): target same day → 1 month, active; 2026-12-25 → overdue, required 0; saved >= target → completed even if overdue; target in 1405/12, remainder 10 → 3 months, required 4; `overspendDays(200, 3000) == 2`, `(1, 1000000) == null`, `(500, 0) == null`; limit `1000000000000` stays exact.
- [ ] **Step 2:** FAIL. **Step 3:** Implement. **Step 4:** PASS. **Step 5:** Commit `feat: budget levels and goal math`.

### Task 5: Limit suggestion

**Files:**
- Create: `lib/features/budget/domain/limit_suggestion.dart`
- Test: `test/features/budget/limit_suggestion_test.dart`

**Interfaces:**
- Consumes: Task 4 goal functions.
- Produces: `LimitSuggestion suggestLimits({required List<TransactionEntry> transactions, required Set<int> fixedCategoryIds, required List<Goal> goals, required DateTime today})` with fields `SuggestionStatus status` (`noCompleteMonth`, `noIncome`, `noActiveGoal`, `reachable`, `unreachable`), `Map<int, int> limits`, `bool spendingExceedsIncome`, `Map<int, JalaliMonth> achievable` (goal id → month), `bool noAchievableDate`.

Rules:
- Complete months: finished months after the month of the earliest transaction, the latest 3 at most. None → `noCompleteMonth`, empty limits.
- Averages = sum over those months / their count, rounded; a month without spending counts as 0. Categories whose average is 0 are omitted from `limits`.
- No income in the window → `noIncome`, limits = averages. No active goal → `noActiveGoal`, limits = averages, `spendingExceedsIncome` when average expense > average income.
- `maxCut` = Σ `avg * 30 ~/ 100` over non-fixed categories. `deficit` = required − (avg income − avg total expense).
- deficit <= 0 → averages, `reachable`. deficit <= maxCut → each non-fixed category cut by `ceil(deficit * avg / Σ non-fixed avg)`, capped at `avg * 30 ~/ 100`, `reachable`. Otherwise each cut by its cap, `unreachable`.
- When unreachable: capacity = avg income − avg expense + maxCut. capacity <= 0 → `noAchievableDate`. Else, active goals by `targetDate`: months needed for goal k = ceil(Σ remainders 1..k / capacity), achievable = current month + that − 1; record only goals where it is after the target's month.

- [ ] **Step 1:** Failing tests, one per rule above, including: first transaction mid-month excludes that month; only the latest 3 of 5 months are used; a category spent in one of 3 months averages a third; fixed rent 500 + food 1000 with deficit 100 → rent 500, food 900; deficit 400 → food 700, `unreachable`; two goals with capacity giving the second a later month; capacity <= 0 → `noAchievableDate`.
- [ ] **Step 2:** FAIL. **Step 3:** Implement. **Step 4:** PASS. **Step 5:** Commit `feat: suggest category limits from past spending`.

### Task 6: Warnings

**Files:**
- Create: `lib/features/budget/domain/budget_messages.dart`, `lib/features/budget/presentation/budget_banner.dart`, `lib/core/time/now_provider.dart`
- Modify: `transaction_form_screen.dart`, `home_screen.dart`, `home_provider.dart`, `app_shell.dart`
- Test: `test/features/budget/budget_messages_test.dart`, `test/ui/budget_warning_test.dart`

**Interfaces:**
- Consumes: Task 4; `budgetsProvider`, `goalsProvider`.
- Produces: `String? categoryMessage(BudgetStatus, {required String categoryName, required JalaliMonth month})`; `String? impactMessage({required int overspend, required int requiredMonthly})`; `final nowProvider = Provider<DateTime>((ref) => DateTime.now())`.

Exact copy (`{month}` is the Jalali month name, amounts via `formatToman`, percent = `spent * 100 ~/ limit`):
- notice: `«{category}» به {percent}٪ سقف {month} رسیده است.`
- over: `«{category}» در {month}، {excess} از سقف بیشتر شده است.`
- impact: `اضافه‌خرج این ماه (همه‌ی دسته‌ها) معادل حدود {N} روز پس‌انداز لازم است.`

- [ ] **Step 1:** Failing tests: the three strings exactly, `ok` → null, no impact without required saving; widget: saving an expense that crosses the limit shows the over snackbar with the month of the transaction's date; editing it back under shows none; income and transfer show none; home shows the banner (category messages and the impact line) for the current month only; after overriding `nowProvider` to the next month and invalidating, the banner is gone.
- [ ] **Step 2:** FAIL.
- [ ] **Step 3:** Implement. After saving an expense, read `watchAll().first` from the transaction, budget and goal repositories, take `ScaffoldMessenger.of(context)` before `pop`, and show category message plus impact line. `homeDashboardProvider` uses `ref.watch(nowProvider)`; `AppShell` becomes a `ConsumerStatefulWidget` with a `WidgetsBindingObserver` that invalidates `nowProvider` on `resumed`.
- [ ] **Step 4:** PASS. **Step 5:** Commit `feat: warn when a category passes its limit`.

### Task 7: Limit and fixed flag in the category form

**Files:**
- Modify: `lib/features/categories/presentation/category_form_screen.dart`
- Test: `test/ui/category_budget_test.dart`

**Interfaces:**
- Consumes: `BudgetRepository.save`, `budgetsProvider`.

- [ ] **Step 1:** Failing tests: expense form shows `سقف ماهانه (تومان) — اختیاری` and switch `مبلغ ثابت (مثل اجاره)`; income form shows neither; Persian digits are saved as the int; `0` shows `مبلغ باید بزرگتر از صفر باشد`; existing values are prefilled; clearing both removes the budget.
- [ ] **Step 2:** FAIL. **Step 3:** Implement; save the budget after the category, using the id returned by `add` for a new one.
- [ ] **Step 4:** PASS. **Step 5:** Commit `feat: set a monthly limit per category`.

### Task 8: Budget and goals screen

**Files:**
- Create: `lib/features/budget/presentation/budget_screen.dart`, `goal_form_screen.dart`, `suggestion_card.dart`
- Modify: `home_screen.dart`, the project notes
- Test: `test/ui/budget_screen_test.dart`

**Interfaces:**
- Consumes: Tasks 2, 4, 5, 6.
- Produces: `BudgetScreen`, `GoalFormScreen({Goal? goal})`.

- [ ] **Step 1:** Failing tests: home has an entry `بودجه و هدف` that opens the screen; a category with a limit shows spent, limit and level; a goal shows its required monthly saving; completed shows `کامل شد`; overdue shows `تاریخ گذشته، تاریخ تازه بدهید`; adding a goal through the form lists it; each `SuggestionStatus` shows its explanation; accepting the suggestion after a confirm dialog saves the limits and keeps fixed flags; cancelling saves nothing; screen and goal form fit 360×760 at large text.
- [ ] **Step 2:** FAIL.
- [ ] **Step 3:** Implement. `DateField` plus the date picker the PWA plan introduced (Jalali). Explanations: `برای پیشنهاد، دست‌کم یک ماه کامل داده لازم است.` / `درآمدی ثبت نشده؛ پیشنهادها فقط میانگین خرج شماست.` / `خرج شما از درآمد بیشتر است.` / `با کم کردن حداکثر ۳۰٪ هم هدف تا تاریخ خودش نمی‌رسد.` / `با وضع فعلی تاریخی قابل محاسبه نیست.`
- [ ] **Step 4:** PASS. **Step 5:** Update the project notes (budgets, goals, schema 2, backup 2, widget tests exist). Commit `feat: add budget and goals screen`.
- [ ] **Step 6:** Before any release, tell the user to export a backup; deploy only with permission. On the iPhone: update, confirm old data is intact, set a limit, cross it, see the warning.
