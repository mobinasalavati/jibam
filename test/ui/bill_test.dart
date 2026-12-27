import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/claims/presentation/bill_form_screen.dart';
import 'package:financial_management/features/claims/presentation/claims_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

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

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> show(WidgetTester tester) async {
    await pumpScreen(tester, const Scaffold(), db: db);
    Navigator.of(
      tester.element(find.byType(Scaffold)),
    ).push(MaterialPageRoute(builder: (_) => const BillFormScreen()));
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> type(
    WidgetTester tester,
    String label,
    String text, [
    int index = 0,
  ]) async {
    await tester.ensureVisible(field(label).at(index));
    await tester.pumpAndSettle();
    await tester.enterText(field(label).at(index), text);
    await tester.pumpAndSettle();
  }

  String shown(WidgetTester tester, String label, [int index = 0]) => tester
      .widget<EditableText>(
        find.descendant(
          of: field(label).at(index),
          matching: find.byType(EditableText),
        ),
      )
      .controller
      .text;

  Future<void> addFriend(WidgetTester tester, String name) async {
    await tap(tester, find.text('افزودن دوست'));
    final index = tester.widgetList(field('اسم دوست')).length - 1;
    await type(tester, 'اسم دوست', name, index);
  }

  Future<void> pickCategory(WidgetTester tester) async {
    await tap(tester, find.text('دسته'));
    await tap(tester, find.text('خوراکی').last);
  }

  Future<void> save(WidgetTester tester) => tap(tester, find.text('ذخیره'));

  Future<void> expectNothingSaved(WidgetTester tester) async {
    expect(find.byType(BillFormScreen), findsOneWidget);
    expect(await db.select(db.claims).get(), isEmpty);
    expect(await db.select(db.transactionEntries).get(), isEmpty);
  }

  testWidgets('shares follow the total until typed over', (tester) async {
    await show(tester);
    await addFriend(tester, 'علی');
    await addFriend(tester, 'رضا');
    await type(tester, 'مبلغ کل', '900000');

    expect(shown(tester, 'سهم او', 0), '300,000');
    expect(shown(tester, 'سهم او', 1), '300,000');
    expect(find.text('سهم من: 300,000 تومان'), findsOneWidget);

    await type(tester, 'سهم او', '500000', 0);
    await type(tester, 'مبلغ کل', '1100000');

    expect(shown(tester, 'سهم او', 0), '500,000');
    expect(shown(tester, 'سهم او', 1), '300,000');
    expect(find.text('سهم من: 300,000 تومان'), findsOneWidget);
  });

  testWidgets('saving my bill writes my share and the claims', (tester) async {
    await show(tester);
    await type(tester, 'مبلغ کل', '900000');
    await type(tester, 'چه خریدی؟ (اختیاری)', 'شام');
    await pickCategory(tester);
    await addFriend(tester, 'علی');
    await addFriend(tester, 'رضا');
    await save(tester);

    expect(find.byType(BillFormScreen), findsNothing);
    final entry = (await db.select(db.transactionEntries).get()).single;
    expect((entry.amount, entry.categoryId, entry.note), (300000, 1, 'شام'));
    final claims = await db.select(db.claims).get();
    expect(claims.map((c) => (c.person, c.amount, c.direction)), [
      ('علی', 300000, ClaimDirection.theyOwe),
      ('رضا', 300000, ClaimDirection.theyOwe),
    ]);
  });

  testWidgets('a friend paid: expense and my debt', (tester) async {
    await show(tester);
    await tap(tester, find.text('دوستم کشید'));
    await type(tester, 'اسم دوست', 'رضا');
    await type(tester, 'سهم من', '120000');
    await type(tester, 'چه خریدی؟ (اختیاری)', 'ناهار');
    await pickCategory(tester);
    await save(tester);

    expect((await db.select(db.transactionEntries).get()).single.amount, 120000);
    final claim = (await db.select(db.claims).get()).single;
    expect((claim.person, claim.amount, claim.direction), (
      'رضا',
      120000,
      ClaimDirection.iOwe,
    ));
  });

  testWidgets('shares above the total keep the form', (tester) async {
    await show(tester);
    await type(tester, 'مبلغ کل', '100000');
    await pickCategory(tester);
    await addFriend(tester, 'علی');
    await type(tester, 'سهم او', '150000');
    await save(tester);

    expect(find.text('سهم دیگران از مبلغ کل بیشتر است.'), findsOneWidget);
    await expectNothingSaved(tester);
  });

  testWidgets('no friend or no name keeps the form', (tester) async {
    await show(tester);
    await type(tester, 'مبلغ کل', '100000');
    await pickCategory(tester);
    await save(tester);
    expect(find.text('دست‌کم یک دوست اضافه کن.'), findsOneWidget);
    await expectNothingSaved(tester);

    // The message covers the save button until it goes.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await addFriend(tester, ' ');
    await save(tester);
    expect(find.text('اسم را بنویسید'), findsOneWidget);
    await expectNothingSaved(tester);
  });

  testWidgets('a minus share or a zero total keeps the form', (tester) async {
    await show(tester);
    await type(tester, 'مبلغ کل', '0');
    await pickCategory(tester);
    await addFriend(tester, 'علی');
    await type(tester, 'سهم او', '-500');
    await save(tester);

    expect(find.text('مبلغ باید بزرگتر از صفر باشد'), findsOneWidget);
    expect(find.text('سهم نمی‌تواند منفی باشد'), findsOneWidget);
    await expectNothingSaved(tester);
  });

  testWidgets('a lone minus is not a share of zero', (tester) async {
    await show(tester);
    await type(tester, 'مبلغ کل', '900000');
    await pickCategory(tester);
    await addFriend(tester, 'علی');
    await type(tester, 'سهم او', '-');
    await save(tester);

    expect(find.text('عدد معتبر وارد کنید'), findsOneWidget);
    await expectNothingSaved(tester);
  });

  testWidgets('an emptied share is not refilled while being typed in', (
    tester,
  ) async {
    await show(tester);
    await type(tester, 'مبلغ کل', '900000');
    await addFriend(tester, 'علی');
    await type(tester, 'سهم او', '100000');
    await type(tester, 'سهم او', '');

    expect(shown(tester, 'سهم او'), '');

    await tap(tester, field('مبلغ کل'));
    expect(shown(tester, 'سهم او'), '450,000');
  });

  testWidgets('the page button opens the form', (tester) async {
    await pumpScreen(tester, const ClaimsScreen(), db: db);
    await tap(tester, find.text('دنگی'));

    expect(find.byType(BillFormScreen), findsOneWidget);
  });
}
