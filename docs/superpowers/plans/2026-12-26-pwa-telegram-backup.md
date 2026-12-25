# PWA, Jalali Calendar and Telegram Backup Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Run the app on an iPhone as an installable offline PWA, with Jalali months, file backup/restore and a monthly Telegram report.

**Architecture:** The existing feature-first Flutter app gains a web target. Platform differences sit behind conditional imports (`core/database/connection/`, `core/platform/`). Backup and Telegram are new features built on the existing repositories, with all decisions (what to send, what is valid) in pure functions.

**Tech Stack:** Flutter 3.47.1, Riverpod 3, Drift 2.35.0 (WASM on web), sqlite3 3.5.2, shamsi_date 1.1.1, persian_datetime_picker 3.2.0, http 1.7.0, file_picker 13.6.3, share_plus 13.3.1, shared_preferences, web.

**Spec:** `docs/superpowers/specs/2026-12-25-pwa-telegram-backup-design.md` (Persian). Executors read both.

## Global Constraints

- No COOP/COEP headers: Drift uses whatever storage mode it can without them; Task 6 records which one the iPhone picks.
- No server. Telegram is web only. Android must still build and keeps file backup/restore.
- No real financial data goes into the PWA until Task 6 has passed on the iPhone.
- Ask the user before: downloading any file (name, source, size), creating any account, publishing anything. The user types the bot token and any password themselves.
- UI text is Persian; digits are Latin; money is `int` Toman; stored dates stay `DateTime` (no schema change, `schemaVersion` stays 1).
- Jalali is the basis for months and years; the Gregorian equivalent is shown alongside, e.g. `دی 1405 · Dec 2026 – Jan 2027`.
- Telegram requests must not trigger a CORS preflight: GET, form-encoded or multipart only; no `application/json`, custom headers or upload progress.
- Web build: `flutter build web --no-web-resources-cdn`, then `dart run tool/generate_sw.dart`. No request to another origin at startup.
- Before every commit: `flutter analyze` reports no issues and `flutter test` passes.

## Review Focus

1. Restore removes an account that the transaction filter still selects: the list screen must not crash (Task 6).
2. A backup file that is truncated, not JSON, or starts with a BOM: rejected with a message and nothing changes; a BOM alone is accepted (Task 5).
3. Token pasted with spaces, a newline or Persian digits: it still connects (Task 10).
4. Phone clock set backwards, so the last sent month is in the future: nothing is sent, nothing crashes (Task 11).
5. "Send now" while offline or with Telegram blocked: a readable message, saved month state unchanged (Task 11).

---

### Task 1: Risk spike on the iPhone (gate)

**Files:** Create: `spike/index.html`, `spike/sw.js`, `spike/README.md` (results)

Throwaway plain HTML/JS, no Flutter. It tests only platform behaviour.

- [ ] **Step 1:** Write a page with five buttons: save/read a value in IndexedDB; show `navigator.storage.persist()` result and standalone state; send a small file to Telegram with `multipart` `sendDocument` (token and chat id typed by the user on the phone, never stored in the repo); share/download a generated `.json` (`navigator.share` with files, falling back to a download link); pick a file and show its content. `sw.js` caches the page.
- [ ] **Step 2:** Ask the user to choose the permanent project name (it fixes the URL, and data is tied to the URL), create a free Cloudflare account, and upload `spike/` as a Pages direct upload. The user does this; give the steps.
- [ ] **Step 3:** User installs to Home Screen and records in `spike/README.md`: value survives closing and reboot; opens in airplane mode; Telegram file arrives on their normal connection; file can be saved; a file saved from Telegram can be picked.
- [ ] **Step 4:** If any result fails, stop and revise the spec with the user. Otherwise commit `spike/`.

### Task 2: Web target and database connection

**Files:**
- Create: `web/` (via `flutter create --platforms=web .`), `lib/core/database/connection/connection.dart`, `native.dart`, `web.dart`, `lib/core/database/storage_status.dart`, `web/sqlite3.wasm`, `web/drift_worker.dart.js`
- Modify: `lib/core/database/database.dart`, `lib/main.dart`, `pubspec.yaml`

**Interfaces:**
- Produces: `enum StorageStatus { persistent, notGuaranteed, memoryOnly }`; `QueryExecutor openConnection()` and `Future<StorageStatus> storageStatus()` from `connection.dart` (conditional export on `dart.library.js_interop`); `storageStatusProvider` (`Provider<StorageStatus>`, overridden in `main`).

- [ ] **Step 1:** Commit the pending the project notes, spec and this plan on a new branch `pwa`.
- [ ] **Step 2:** `flutter create --platforms=web .`; check `git diff` touches no Android/iOS file, revert any that changed.
- [ ] **Step 3:** Ask to download `sqlite3.wasm` (sqlite3.dart release matching 3.5.2) and the Drift worker (drift release 2.35.0); put them in `web/`.
- [ ] **Step 4:** Move `_openConnection` to `native.dart` (same file name `app.sqlite`, so Android data is kept). `web.dart` uses `WasmDatabase.open(databaseName: 'app', sqlite3Uri: 'sqlite3.wasm', driftWorkerUri: 'drift_worker.dart.js')` inside `LazyDatabase`; map `inMemory` to `memoryOnly`; otherwise `persistent` only if `navigator.storage.persist()` returns true. Native always returns `persistent`.
- [ ] **Step 5:** Run: `flutter test` (PASS), `flutter build web --no-web-resources-cdn` and `flutter build apk --debug` (both succeed), `flutter run -d chrome`: add an account, reload, it is still there.
- [ ] **Step 6:** Commit `feat: add web target with WASM database`.

### Task 3: Install gate, storage warnings, offline

**Files:**
- Create: `lib/core/platform/web_env.dart` (+ `web_env_native.dart`, `web_env_web.dart`), `lib/features/install/presentation/install_gate.dart`, `tool/generate_sw.dart`, `tool/service_worker.dart`, `assets/fonts/Vazirmatn-Regular.ttf`, `Vazirmatn-Bold.ttf`
- Modify: `lib/app.dart`, `web/index.html`, `web/manifest.json`, `web/icons/`, `pubspec.yaml`
- Test: `test/features/install/install_gate_test.dart`, `test/tool/service_worker_test.dart`

**Interfaces:**
- Produces: `bool get isIosBrowserNotInstalled`; `InstallGate({required bool blocked, required StorageStatus status, required Widget child})`; `String buildServiceWorker(List<String> files, String version)`.

- [ ] **Step 1:** Failing tests:
```dart
// blocked: true -> find.text('Add to Home Screen') guidance, child absent
// status: memoryOnly -> warning shown, child absent
// status: notGuaranteed -> child present, warning banner present
final sw = buildServiceWorker(['index.html', 'sqlite3.wasm'], 'abc');
expect(sw, contains("'finance-abc'"));
expect(sw, contains('sqlite3.wasm'));
expect(sw, contains('addAll'));              // all-or-nothing install
expect(sw, isNot(contains('skipWaiting')));  // activates on next launch
expect(sw, isNot(contains('indexedDB')));
```
- [ ] **Step 2:** Run both test files; FAIL (undefined).
- [ ] **Step 3:** Implement. The worker is cache-first, deletes only other `finance-*` caches on activate. `generate_sw.dart` lists every file under `build/web` (excluding `sw.js` and `flutter_service_worker.js`), uses a SHA-256 of their contents as version, writes `build/web/sw.js`. `index.html` registers `sw.js`. The iOS guidance also says deleting the icon may delete the data.
- [ ] **Step 4:** Ask to download Vazirmatn (OFL); declare it in `pubspec.yaml`, set `fontFamily: 'Vazirmatn'`. Persian name `مدیریت مالی` in the manifest.
- [ ] **Step 5:** Tests PASS. Build, serve `build/web`, load once, go offline in DevTools, reload: app starts, Persian renders, no cross-origin request in the Network tab.
- [ ] **Step 6:** Commit `feat: installable offline PWA`.

### Task 4: Lock covers every route

**Files:**
- Modify: `lib/app.dart`, `lib/features/security/presentation/lock_gate.dart`, `lock_screen.dart`, `providers/security_provider.dart`, `lib/features/security/data/pin_storage.dart`
- Test: `test/features/security/presentation/lock_gate_test.dart`, `pin_storage_test.dart`

**Interfaces:**
- Produces: `PinStorage(FlutterSecureStorage storage, SharedPreferencesAsync flags)`; `isPinSet()` is true if the flag `pin_enabled` is set *or* a credential exists; `biometricsAvailableProvider` (`FutureProvider<bool>`, false on web).

- [ ] **Step 1:** Failing tests (override the storage providers with fakes):
  - `pushed route is hidden after pause` and `after hidden`: push a second page, send the lifecycle state, `find.text('second')` finds nothing, PIN field is shown.
  - `form text survives lock and unlock`: type `abc` in the pushed page, lock, enter PIN, `find.text('abc')` findsOneWidget.
  - `flag set but credential unreadable stays locked`.
  - `no PIN never locks`.
- [ ] **Step 2:** Run; the first three FAIL.
- [ ] **Step 3:** Move the gate to `MaterialApp.builder`. Keep one constant tree: the child always mounted inside `Visibility(maintainState: true)` + `ExcludeFocus`; when locked or loading, stack the lock UI above it in its own `Overlay` (not a second `Navigator`). Lock on `paused` and `hidden`. Hide the biometric button when unavailable.
- [ ] **Step 4:** Tests PASS. Commit `fix: lock covers pushed routes and keeps form state`.

### Task 5: Backup format and restore

**Files:**
- Create: `lib/features/backup/domain/backup_codec.dart`, `lib/features/backup/data/backup_repository.dart`
- Test: `test/features/backup/backup_codec_test.dart`, `backup_repository_test.dart`

**Interfaces:**
- Produces: `class BackupData { List<Account> accounts; List<Category> categories; List<TransactionEntry> transactions; List<RecurringTransaction> recurring; }`; `const backupVersion = 1`; `String encodeBackup(BackupData data, {required DateTime createdAt})`; `BackupData decodeBackup(String source)` throws `BackupFormatException(String message)`; `BackupRepository(AppDatabase db)` with `Future<BackupData> read()` and `Future<void> replaceAll(BackupData data)`.

JSON: `{"version":1,"createdAt":<epoch s>,"accounts":[],"categories":[],"transactions":[],"recurring":[]}`; field names as in the Drift classes, enums as index, dates as epoch seconds.

- [ ] **Step 1:** Failing tests: `round trip keeps ids, enums, nulls and lastGeneratedDate`; decode throws for: `'{'`, `'[]'`, `version: 2`, unknown account/category id, enum index 9, `amount: 0`, recurring `type: transfer`, transfer without `toAccountId`, duplicate ids; `leading \uFEFF is accepted`; repository: `replaceAll removes seeded categories not in the file`; `failed insert leaves old data`.
- [ ] **Step 2:** Run; FAIL.
- [ ] **Step 3:** Implement. All validation happens in `decodeBackup`. `replaceAll` is one `db.transaction`: delete transactions, recurring, categories, accounts; insert accounts, categories, recurring, transactions.
- [ ] **Step 4:** PASS. Commit `feat: add backup format and restore`.

### Task 6: Backup UI (gate for real data)

**Files:**
- Create: `lib/features/backup/data/backup_file_service.dart`, `lib/features/backup/presentation/backup_screen.dart`, `providers/backup_provider.dart`
- Modify: `settings_screen.dart`, `pubspec.yaml`
- Test: `test/features/backup/backup_screen_test.dart`

**Interfaces:**
- Produces: `BackupFileService { Future<void> export(String json, String fileName); Future<String?> pick(); }`; `backupRepositoryProvider`; `backupFileServiceProvider`; `lastBackupAtProvider` (shared_preferences key `last_backup_at`).

- [ ] **Step 1:** Failing tests with a fake file service: `cancel leaves data`; `confirm replaces data, resets transactionFilterProvider and runs recurring generation`; `invalid file shows message`; `filter on a removed account does not crash TransactionsScreen`; `reminder shows days when last backup is older than 30 days`.
- [ ] **Step 2:** Run; FAIL.
- [ ] **Step 3:** Implement. Export via `SharePlus` with `XFile.fromData`, `fileNameOverrides: ['finance-backup-YYYY-MM-DD.json']`, download fallback on. Pick any file type via `FilePicker.pickFile()`, decode UTF-8.
- [ ] **Step 4:** PASS. Commit `feat: add backup and restore screen`.
- [ ] **Step 5:** With the user's permission upload `build/web` to the same Pages project. On the iPhone: export, add a transaction, restore, the added one is gone; lock, offline start and Drift storage mode checked and noted in `spike/README.md`. Only now may real data be entered.

### Task 7: Jalali months

**Files:**
- Create: `lib/core/calendar/jalali_month.dart`
- Modify: `lib/core/utils/date_format.dart`, `lib/core/finance/finance_calculator.dart`, `home_provider.dart`, `home_screen.dart`, `reports_provider.dart`, `reports_screen.dart`, `pubspec.yaml`
- Test: `test/core/calendar/jalali_month_test.dart`, `finance_calculator_test.dart`, `date_format_test.dart`

**Interfaces:**
- Produces: `class JalaliMonth implements Comparable<JalaliMonth>` with `year`, `month`, `JalaliMonth.of(DateTime)`, `next`, `previous`, `DateTime get start`, `DateTime get endExclusive`, `int get length`, `String get label`, `==`; `formatDate(DateTime)` returns `1405/10/05 · 2026/12/26`; `calculateMonthlySummary({transactions, required JalaliMonth month})`; `calculateCategoryTotals` likewise; `calculateBalanceBefore({accounts, transactions, required DateTime before})`; `selectedReportMonthProvider` holds a `JalaliMonth`.

- [ ] **Step 1:** Failing tests:
```dart
final dey = JalaliMonth.of(DateTime(2026, 12, 26));
expect((dey.year, dey.month), (1405, 10));
expect(dey.start, DateTime(2026, 12, 22));
expect(dey.endExclusive, DateTime(2027, 1, 21));
expect(dey.label, 'دی 1405 · Dec 2026 – Jan 2027');
expect(JalaliMonth(1403, 12).length, 30);
expect(JalaliMonth(1405, 12).length, 29);
expect(JalaliMonth(1405, 12).next, JalaliMonth(1406, 1));
// summary for dey includes 2027-01-20 23:59 and excludes 2026-12-21 and 2027-01-21
// calculateBalanceBefore ignores entries on or after `before`
```
- [ ] **Step 2:** Run; FAIL. **Step 3:** Implement with `shamsi_date`; update callers (home cards use the current Jalali month; report arrows use `previous`/`next`). **Step 4:** PASS. **Step 5:** Commit `feat: use Jalali months in summaries and reports`.

### Task 8: Jalali recurrence, safe to run twice

**Files:**
- Modify: `recurring_schedule.dart`, `recurring_generation_service.dart`, `recurring_repository.dart` (add `Future<RecurringTransaction?> getById(int id)`)
- Test: `recurring_schedule_test.dart`, `recurring_generation_service_test.dart`

**Interfaces:**
- Produces: `DateTime nextOccurrence(DateTime last, RecurrenceFrequency frequency, {required DateTime startDate})`; `dueOccurrences({lastGeneratedDate, startDate, asOf, frequency})`.

Rule: daily/weekly unchanged but never on or before `startDate`. Monthly: first Jalali month after `last`'s month, on `startDate`'s Jalali day clamped to the month length, and strictly after `startDate`'s day. Yearly: same with a later Jalali year and `startDate`'s Jalali month. Monthly/yearly results are midnight.

- [ ] **Step 1:** Replace the Gregorian monthly/yearly tests (deliberately) with:
  - day 31: start `2026-04-20` (1405/01/31) gives `05-21, 06-21, 07-22, 08-22, 09-22, 10-22` (6th is Mehr 30), and 1406/01 returns to day 31.
  - migrated rule: start `2026-01-15`, last `2026-12-15`, next is `2027-01-15`, nothing on `2026-12-16`.
  - yearly leap: start `2025-03-20` (1403/12/30) gives `2026-03-20`.
  - `startDate` moved to the future: empty until one period after it.
  - service: `two concurrent generateDueTransactions calls insert each occurrence once`.
- [ ] **Step 2:** Run; FAIL.
- [ ] **Step 3:** Implement; inside the DB transaction re-read the rule with `getById` and compute occurrences from that row.
- [ ] **Step 4:** PASS. Commit `feat: Jalali recurrence without duplicate generation`.

### Task 9: Jalali date picker and date-range filter

**Files:**
- Create: `lib/core/widgets/jalali_date_picker.dart`
- Modify: `app.dart` (locale `fa_IR`, `PersianMaterialLocalizations`, `PersianCupertinoLocalizations` before the global delegates), `transaction_form_screen.dart`, `recurring_form_screen.dart`, `transactions_screen.dart`, `transaction_repository.dart`
- Test: `test/features/transactions/transaction_filter_test.dart`

**Interfaces:**
- Produces: `Future<DateTime?> pickJalaliDate(BuildContext context, DateTime initial)` (range 2020-01-01 to 2100); `TransactionFilter.to` renamed to `before` (exclusive).

- [ ] **Step 1:** Failing tests: `before excludes its own midnight and includes 23:59 of the previous day`; `from is inclusive`.
- [ ] **Step 2:** FAIL. **Step 3:** Implement; the range filter UI has "از تاریخ", "تا تاریخ" (passes the following day as `before`) and a clear button. **Step 4:** PASS; check both pickers by hand in Chrome. **Step 5:** Commit `feat: Jalali date picker and date filter`.

### Task 10: Telegram connection

**Files:**
- Create: `lib/features/telegram/data/telegram_client.dart`, `telegram_settings_store.dart`, `presentation/telegram_screen.dart`, `presentation/providers/telegram_provider.dart`
- Modify: `settings_screen.dart` (entry shown only on web)
- Test: `test/features/telegram/telegram_client_test.dart`, `telegram_screen_test.dart`

**Interfaces:**
- Produces: `TelegramClient(http.Client)`: `Future<List<TelegramChat>> findChats(String token)`, `Future<void> sendMessage(String token, int chatId, String text)`, `Future<void> sendDocument(String token, int chatId, String fileName, List<int> bytes)`; `TelegramChat(int id, String name)`; `TelegramException(TelegramError kind)` with `enum TelegramError { network, badToken, webhook, other }`; `String normalizeToken(String input)`; `TelegramSettingsStore` with `token` (secure storage) and `chatId`, `chatName`, `lastSummaryMonth`, `lastFileMonth`, `lastSuccessAt` (shared_preferences), `connect(token, chat, now)`, `disconnect()`.

- [ ] **Step 1:** Failing tests with `MockClient`: private chats only, de-duplicated; `401 -> badToken`; `409 -> webhook`; client exception `-> network`; `sendMessage` is form-encoded and `sendDocument` multipart, no custom headers; `normalizeToken(' ۱۲:ab\n') == '12:ab'`; `connect sets both months to the month before now`; several chats require a choice; empty result shows "دوباره Start بزنید".
- [ ] **Step 2:** FAIL. **Step 3:** Implement. Error text never contains the token or request URL. **Step 4:** PASS. **Step 5:** Commit `feat: connect a Telegram bot`.

### Task 11: Monthly report and send

**Files:**
- Create: `lib/features/telegram/domain/send_plan.dart`, `report_text.dart`, `monthly_send_service.dart`, `lib/core/refresh/refresh_coordinator.dart`
- Modify: `main.dart`, `app.dart`, `app_shell.dart` (error banner), `telegram_screen.dart` ("ارسال الان", last success date), the project notes
- Test: `test/features/telegram/send_plan_test.dart`, `report_text_test.dart`, `monthly_send_service_test.dart`, `test/core/refresh/refresh_coordinator_test.dart`

**Interfaces:**
- Consumes: Tasks 5, 7, 8, 10.
- Produces: `List<JalaliMonth> monthsToSend({required JalaliMonth lastSent, required DateTime now})` (completed months only, oldest first); `String buildReport({required JalaliMonth month, required BackupData data, DateTime? until})`; `MonthlySendService.sendDue(DateTime now)` and `sendNow(DateTime now)`; `RefreshCoordinator.run()` (generate, then `sendDue` on web; concurrent calls share one future).

Report lines: month label, `درآمد`, `هزینه`, each expense category largest first, `موجودی کل پایان ماه` (`calculateBalanceBefore(before: month.endExclusive)`); an empty month is still sent.

- [ ] **Step 1:** Failing tests:
  - `monthsToSend(1405/7, 2026-12-26) == [1405/8, 1405/9]`; `lastSent` current or future gives `[]`.
  - service: each successful text advances `lastSummaryMonth`; failed file leaves `lastFileMonth` and the retry sends only the file; one file per run even with several months; `sendNow` sends current month to date plus file and changes no month state; network error leaves state unchanged.
  - report: exact lines for a fixture with two categories.
  - coordinator: two concurrent `run()` calls generate once and send once.
- [ ] **Step 2:** FAIL. **Step 3:** Implement. Run the coordinator from `main` (not blocking `runApp`) and on `resumed`, also while locked; the banner lives in `AppShell`, so it is seen after unlock. **Step 4:** PASS.
- [ ] **Step 5:** Update the project notes (web commands, Jalali rules, lock, recurrence, new features). Commit `feat: monthly Telegram report and backup`.
- [ ] **Step 6:** With permission, deploy. On the iPhone: connect the bot, "send now" delivers text and file, restore that file works, airplane mode shows the error and keeps state.
