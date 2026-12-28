import 'package:drift/drift.dart' show Value;
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/gifts/data/gift_repository.dart';
import 'package:financial_management/features/gifts/presentation/gift_form_screen.dart';
import 'package:financial_management/features/transactions/presentation/entry_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'gifts_test.dart' show memory;
import 'ui_harness.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = memory());
  tearDown(() => db.close());

  Future<void> open(WidgetTester tester, [Gift? gift]) => pumpScreen(
    tester,
    GiftFormScreen(gift: gift),
    db: db,
    size: const Size(360, 2000),
  );

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String label, String text) =>
      tester.enterText(find.widgetWithText(TextFormField, label), text);

  Future<void> start(WidgetTester tester, String kind) async {
    await open(tester);
    await tap(tester, 'گرفته‌ام');
    await type(tester, 'از کی؟', 'مریم');
    await tap(tester, kind);
  }

  Future<void> pickCoin(WidgetTester tester, String coin) async {
    await tester.tap(find.byType(DropdownButtonFormField<CoinType>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(coin).last);
    await tester.pumpAndSettle();
  }

  Future<Gift> saved() async => (await db.select(db.gifts).get()).single;
  Future<List<TransactionEntry>> entries() =>
      db.select(db.transactionEntries).get();

  testWidgets('saves a received item with an occasion', (tester) async {
    await start(tester, 'وسیله');
    await type(tester, 'چی؟', 'عطر');
    await tap(tester, 'تولد');
    await tap(tester, 'ذخیره');

    final gift = await saved();
    expect((gift.source, gift.title, gift.occasion, gift.amount), (
      GiftSource.received,
      'عطر',
      'تولد',
      null,
    ));
  });

  testWidgets('saves a received coin into the investments', (tester) async {
    await start(tester, 'سکه');
    await pickCoin(tester, 'ربع سکه');
    await type(tester, 'تعداد', '1');
    await tap(tester, 'ذخیره');

    final gift = await saved();
    expect((gift.title, gift.kind, gift.quantity, gift.toInvestments), (
      'ربع سکه',
      InvestmentKind.coin,
      1,
      true,
    ));
    expect(await entries(), isEmpty);
  });

  testWidgets('saves received gold with the switch off', (tester) async {
    await start(tester, 'طلا');
    await type(tester, 'وزن (اختیاری)', '1.5');
    await tap(tester, 'به سرمایه‌ام اضافه شود');
    await tap(tester, 'ذخیره');

    final gift = await saved();
    expect((gift.kind, gift.quantity, gift.toInvestments), (
      InvestmentKind.goldJewelry,
      1500,
      false,
    ));
  });

  testWidgets('received gold may be saved unweighed, and weighed later', (
    tester,
  ) async {
    await start(tester, 'طلا');
    await tap(tester, 'ذخیره');

    final gift = await saved();
    expect((gift.kind, gift.quantity, gift.toInvestments), (
      InvestmentKind.goldJewelry,
      null,
      true,
    ));

    await tester.pumpWidget(const SizedBox());
    await open(tester, gift);
    await type(tester, 'وزن (اختیاری)', '2');
    await tap(tester, 'ذخیره');
    expect((await saved()).quantity, 2000);
  });

  testWidgets('saves received cash as income', (tester) async {
    await start(tester, 'پول نقد');
    await type(tester, 'مبلغ', '500000');
    await tap(tester, 'ذخیره');

    expect((await saved()).title, 'پول نقد');
    final entry = (await entries()).single;
    expect((entry.type, entry.amount), (TransactionType.income, 500000));
  });

  testWidgets('a coin with a value switched to an item saves no money', (
    tester,
  ) async {
    await start(tester, 'سکه');
    await pickCoin(tester, 'ربع سکه');
    await type(tester, 'تعداد', '1');
    await type(tester, 'ارزش آن روز (اختیاری)', '900');
    await tap(tester, 'وسیله');
    await type(tester, 'چی؟', 'عطر');
    await tap(tester, 'ذخیره');

    final gift = await saved();
    expect(
      (gift.amount, gift.kind, gift.coinType, gift.quantity),
      (null, null, null, null),
    );
    expect(gift.toInvestments, false);
    expect(await entries(), isEmpty);
  });

  Future<Gift> coinGift() async {
    await GiftRepository(db).save(
      GiftsCompanion.insert(
        person: 'مریم',
        title: 'ربع سکه',
        source: GiftSource.received,
        date: Value(DateTime(2026, 11, 1)),
        kind: const Value(InvestmentKind.coin),
        coinType: const Value(CoinType.quarter),
        quantity: const Value(1),
        toInvestments: const Value(true),
      ),
    );
    return saved();
  }

  testWidgets('a saved gift keeps direction and kind, its title follows', (
    tester,
  ) async {
    await open(tester, await coinGift());
    expect(find.text('گرفته‌ام · سکه'), findsOneWidget);
    expect(find.text('می‌دهم'), findsNothing);
    expect(find.text('وسیله'), findsNothing);

    await pickCoin(tester, 'نیم سکه');
    await tap(tester, 'ذخیره');

    expect((await saved()).title, 'نیم سکه');
  });

  testWidgets('editing a given gift keeps its occasion', (tester) async {
    await GiftRepository(db).save(
      GiftsCompanion.insert(
        person: 'علی',
        title: 'عطر',
        source: GiftSource.earlier,
        occasion: const Value('عید'),
      ),
    );
    await open(tester, await saved());
    await type(tester, 'برای کی؟', 'رضا');
    await tap(tester, 'ذخیره');

    final gift = await saved();
    expect((gift.person, gift.occasion), ('رضا', 'عید'));
  });

  testWidgets('the income of a gift opens the gift', (tester) async {
    await GiftRepository(db).save(
      GiftsCompanion.insert(
        person: 'مریم',
        title: 'پول نقد',
        source: GiftSource.received,
        date: Value(DateTime(2026, 11, 1)),
        amount: const Value(500),
      ),
    );
    final entry = (await entries()).single;
    await pumpScreen(
      tester,
      Scaffold(body: EntryTile(entry: entry, categories: const {})),
      db: db,
    );

    await tap(tester, 'هدیه از مریم');
    expect(find.byType(GiftFormScreen), findsOneWidget);
  });

  testWidgets('the form fits a small screen with large text', (tester) async {
    await pumpScreen(
      tester,
      const GiftFormScreen(),
      db: db,
      size: const Size(360, 3000),
      textScale: 1.3,
    );
    await tap(tester, 'گرفته‌ام');
    for (final kind in ['سکه', 'طلا', 'پول نقد']) {
      await tap(tester, kind);
      expect(tester.takeException(), isNull);
    }
  });
}
