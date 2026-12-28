import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/gifts/presentation/gift_form_screen.dart';
import 'package:financial_management/features/gifts/presentation/gifts_screen.dart';
import 'package:financial_management/features/investments/presentation/investment_form_screen.dart';
import 'package:financial_management/features/investments/presentation/investments_screen.dart';
import 'package:financial_management/features/accounts/data/account_repository.dart';
import 'package:financial_management/core/utils/date_format.dart';
import 'package:financial_management/features/gifts/data/gift_repository.dart';
import 'package:financial_management/features/investments/domain/holdings.dart';
import 'package:financial_management/features/transactions/data/transaction_repository.dart';
import 'package:financial_management/features/transactions/presentation/entry_tile.dart';
import 'package:financial_management/features/transactions/presentation/transaction_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_management/features/investments/presentation/investment_tile.dart';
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
      occasion: '',
      toInvestments: false,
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
    expect(top('↑ کتاب'), greaterThan(top('مریم')));
  });

  Gift listed(
    int id,
    String person,
    String what, {
    GiftSource source = GiftSource.earlier,
    int? amount,
  }) => Gift(
    id: id,
    person: person,
    title: what,
    source: source,
    amount: amount,
    name: '',
    occasion: '',
    toInvestments: false,
  );

  Future<void> choose(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  testWidgets('a person has both directions, chosen by the chips', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const GiftsScreen(),
      gifts: [
        listed(1, 'يكتا', 'روسری'),
        listed(2, 'یکتا', 'کتاب', source: GiftSource.received),
        listed(3, 'علی', 'عطر'),
      ],
      size: const Size(360, 1600),
    );
    expect(find.text('↑ روسری'), findsOneWidget);
    expect(find.text('↓ کتاب'), findsOneWidget);
    // One heading for the two spellings.
    expect(find.text('یکتا'), findsOneWidget);
    expect(find.text('يكتا'), findsNothing);

    await choose(tester, 'گرفتم');
    expect(find.text('↓ کتاب'), findsOneWidget);
    expect(find.text('↑ روسری'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'همه'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'علي');
    await tester.pumpAndSettle();
    expect(find.text('↑ عطر'), findsOneWidget);
    expect(find.text('↓ کتاب'), findsNothing);

    await tester.enterText(find.byType(TextField), 'کسی');
    await tester.pumpAndSettle();
    expect(find.text('هدیه‌ای پیدا نشد.'), findsOneWidget);
  });

  testWidgets('deleting the only gift of the chosen year shows the rest', (
    tester,
  ) async {
    final db = memory();
    addTearDown(db.close);
    final repository = GiftRepository(db);
    for (final (what, date) in [
      ('عطر', DateTime(2024, 10, 1)),
      ('کتاب', DateTime(2026, 10, 1)),
    ]) {
      await repository.save(
        GiftsCompanion.insert(
          person: 'مریم',
          title: what,
          source: GiftSource.earlier,
          date: Value(date),
        ),
      );
    }
    await pumpScreen(
      tester,
      const GiftsScreen(),
      db: db,
      size: const Size(360, 1600),
    );

    await choose(tester, 'سال');
    await choose(tester, '1403');
    expect(find.textContaining('کتاب'), findsNothing);
    await choose(tester, 'ماه');
    await choose(tester, 'مهر');
    expect(find.textContaining('عطر'), findsOneWidget);

    final old = (await db.select(db.gifts).get()).firstWhere(
      (g) => g.title == 'عطر',
    );
    await repository.delete(old.id);
    await tester.pumpAndSettle();
    expect(find.textContaining('کتاب'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('long names fit a small screen, amounts hidden', (tester) async {
    await pumpScreen(
      tester,
      const GiftsScreen(),
      gifts: [
        listed(
          1,
          'خانم ابراهیمی‌نژاد همسایه‌ی طبقه‌ی سوم ساختمان قدیمی',
          'سرویس کامل چینی گل‌سرخی دوازده‌نفره با قاشق و چنگال',
          amount: 123456789,
        ),
      ],
      size: const Size(360, 1600),
      textScale: 1.3,
      hidden: true,
    );

    expect(find.textContaining('123,456,789'), findsNothing);
    expect(find.textContaining('••••••'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a bought thing is picked from the expenses', (tester) async {
    final db = memory();
    addTearDown(db.close);
    final account = await AccountRepository(db).mainAccountId();
    final transactions = TransactionRepository(db);
    await transactions.add(
      amount: 640000,
      date: DateTime(2026, 10, 3),
      accountId: account,
      note: 'عطر گرفتم',
      type: TransactionType.expense,
    );
    await transactions.add(
      amount: 999,
      date: DateTime(2026, 10, 4),
      accountId: account,
      note: 'حقوق',
      type: TransactionType.income,
    );
    await pumpScreen(
      tester,
      const GiftFormScreen(),
      db: db,
      entries: await transactions.getAll(),
      size: const Size(360, 1600),
    );

    expect(find.text('از قبل بوده'), findsNothing);
    expect(find.text('تازه خریدم'), findsNothing);
    await tester.enterText(find.byType(TextFormField).at(0), 'مریم');
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();
    expect(find.text('خریدش را انتخاب کن'), findsOneWidget);

    await tester.tap(find.text('کدام خرید؟'));
    await tester.pumpAndSettle();
    expect(find.text('حقوق'), findsNothing);
    await tester.tap(find.text('عطر گرفتم'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    final gift = (await db.select(db.gifts).get()).single;
    expect((gift.title, gift.amount, gift.source), (
      'عطر گرفتم',
      640000,
      GiftSource.picked,
    ));
    final expenses = await transactions.getAll();
    expect(expenses, hasLength(2));
    expect(expenses.singleWhere((e) => e.giftId == gift.id).amount, 640000);
  });

  testWidgets('a picked expense still opens as my own', (tester) async {
    const gift = Gift(
      id: 1,
      person: 'مریم',
      title: 'عطر',
      source: GiftSource.picked,
      name: '',
      occasion: '',
      toInvestments: false,
    );
    final expense = entry(
      1,
      640000,
      TransactionType.expense,
      categoryId: 1,
      note: 'عطر گرفتم',
    ).copyWith(giftId: const Value(1));
    await pumpScreen(
      tester,
      Scaffold(
        body: EntryTile(entry: expense, categories: const {}),
      ),
      gifts: [gift],
    );

    await tester.tap(find.text('عطر گرفتم'));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionFormScreen), findsOneWidget);
  });

  testWidgets('an earlier gift can still be edited', (tester) async {
    final db = memory();
    addTearDown(db.close);
    await GiftRepository(db).save(
      GiftsCompanion.insert(
        person: 'علی',
        title: 'عطر',
        source: GiftSource.earlier,
      ),
    );
    await pumpScreen(
      tester,
      GiftFormScreen(gift: (await db.select(db.gifts).get()).single),
      db: db,
      size: const Size(360, 1600),
    );

    await tester.enterText(find.byType(TextFormField).at(1), 'ادکلن');
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    final gift = (await db.select(db.gifts).get()).single;
    expect((gift.title, gift.source), ('ادکلن', GiftSource.earlier));
  });

  testWidgets('a coin without a quantity leads to its purchase', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const GiftFormScreen(),
      investments: [
        Investment(
          id: 1,
          amount: 1000,
          date: DateTime(2026, 10, 1),
          kind: InvestmentKind.coin,
          name: '',
          note: '',
        ),
      ],
      size: const Size(360, 1600),
    );

    await tester.tap(find.text('از سرمایه'));
    await tester.pumpAndSettle();
    expect(find.text('اول مقدارش را بنویس'), findsOneWidget);

    await tester.tap(find.text('اول مقدارش را بنویس'));
    await tester.pumpAndSettle();
    expect(find.byType(InvestmentFormScreen), findsOneWidget);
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

  testWidgets('a received coin is listed among the investments', (
    tester,
  ) async {
    final coin = Gift(
      id: 1,
      person: 'مریم',
      title: 'ربع سکه',
      source: GiftSource.received,
      date: DateTime(2026, 11, 1),
      amount: 700,
      kind: InvestmentKind.coin,
      coinType: CoinType.quarter,
      name: '',
      quantity: 1,
      occasion: '',
      toInvestments: true,
    );
    await pumpScreen(
      tester,
      const InvestmentsScreen(),
      // Another kind, sold out, so that the chips appear.
      investments: [
        Investment(
          id: 1,
          amount: 1000,
          date: DateTime(2026, 9, 1),
          kind: InvestmentKind.currency,
          name: 'دلار',
          quantity: 1,
          note: '',
        ),
      ],
      sales: [
        InvestmentSale(
          id: 1,
          amount: 1200,
          date: DateTime(2026, 10, 1),
          kind: InvestmentKind.currency,
          name: 'دلار',
          quantity: 1,
          note: '',
        ),
      ],
      gifts: [coin],
      size: const Size(360, 1600),
    );
    expect(find.text('هدیه از مریم'), findsOneWidget);
    final all = find.text('700').evaluate().length;

    await tester.tap(find.widgetWithText(ChoiceChip, 'سکه'));
    await tester.pumpAndSettle();
    expect(find.text('جمع سکه'), findsOneWidget);
    expect(find.text('700').evaluate().length, all);

    await tester.tap(find.text('هدیه از مریم'));
    await tester.pumpAndSettle();
    expect(find.byType(GiftFormScreen), findsOneWidget);
  });

  for (final deleted in [false, true]) {
    testWidgets(
      'a picked gift saves with no title, expense deleted: $deleted',
      (tester) async {
        final db = memory();
        addTearDown(db.close);
        final transactions = TransactionRepository(db);
        await transactions.add(
          amount: 640000,
          date: DateTime(2026, 10, 3),
          accountId: await AccountRepository(db).mainAccountId(),
          note: 'عطر گرفتم',
          type: TransactionType.expense,
        );
        final expense = (await transactions.getAll()).single;
        await GiftRepository(db).save(
          GiftsCompanion.insert(
            person: 'مریم',
            title: 'عطر',
            source: GiftSource.picked,
            date: Value(expense.date),
            amount: Value(expense.amount),
          ),
          expenseId: expense.id,
        );
        if (deleted) await transactions.delete(expense.id);
        await pumpScreen(
          tester,
          GiftFormScreen(gift: (await db.select(db.gifts).get()).single),
          db: db,
          entries: await transactions.getAll(),
          size: const Size(360, 1600),
        );

        await tester.enterText(
          find.widgetWithText(TextFormField, 'چی؟ (اختیاری)'),
          '',
        );
        await tester.tap(find.text('ذخیره'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final gift = (await db.select(db.gifts).get()).single;
        expect(gift.title, deleted ? 'عطر' : 'عطر گرفتم');
      },
    );
  }

  testWidgets('a gift shows what and why, with its date below', (tester) async {
    await pumpScreen(
      tester,
      const GiftsScreen(),
      gifts: [
        Gift(
          id: 1,
          person: 'مریم',
          title: 'روسری',
          source: GiftSource.earlier,
          date: DateTime(2026, 5, 1),
          name: '',
          occasion: 'تولد',
          toInvestments: false,
        ),
      ],
      size: const Size(360, 1600),
    );
    final what = find.text('↑ روسری · تولد');
    final when = find.text(formatJalaliDate(DateTime(2026, 5, 1)));
    expect(what, findsOneWidget);
    expect(tester.getTopLeft(when).dy, greaterThan(tester.getTopLeft(what).dy));
    expect(tester.widget<Text>(when).style!.fontSize, 11);
  });

  testWidgets('a given coin tells in the investments what left them', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const InvestmentsScreen(),
      investments: [
        Investment(
          id: 1,
          amount: 1000,
          date: DateTime(2026, 9, 1),
          kind: InvestmentKind.coin,
          coinType: CoinType.quarter,
          name: '',
          quantity: 2,
          note: '',
        ),
      ],
      gifts: [
        Gift(
          id: 1,
          person: 'مریم',
          title: 'ربع سکه',
          source: GiftSource.investment,
          date: DateTime(2026, 11, 1),
          kind: InvestmentKind.coin,
          coinType: CoinType.quarter,
          name: '',
          quantity: 1,
          occasion: 'عروسی',
          toInvestments: false,
        ),
      ],
      size: const Size(360, 1600),
    );
    expect(find.text('ربع سکه · عروسی'), findsOneWidget);
    expect(find.text('از سرمایه کم شد: 1 عدد'), findsOneWidget);
    expect(find.text(formatJalaliDate(DateTime(2026, 11, 1))), findsOneWidget);
    // Given away things are apart, under what was bought.
    final heading = tester.getTopLeft(find.text('از سرمایه‌ام هدیه دادم')).dy;
    expect(tester.getTopLeft(find.text('هدیه به مریم')).dy, greaterThan(heading));
    for (final row in find.byType(InvestmentTile).evaluate()) {
      expect(tester.getTopLeft(find.byWidget(row.widget)).dy, lessThan(heading));
    }
    expect(find.byType(InvestmentTile), findsOneWidget);
  });

  testWidgets('deleting a given coin puts it back in the investments', (
    tester,
  ) async {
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
    await GiftRepository(db).save(
      GiftsCompanion.insert(
        person: 'مریم',
        title: 'ربع سکه',
        source: GiftSource.investment,
        date: Value(DateTime(2026, 11, 1)),
        kind: const Value(InvestmentKind.coin),
        coinType: const Value(CoinType.quarter),
        quantity: const Value(1),
      ),
    );
    Future<double> held() async {
      final portfolio = portfolioAsOf(
        await db.select(db.investments).get(),
        const [],
        gifts: await db.select(db.gifts).get(),
      );
      return portfolio.holdings.fold<double>(0, (sum, h) => sum + h.quantity);
    }

    expect(await held(), 0);
    await pumpScreen(
      tester,
      GiftFormScreen(gift: (await db.select(db.gifts).get()).single),
      db: db,
      investments: await db.select(db.investments).get(),
      size: const Size(360, 1600),
    );
    await tester.tap(find.byTooltip('حذف'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'حذف'));
    await tester.pumpAndSettle();

    expect(await db.select(db.gifts).get(), isEmpty);
    expect(await held(), 1);
  });

  testWidgets('the chosen year and month can be read on a small screen', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const GiftsScreen(),
      gifts: [
        Gift(
          id: 1,
          person: 'مریم',
          title: 'عطر',
          source: GiftSource.earlier,
          date: DateTime(2026, 5, 1),
          name: '',
          occasion: '',
          toInvestments: false,
        ),
      ],
      size: const Size(360, 1600),
      textScale: 1.3,
    );
    for (final (label, value) in [('سال', '1405'), ('ماه', 'اردیبهشت')]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(value).last);
      await tester.pumpAndSettle();
      final shown = tester.renderObject<RenderParagraph>(find.text(value));
      expect(shown.didExceedMaxLines, false, reason: value);
    }
  });
}
