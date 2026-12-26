import 'package:financial_management/features/transactions/presentation/providers/transactions_provider.dart';
import 'package:financial_management/features/transactions/presentation/transaction_form_screen.dart';
import 'package:financial_management/features/transactions/presentation/transactions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';

import 'ui_harness.dart';

void main() {
  testWidgets('the date field opens a Jalali calendar', (tester) async {
    await pumpScreen(tester, const TransactionFormScreen());
    await tester.tap(find.text('تاریخ'));
    await tester.pumpAndSettle();

    final month = Jalali.fromDateTime(DateTime.now()).formatter.mN;
    expect(find.textContaining(month), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the date range filter can be set and cleared', (tester) async {
    await pumpScreen(tester, const TransactionsScreen());
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TransactionsScreen)),
    );
    final today = DateUtils.dateOnly(DateTime.now());

    await tester.tap(find.text('از تاریخ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تأیید'));
    await tester.pumpAndSettle();
    expect(container.read(transactionFilterProvider).from, today);

    await tester.tap(find.text('تا تاریخ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تأیید'));
    await tester.pumpAndSettle();
    expect(
      container.read(transactionFilterProvider).before,
      DateTime(today.year, today.month, today.day + 1),
    );

    await tester.tap(find.byTooltip('حذف بازه‌ی تاریخ'));
    await tester.pumpAndSettle();
    expect(container.read(transactionFilterProvider).from, isNull);
    expect(container.read(transactionFilterProvider).before, isNull);
  });
}
