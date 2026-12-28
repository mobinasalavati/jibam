import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/recurring/presentation/recurring_screen.dart';
import 'package:financial_management/features/transactions/presentation/transaction_form_screen.dart';
import 'package:financial_management/features/transactions/presentation/transactions_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

void main() {
  double top(WidgetTester tester, Finder finder) =>
      tester.getTopLeft(finder).dy;

  testWidgets('a row leads with what was bought, the category under it', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const TransactionsScreen(),
      entries: [
        entry(1, 1000, TransactionType.expense, categoryId: 1, note: 'نان'),
      ],
    );
    expect(
      top(tester, find.text('نان')),
      lessThan(top(tester, find.text('خوراکی'))),
    );
  });

  testWidgets('a row without a note names its category once', (tester) async {
    await pumpScreen(
      tester,
      const TransactionsScreen(),
      entries: [entry(1, 1000, TransactionType.expense, categoryId: 1)],
    );
    expect(find.text('خوراکی'), findsOneWidget);
  });

  testWidgets('a recurring row leads with its note too', (tester) async {
    await pumpScreen(
      tester,
      const RecurringScreen(),
      recurring: [
        RecurringTransaction(
          id: 1,
          amount: 1000,
          accountId: 1,
          categoryId: 1,
          note: 'اشتراک',
          type: TransactionType.expense,
          frequency: RecurrenceFrequency.monthly,
          startDate: DateTime(2026, 1, 1),
          lastGeneratedDate: DateTime(2026, 1, 1),
          startIsDue: false,
        ),
      ],
    );
    expect(
      top(tester, find.text('اشتراک')),
      lessThan(top(tester, find.text('خوراکی'))),
    );
  });

  testWidgets('the form asks what was bought right under the amount', (
    tester,
  ) async {
    await pumpScreen(tester, const TransactionFormScreen());
    final note = find.text('چه خریدی؟ (اختیاری)');
    expect(top(tester, find.text('مبلغ')), lessThan(top(tester, note)));
    expect(top(tester, note), lessThan(top(tester, find.text('دسته'))));

    await tester.tap(find.text('درآمد'));
    await tester.pumpAndSettle();
    expect(find.text('بابت چه؟ (اختیاری)'), findsOneWidget);
  });
}
