import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/widgets/help_button.dart';
import 'package:financial_management/features/backup/presentation/backup_screen.dart';
import 'package:financial_management/features/budget/presentation/budget_screen.dart';
import 'package:financial_management/features/categories/presentation/categories_screen.dart';
import 'package:financial_management/features/claims/presentation/claims_screen.dart';
import 'package:financial_management/features/debts/presentation/credit_purchase_form_screen.dart';
import 'package:financial_management/features/debts/presentation/credit_service_screen.dart';
import 'package:financial_management/features/debts/domain/debt_category.dart';
import 'package:financial_management/features/debts/presentation/debt_category_screen.dart';
import 'package:financial_management/features/debts/presentation/debts_screen.dart';
import 'package:financial_management/features/payments/presentation/payments_screen.dart';
import 'package:financial_management/features/gifts/presentation/gifts_screen.dart';
import 'package:financial_management/features/home/presentation/home_screen.dart';
import 'package:financial_management/features/import/presentation/import_screen.dart';
import 'package:financial_management/features/investments/presentation/investments_screen.dart';
import 'package:financial_management/features/outings/presentation/outing_form_screen.dart';
import 'package:financial_management/features/recurring/presentation/recurring_screen.dart';
import 'package:financial_management/features/reports/presentation/reports_screen.dart';
import 'package:financial_management/features/security/presentation/pin_setup_screen.dart';
import 'package:financial_management/features/telegram/presentation/telegram_screen.dart';
import 'package:financial_management/features/transactions/presentation/transaction_form_screen.dart';
import 'package:financial_management/features/transactions/presentation/transactions_screen.dart';
import 'package:financial_management/features/budget/presentation/goal_form_screen.dart';
import 'package:financial_management/features/debts/presentation/loan_form_screen.dart';
import 'package:financial_management/features/debts/presentation/purchase_debt_form_screen.dart';
import 'package:financial_management/features/gifts/presentation/gift_form_screen.dart';
import 'package:financial_management/features/investments/presentation/investment_form_screen.dart';
import 'package:financial_management/features/investments/presentation/sale_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'gifts_test.dart' show memory;
import 'ui_harness.dart';

const pages = <HelpTopic, Widget>{
  HelpTopic.home: HomeScreen(),
  HelpTopic.transactionForm: TransactionFormScreen(),
  HelpTopic.transactions: TransactionsScreen(),
  HelpTopic.reports: ReportsScreen(),
  HelpTopic.investments: InvestmentsScreen(),
  HelpTopic.debts: DebtsScreen(),
  HelpTopic.debtLoans: DebtCategoryScreen(DebtCategory.loans),
  HelpTopic.debtPurchases: DebtCategoryScreen(DebtCategory.purchases),
  HelpTopic.debtServices: DebtCategoryScreen(DebtCategory.services),
  HelpTopic.creditService: CreditServiceScreen(1),
  HelpTopic.creditPurchase: CreditPurchaseFormScreen(1),
  HelpTopic.payments: PaymentsScreen(),
  HelpTopic.claims: ClaimsScreen(),
  HelpTopic.outing: OutingFormScreen(),
  HelpTopic.budget: BudgetScreen(),
  HelpTopic.gifts: GiftsScreen(),
  HelpTopic.categories: CategoriesScreen(),
  HelpTopic.recurring: RecurringScreen(),
  HelpTopic.backup: BackupScreen(),
  HelpTopic.import: ImportScreen(),
  HelpTopic.telegram: TelegramScreen(),
  HelpTopic.security: PinSetupScreen(),
  HelpTopic.goalForm: GoalFormScreen(),
  HelpTopic.loanForm: LoanFormScreen(),
  HelpTopic.purchaseForm: PurchaseDebtFormScreen(),
  HelpTopic.giftForm: GiftFormScreen(),
  HelpTopic.investmentForm: InvestmentFormScreen(),
  HelpTopic.sale: SaleFormScreen(),
};

void main() {
  late AppDatabase db;
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    db = memory();
  });
  tearDown(() => db.close());

  test('every help text has a page', () {
    expect(pages.keys.toSet(), HelpTopic.values.toSet());
  });

  for (final MapEntry(key: topic, value: page) in pages.entries) {
    testWidgets('${topic.name} explains itself on a small phone', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        page,
        db: db,
        size: const Size(360, 640),
        textScale: 1.3,
      );

      await tester.tap(find.byTooltip('راهنمای این صفحه'));
      await tester.pumpAndSettle();

      final sheet = find.byType(BottomSheet);
      for (final text in [topic.title, topic.points.first]) {
        expect(
          find.descendant(of: sheet, matching: find.text(text)),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull);
    });
  }
}
