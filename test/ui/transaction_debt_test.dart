import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/database_provider.dart';
import 'package:financial_management/core/theme/app_theme.dart';
import 'package:financial_management/features/debts/data/debt_check.dart';
import 'package:financial_management/features/debts/data/debt_repository.dart';
import 'package:financial_management/features/investments/data/investment_repository.dart';
import 'package:financial_management/features/shell/app_shell.dart';
import 'package:financial_management/features/transactions/presentation/transaction_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

const question = 'کدام وام یا قسط؟ (اختیاری)';

void main() {
  late AppDatabase db;
  setUp(
    () => db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    ),
  );
  tearDown(() => db.close());

  Future<void> open(WidgetTester tester, Widget form) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProviderOverride(db)],
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: const Locale('fa'),
          supportedLocales: const [Locale('fa')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const Scaffold(),
        ),
      ),
    );
    // Over another page, as in the app, so a message can outlive the form.
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute<void>(builder: (_) => form));
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String label, String item) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(item).last);
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, String amount) => tester.enterText(
    find.widgetWithText(TextFormField, 'مبلغ'),
    amount,
  );

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();
  }

  Future<void> debts() async {
    await DebtRepository(db).saveLoan(
      name: 'وام بانک',
      total: 1000,
      date: DateTime(2026, 1, 1),
    );
    await DebtRepository(db).savePurchase(
      name: 'تسویه',
      total: 50,
      date: DateTime(2026, 1, 1),
      paidBefore: 50,
    );
    await InvestmentRepository(db).savePurchase(
      InvestmentsCompanion.insert(
        amount: 900,
        date: DateTime(2026, 1, 1),
        kind: InvestmentKind.coin,
        coinType: const Value(CoinType.half),
      ),
      installments: (paidBefore: 0, schedule: null),
    );
  }

  Future<List<TransactionEntry>> entries() =>
      db.select(db.transactionEntries).get();

  testWidgets('only a new اقساط expense asks which debt', (tester) async {
    await debts();
    await open(tester, const TransactionFormScreen());
    expect(find.text(question), findsNothing);

    await choose(tester, 'دسته', 'اقساط');
    await tester.tap(find.text(question));
    await tester.pumpAndSettle();

    expect(find.text('وام بانک'), findsWidgets);
    expect(find.text('نیم سکه'), findsWidgets);
    expect(find.text('تسویه'), findsNothing);
  });

  testWidgets('choosing a loan links the expense to it', (tester) async {
    await debts();
    await open(tester, const TransactionFormScreen());
    await fill(tester, '100');
    await choose(tester, 'دسته', 'اقساط');
    await choose(tester, question, 'وام بانک');
    await save(tester);

    expect((await entries()).single.debtId, 1);
  });

  testWidgets('choosing an installment coin writes no transaction', (
    tester,
  ) async {
    await debts();
    await open(tester, const TransactionFormScreen());
    await fill(tester, '100');
    await choose(tester, 'دسته', 'اقساط');
    await choose(tester, question, 'نیم سکه');
    await save(tester);

    expect(await entries(), isEmpty);
    expect((await db.select(db.investmentPayments).get()).single.amount, 100);
    expect(
      find.text('در قسط نیم سکه ثبت شد؛ جزو هزینه نیست'),
      findsOneWidget,
    );
  });

  testWidgets('a refused payment keeps the form and says why', (tester) async {
    await debts();
    await open(tester, const TransactionFormScreen());
    await fill(tester, '2000');
    await choose(tester, 'دسته', 'اقساط');
    await choose(tester, question, 'وام بانک');
    await save(tester);

    expect(find.byType(TransactionFormScreen), findsOneWidget);
    expect(find.textContaining('اول کل مبلغ را اصلاح کن'), findsOneWidget);
    expect(await entries(), isEmpty);
  });

  testWidgets('changing the category or type forgets the debt', (tester) async {
    await debts();
    await open(tester, const TransactionFormScreen());
    await fill(tester, '100');
    await choose(tester, 'دسته', 'اقساط');
    await choose(tester, question, 'وام بانک');
    await tester.tap(find.text('درآمد'));
    await tester.pumpAndSettle();
    expect(find.text(question), findsNothing);

    await tester.tap(find.text('هزینه'));
    await tester.pumpAndSettle();
    await choose(tester, 'دسته', 'اقساط');
    await save(tester);

    expect((await entries()).single.debtId, isNull);
  });

  testWidgets('an old unlinked transaction is not asked', (tester) async {
    await debts();
    final account = await db
        .into(db.accounts)
        .insert(AccountsCompanion.insert(name: 'نقد', type: AccountType.cash));
    final category = (await db.select(db.categories).get()).firstWhere(
      (c) => c.name == 'اقساط',
    );
    await db.into(db.transactionEntries).insert(
      TransactionEntriesCompanion.insert(
        amount: 5,
        date: DateTime(2026, 1, 1),
        accountId: account,
        categoryId: Value(category.id),
        type: TransactionType.expense,
      ),
    );
    await open(tester, TransactionFormScreen(entry: (await entries()).single));

    expect(find.text(question), findsNothing);
  });

  testWidgets('a linked transaction shows its debt and locks its kind', (
    tester,
  ) async {
    await debts();
    await DebtRepository(db).pay(1, amount: 100, date: DateTime(2026, 2, 1));
    await open(tester, TransactionFormScreen(entry: (await entries()).single));

    expect(find.text('وام بانک'), findsWidgets);
    expect(
      tester
          .widget<SegmentedButton<TransactionType>>(
            find.byType(SegmentedButton<TransactionType>),
          )
          .onSelectionChanged,
      isNull,
    );
    await tester.tap(find.text('اقساط'));
    await tester.pumpAndSettle();
    expect(find.text('خوراک و کافه'), findsNothing);

    await fill(tester, '5000');
    await save(tester);
    expect(find.textContaining('اول کل مبلغ را اصلاح کن'), findsOneWidget);
    expect((await entries()).single.amount, 100);
  });

  testWidgets('the recurring installment notice shows and closes', (
    tester,
  ) async {
    await db
        .into(db.notices)
        .insert(NoticesCompanion.insert(key: installmentNotice));
    await pumpScreen(tester, const AppShell(), db: db);
    const text =
        'برای قسط «تراکنش تکراری» داری. حذفش کن تا دو بار ثبت نشود.';
    expect(find.text(text), findsOneWidget);

    await tester.tap(find.byTooltip('بستن'));
    await tester.pumpAndSettle();

    expect(find.text(text), findsNothing);
    expect(await db.select(db.notices).get(), isEmpty);
  });
}
