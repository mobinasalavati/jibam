import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/gifts/presentation/gift_form_screen.dart';
import 'package:financial_management/features/reports/presentation/reports_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

Gift _gift(
  int id,
  String person,
  String what, {
  GiftSource source = GiftSource.earlier,
  DateTime? date,
  int? amount,
  String occasion = '',
}) => Gift(
  id: id,
  person: person,
  title: what,
  source: source,
  date: date,
  amount: amount,
  name: '',
  occasion: occasion,
  toInvestments: false,
);

void main() {
  Future<void> open(
    WidgetTester tester,
    List<Gift> gifts, {
    List<TransactionEntry>? entries,
  }) => pumpScreen(
    tester,
    const ReportsScreen(),
    gifts: gifts,
    entries: entries,
    size: const Size(360, 3000),
  );

  testWidgets('the gifts of the period, given and received apart', (
    tester,
  ) async {
    final now = DateTime.now();
    await open(
      tester,
      [
        _gift(1, 'مریم', 'عطر', date: now, amount: 777000, occasion: 'تولد'),
        _gift(2, 'علی', 'کتاب', date: now, source: GiftSource.received),
        _gift(3, 'رضا', 'قدیمی', date: DateTime(2020)),
        _gift(4, 'سارا', 'بی‌تاریخ'),
      ],
      entries: [entry(1, 1000, TransactionType.expense, categoryId: 1)],
    );

    expect(find.text('هدیه‌ها'), findsOneWidget);
    expect(find.text('دادم'), findsOneWidget);
    expect(find.text('گرفتم'), findsOneWidget);
    expect(find.text('مریم · عطر · تولد'), findsOneWidget);
    expect(find.text('علی · کتاب'), findsOneWidget);
    expect(find.textContaining('تولد'), findsOneWidget);
    expect(find.textContaining('777,000'), findsOneWidget);
    expect(find.textContaining('قدیمی'), findsNothing);
    expect(find.textContaining('بی‌تاریخ'), findsNothing);
    // Told only: the expense of the period stays what was spent.
    expect(find.textContaining('778,000'), findsNothing);

    await tester.tap(find.text('مریم · عطر · تولد'));
    await tester.pumpAndSettle();
    expect(find.byType(GiftFormScreen), findsOneWidget);
  });

  testWidgets('shown in a period with no transactions', (tester) async {
    await open(tester, [
      _gift(1, 'مریم', 'عطر', date: DateTime.now()),
    ], entries: const []);

    expect(find.text('مریم · عطر'), findsOneWidget);
    expect(find.text('گرفتم'), findsNothing);
  });

  testWidgets('absent in a period with no gifts', (tester) async {
    await open(tester, [_gift(1, 'مریم', 'عطر', date: DateTime(2020))]);

    expect(find.text('هدیه‌ها'), findsNothing);
  });
}
