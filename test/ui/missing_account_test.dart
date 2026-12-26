import 'package:financial_management/features/accounts/presentation/account_form_screen.dart';
import 'package:financial_management/features/recurring/presentation/recurring_form_screen.dart';
import 'package:financial_management/features/transactions/presentation/transaction_form_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

void main() {
  final add = find.text('افزودن حساب');

  testWidgets('a new transaction with no account offers to add one', (
    tester,
  ) async {
    await pumpScreen(tester, const TransactionFormScreen(), accountList: []);

    await tester.tap(add);
    await tester.pumpAndSettle();

    expect(find.byType(AccountFormScreen), findsOneWidget);
  });

  testWidgets('a recurring rule with no account offers to add one', (
    tester,
  ) async {
    await pumpScreen(tester, const RecurringFormScreen(), accountList: []);

    expect(add, findsOneWidget);
  });

  testWidgets('a transfer with one account offers to add the second', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const TransactionFormScreen(),
      accountList: [accounts.first],
    );
    expect(add, findsNothing);

    await tester.tap(find.text('انتقال'));
    await tester.pumpAndSettle();

    expect(add, findsOneWidget);
  });
}
