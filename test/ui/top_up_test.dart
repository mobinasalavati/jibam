import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/investments/presentation/investment_form_screen.dart';
import 'package:financial_management/features/investments/presentation/investments_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

void main() {
  testWidgets('more money is added to a bought piece', (tester) async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await db
        .into(db.investments)
        .insert(
          InvestmentsCompanion.insert(
            amount: 900000,
            date: DateTime(2026, 10, 1),
            kind: InvestmentKind.goldMelted,
            quantity: const Value(3000),
            note: const Value('دستبند'),
          ),
        );
    final bracelet = (await db.select(db.investments).get()).single;

    await pumpScreen(
      tester,
      InvestmentFormScreen(purchase: bracelet),
      db: db,
      investments: [bracelet],
      size: const Size(360, 1600),
    );
    await tester.tap(find.text('پول بیشتری دادم'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '150000');
    await tester.enterText(find.byType(TextFormField).at(1), '0.5');
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    final added = (await db.select(db.investmentTopUps).get()).single;
    expect((added.investmentId, added.amount, added.quantity), (1, 150000, 500));
    // Back on the purchase, where it is listed.
    expect(find.text('پول اضافه'), findsOneWidget);
  });

  testWidgets('the added money is listed under its purchase', (tester) async {
    final piece = Investment(
      id: 1,
      amount: 900000,
      date: DateTime(2026, 10, 1),
      kind: InvestmentKind.goldMelted,
      name: '',
      quantity: 3000,
      note: 'دستبند',
    );
    await pumpScreen(
      tester,
      const InvestmentsScreen(),
      investments: [piece],
      topUps: [
        InvestmentTopUp(
          id: 1,
          investmentId: 1,
          amount: 150000,
          date: DateTime(2026, 11, 1),
        ),
      ],
      size: const Size(360, 1600),
    );

    expect(find.text('پول اضافه'), findsOneWidget);
    expect(find.textContaining('1,050,000'), findsWidgets);
    expect(
      tester.getTopLeft(find.text('پول اضافه')).dy,
      greaterThan(tester.getTopLeft(find.text('دستبند').first).dy),
    );
  });
}
