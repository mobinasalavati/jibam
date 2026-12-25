import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/accounts/presentation/account_form_screen.dart';
import 'package:financial_management/features/accounts/presentation/accounts_screen.dart';
import 'package:financial_management/features/categories/presentation/categories_screen.dart';
import 'package:financial_management/features/categories/presentation/category_form_screen.dart';
import 'package:financial_management/features/home/presentation/home_screen.dart';
import 'package:financial_management/features/recurring/presentation/recurring_form_screen.dart';
import 'package:financial_management/features/recurring/presentation/recurring_screen.dart';
import 'package:financial_management/features/reports/presentation/reports_screen.dart';
import 'package:financial_management/features/security/presentation/pin_setup_screen.dart';
import 'package:financial_management/features/settings/presentation/settings_screen.dart';
import 'package:financial_management/features/transactions/presentation/transaction_form_screen.dart';
import 'package:financial_management/features/transactions/presentation/transactions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

void main() {
  final screens = <String, Widget>{
    'home': const HomeScreen(),
    'transactions': const TransactionsScreen(),
    'reports': const ReportsScreen(),
    'settings': const SettingsScreen(),
    'accounts': const AccountsScreen(),
    'categories': const CategoriesScreen(),
    'recurring': const RecurringScreen(),
    'pin setup': const PinSetupScreen(),
    'transaction form': const TransactionFormScreen(),
    'account form': const AccountFormScreen(),
    'category form': const CategoryFormScreen(kind: CategoryKind.expense),
    'recurring form': const RecurringFormScreen(),
  };
  // Amounts near the largest a household would enter.
  final huge = [
    entry(1, 987654321000, TransactionType.expense, categoryId: 1),
    entry(2, 999999999999, TransactionType.income, categoryId: 5),
  ];

  for (final MapEntry(:key, :value) in screens.entries) {
    testWidgets('$key fits a small phone with long amounts and large text', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        value,
        size: const Size(320, 568),
        textScale: 1.3,
        entries: huge,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('home shows the balance, month totals and recent entries', (
    tester,
  ) async {
    await pumpScreen(tester, const HomeScreen());
    expect(find.text('موجودی کل'), findsOneWidget);
    // 42,000,000 opening + 18,000,000 - 250,000 - 840,000.
    expect(find.text('58,910,000'), findsOneWidget);
    expect(find.text('خوراکی'), findsOneWidget);
    expect(find.text('تراکنش جدید'), findsOneWidget);
  });

  testWidgets('transactions are grouped by day', (tester) async {
    await pumpScreen(tester, const TransactionsScreen());
    expect(find.text('امروز'), findsOneWidget);
    expect(find.text('دیروز'), findsOneWidget);
    expect(find.text('-250,000'), findsOneWidget);
    expect(find.text('+18,000,000'), findsOneWidget);
  });

  testWidgets('a new transaction button opens the form', (tester) async {
    await pumpScreen(tester, const TransactionsScreen());
    await tester.tap(find.text('تراکنش جدید'));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionFormScreen), findsOneWidget);
  });

  testWidgets('saving an empty transaction form shows every error', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const TransactionFormScreen(),
      size: const Size(320, 420),
    );
    await tester.ensureVisible(find.text('ذخیره'));
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();
    expect(find.text('مبلغ را وارد کنید'), findsOneWidget);
    expect(find.text('حساب را انتخاب کنید'), findsOneWidget);
    expect(find.text('دسته را انتخاب کنید'), findsOneWidget);
  });
}
