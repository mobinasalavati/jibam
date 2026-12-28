import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/gifts/presentation/gift_form_screen.dart';
import 'package:financial_management/features/gifts/presentation/gifts_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

AppDatabase memory() => AppDatabase(
  DatabaseConnection(
    NativeDatabase.memory(),
    closeStreamsSynchronously: true,
  ),
);

void main() {
  testWidgets('gifts are listed under their people', (tester) async {
    Gift gift(int id, String person, String what, {int? amount}) => Gift(
      id: id,
      person: person,
      title: what,
      source: GiftSource.earlier,
      amount: amount,
      name: '',
    );
    await pumpScreen(
      tester,
      const GiftsScreen(),
      gifts: [
        gift(1, 'مریم', 'روسری', amount: 800000),
        gift(2, 'علی', 'عطر'),
        gift(3, 'مریم', 'کتاب'),
      ],
      size: const Size(360, 1600),
    );

    expect(find.text('مریم'), findsOneWidget);
    expect(find.text('علی'), findsOneWidget);
    expect(find.textContaining('800,000'), findsOneWidget);
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('کتاب'), greaterThan(top('مریم')));
  });

  testWidgets('an earlier gift is saved with a name and a thing', (
    tester,
  ) async {
    final db = memory();
    addTearDown(db.close);
    await pumpScreen(
      tester,
      const GiftFormScreen(),
      db: db,
      size: const Size(360, 1600),
    );

    await tester.tap(find.text('از قبل بوده'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'علی');
    await tester.enterText(find.byType(TextFormField).at(1), 'عطر');
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    final gift = (await db.select(db.gifts).get()).single;
    expect((gift.person, gift.title, gift.source), (
      'علی',
      'عطر',
      GiftSource.earlier,
    ));
    expect(await db.select(db.transactionEntries).get(), isEmpty);
  });

  testWidgets('a coin is given from the investments', (tester) async {
    final db = memory();
    addTearDown(db.close);
    await db
        .into(db.investments)
        .insert(
          InvestmentsCompanion.insert(
            amount: 1000,
            date: DateTime(2026, 10, 1),
            kind: InvestmentKind.coin,
            coinType: const Value(CoinType.quarter),
            quantity: const Value(1),
          ),
        );
    await pumpScreen(
      tester,
      const GiftFormScreen(),
      db: db,
      investments: await db.select(db.investments).get(),
      size: const Size(360, 1600),
    );

    await tester.tap(find.text('از سرمایه'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'مریم');
    await tester.tap(find.text('ربع سکه'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    final gift = (await db.select(db.gifts).get()).single;
    expect((gift.title, gift.quantity, gift.kind), (
      'ربع سکه',
      1,
      InvestmentKind.coin,
    ));
  });
}
