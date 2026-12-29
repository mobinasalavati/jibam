import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/database_provider.dart';
import 'package:financial_management/core/theme/app_palette.dart';
import 'package:financial_management/core/theme/app_theme.dart';
import 'package:financial_management/core/time/now_provider.dart';
import 'package:financial_management/features/accounts/presentation/providers/accounts_provider.dart';
import 'package:financial_management/features/budget/presentation/providers/budget_provider.dart';
import 'package:financial_management/features/categories/presentation/providers/categories_provider.dart';
import 'package:financial_management/features/claims/presentation/providers/claims_provider.dart';
import 'package:financial_management/features/debts/presentation/providers/debts_provider.dart';
import 'package:financial_management/features/gifts/presentation/providers/gifts_provider.dart';
import 'package:financial_management/features/home/presentation/providers/hide_amounts_provider.dart';
import 'package:financial_management/features/investments/presentation/providers/investments_provider.dart';
import 'package:financial_management/features/outings/presentation/providers/outings_provider.dart';
import 'package:financial_management/features/recurring/presentation/providers/recurring_provider.dart';
import 'package:financial_management/features/security/presentation/providers/security_provider.dart';
import 'package:financial_management/features/shell/notices.dart';
import 'package:financial_management/features/transactions/presentation/providers/transactions_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const accounts = [
  Account(id: 1, name: 'کیف پول', type: AccountType.cash, openingBalance: 0),
  Account(
    id: 2,
    name: 'حساب پس‌انداز بلندمدت خانوادگی بانک ملی',
    type: AccountType.bank,
    openingBalance: 42000000,
  ),
];

Category _category(int id, String name, String icon, CategoryKind kind) =>
    Category(id: id, name: name, icon: icon, kind: kind, isDefault: false);

final categories = [
  _category(1, 'خوراکی', 'food', CategoryKind.expense),
  _category(2, 'مسکن', 'housing', CategoryKind.expense),
  _category(3, 'حمل‌ونقل', 'transport', CategoryKind.expense),
  _category(4, 'متفرقه', 'other', CategoryKind.expense),
  _category(5, 'حقوق', 'salary', CategoryKind.income),
];

TransactionEntry entry(
  int id,
  int amount,
  TransactionType type, {
  int? categoryId,
  int daysAgo = 0,
  String note = '',
  int? toAccountId,
}) {
  final now = DateTime.now();
  return TransactionEntry(
    id: id,
    amount: amount,
    date: DateTime(now.year, now.month, now.day - daysAgo, 0, 0, 100 - id),
    accountId: 1,
    categoryId: categoryId,
    note: note,
    type: type,
    toAccountId: toAccountId,
  );
}

/// Newest first, as the repository returns them.
final sampleEntries = [
  entry(1, 250000, TransactionType.expense, categoryId: 1, note: 'کافه'),
  entry(2, 18000000, TransactionType.income, categoryId: 5, daysAgo: 1),
  entry(3, 840000, TransactionType.expense, categoryId: 4, daysAgo: 1),
  entry(4, 500000, TransactionType.transfer, toAccountId: 2, daysAgo: 3),
];

/// Pumps [screen] as the app would show it, fed by fixed data.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  Size size = const Size(360, 760),
  double textScale = 1,
  AppPalette palette = AppPalette.blue,
  List<TransactionEntry>? entries,
  List<Account> accountList = accounts,
  List<Budget> budgets = const [],
  List<Goal> goals = const [],
  List<RecurringTransaction> recurring = const [],
  List<Investment> investments = const [],
  List<InvestmentSale> sales = const [],
  List<Debt> debts = const [],
  List<CreditService>? creditServices,
  List<InvestmentPayment> investmentPayments = const [],
  // In place of [investmentPayments].
  Stream<List<InvestmentPayment>>? investmentPaymentsStream,
  List<InvestmentTopUp>? topUps,
  List<Gift>? gifts,
  // Read from [db] when it is given without them.
  Map<String, ItemPrice>? prices,
  int? manualSaving,
  // Claims and outings come from [db] when it is given without fixed rows.
  List<Claim>? claims,
  List<ClaimPayment>? claimPayments,
  List<Outing>? outings,
  List<OutingPerson>? outingPeople,
  List<OutingCost>? outingCosts,
  List<OutingShare>? outingShares,
  DateTime? now,
  AppDatabase? db,
  bool hidden = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final data = entries ?? sampleEntries;

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (db != null)
          databaseProviderOverride(db)
        else
          noticesProvider.overrideWith((ref) => Stream.value(const {})),
        accountsProvider.overrideWith((ref) => Stream.value(accountList)),
        allCategoriesProvider.overrideWith((ref) => Stream.value(categories)),
        expenseCategoriesProvider.overrideWith(
          (ref) => Stream.value([
            for (final c in categories)
              if (c.kind == CategoryKind.expense) c,
          ]),
        ),
        incomeCategoriesProvider.overrideWith(
          (ref) => Stream.value([categories.last]),
        ),
        allTransactionsProvider.overrideWith((ref) => Stream.value(data)),
        filteredTransactionsProvider.overrideWith((ref) => Stream.value(data)),
        recurringTransactionsProvider.overrideWith((ref) => Stream.value(recurring)),
        if (db == null) recurringDuesProvider.overrideWith((ref) => Stream.value(const [])),
        investmentsProvider.overrideWith((ref) => Stream.value(investments)),
        investmentSalesProvider.overrideWith((ref) => Stream.value(sales)),
        if (db == null || topUps != null)
          investmentTopUpsProvider.overrideWith(
            (ref) => Stream.value(topUps ?? const []),
          ),
        if (db == null || gifts != null)
          giftsProvider.overrideWith((ref) => Stream.value(gifts ?? const [])),
        if (db == null || prices != null)
          pricesProvider.overrideWith(
            (ref) => Stream.value(prices ?? const {}),
          ),
        if (db == null || manualSaving != null)
          manualSavingProvider.overrideWith(
            (ref) => Stream.value(manualSaving),
          ),
        debtsProvider.overrideWith((ref) => Stream.value(debts)),
        if (db == null || creditServices != null)
          creditServicesProvider.overrideWith(
            (ref) => Stream.value(creditServices ?? const []),
          ),
        investmentPaymentsProvider.overrideWith(
          (ref) => investmentPaymentsStream ?? Stream.value(investmentPayments),
        ),
        if (db == null || claims != null)
          claimsProvider.overrideWith((ref) => Stream.value(claims ?? const [])),
        if (db == null || claimPayments != null)
          claimPaymentsProvider.overrideWith(
            (ref) => Stream.value(claimPayments ?? const []),
          ),
        if (db == null || outings != null)
          outingsProvider.overrideWith(
            (ref) => Stream.value(outings ?? const []),
          ),
        if (db == null || outingPeople != null)
          outingPeopleProvider.overrideWith(
            (ref) => Stream.value(outingPeople ?? const []),
          ),
        if (db == null || outingCosts != null)
          outingCostsProvider.overrideWith(
            (ref) => Stream.value(outingCosts ?? const []),
          ),
        if (db == null || outingShares != null)
          outingSharesProvider.overrideWith(
            (ref) => Stream.value(outingShares ?? const []),
          ),
        budgetsProvider.overrideWith((ref) => Stream.value(budgets)),
        goalsProvider.overrideWith((ref) => Stream.value(goals)),
        if (hidden) hideAmountsProvider.overrideWith(_Hidden.new),
        if (now != null) nowProvider.overrideWith((ref) => now),
        securityEnabledProvider.overrideWith((ref) async => false),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme('Vazirmatn', palette),
        locale: const Locale('fa'),
        supportedLocales: const [Locale('fa')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _Hidden extends HideAmounts {
  @override
  bool build() => true;
}
