import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/database_provider.dart';
import 'package:financial_management/core/theme/app_theme.dart';
import 'package:financial_management/features/debts/data/debt_repository.dart';
import 'package:financial_management/features/investments/data/investment_repository.dart';
import 'package:financial_management/features/investments/data/price_repository.dart';
import 'package:financial_management/features/investments/domain/holdings.dart';
import 'package:financial_management/features/investments/domain/valuation.dart';
import 'package:financial_management/features/investments/presentation/investment_form_screen.dart';
import 'package:financial_management/features/investments/presentation/investments_screen.dart';
import 'package:financial_management/features/investments/presentation/sale_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'ui_harness.dart';

Investment buy(
  int id,
  int amount,
  double? quantity, {
  InvestmentKind kind = InvestmentKind.goldMelted,
  CoinType? coinType,
  String name = '',
}) => Investment(
  id: id,
  amount: amount,
  date: DateTime(2026, 1, id),
  kind: kind,
  coinType: coinType,
  name: name,
  quantity: quantity,
  note: '',
);

/// The key of the melted gold, which is priced by the gram.
final gold = priceKey(itemKey(InvestmentKind.goldMelted, null, null, ''));

String priceDate(DateTime date) {
  final jalali = Jalali.fromDateTime(date);
  return 'قیمت ${jalali.day} ${jalali.formatter.mN}';
}

final holdings = [
  buy(1, 111000000, 12500),
  buy(2, 222000000, 3, kind: InvestmentKind.coin, coinType: CoinType.quarter),
  buy(3, 5000000, null, kind: InvestmentKind.goldJewelry),
];

void main() {
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  testWidgets('shows the total, each kind and what has no quantity', (
    tester,
  ) async {
    await pumpScreen(tester, const InvestmentsScreen(), investments: holdings);

    expect(find.text('338,000,000'), findsOneWidget);
    expect(find.text('12.5 گرم'), findsWidgets);
    expect(find.text('3 عدد'), findsWidgets);
    expect(find.textContaining('مقدارشان نوشته نشده'), findsOneWidget);
  });

  testWidgets('a gift of unweighed gold is listed as such', (tester) async {
    await pumpScreen(
      tester,
      const InvestmentsScreen(),
      gifts: [
        Gift(
          id: 1,
          person: 'مامان',
          title: 'دستبند',
          source: GiftSource.received,
          date: DateTime(2026, 11, 1),
          kind: InvestmentKind.goldJewelry,
          name: '',
          occasion: '',
          toInvestments: true,
        ),
      ],
    );

    expect(find.text('هدیه از مامان'), findsOneWidget);
    expect(find.text('وزن نوشته نشده'), findsOneWidget);
    expect(find.textContaining('مقدارشان نوشته نشده: 1 مورد'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a row without a note does not say its kind twice', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const InvestmentsScreen(),
      investments: [
        buy(1, 500, 300, kind: InvestmentKind.currency, name: 'دلار'),
      ],
    );

    expect(find.text('خرید دلار'), findsOneWidget);
    expect(find.textContaining('خرید: '), findsNothing);
    expect(find.text('300'), findsWidgets);
  });

  testWidgets('one kind can be seen alone', (tester) async {
    await pumpScreen(tester, const InvestmentsScreen(), investments: holdings);

    await tester.tap(find.widgetWithText(ChoiceChip, 'سکه'));
    await tester.pumpAndSettle();

    expect(find.text('جمع سکه'), findsOneWidget);
    expect(find.text('222,000,000'), findsWidgets);
    expect(find.text('338,000,000'), findsNothing);
    expect(find.textContaining('12.5'), findsNothing);
    expect(find.textContaining('مقدارشان نوشته نشده'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'همه'));
    await tester.pumpAndSettle();
    expect(find.text('338,000,000'), findsOneWidget);
  });

  testWidgets('one kind alone needs no filter', (tester) async {
    await pumpScreen(
      tester,
      const InvestmentsScreen(),
      investments: [holdings.first],
    );

    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('hidden amounts hide quantities too', (tester) async {
    await SharedPreferencesAsync().setBool('hide_home_amounts', true);
    await pumpScreen(tester, const InvestmentsScreen(), investments: holdings);

    for (final digits in ['338', '111', '222', '12.5', '3 عدد', '5,000']) {
      expect(find.textContaining(digits), findsNothing, reason: digits);
    }
  });

  testWidgets('the screens fit a small phone with large text', (tester) async {
    final huge = [
      buy(1, 987654321000, 999999999),
      buy(2, 999999999999, null, kind: InvestmentKind.goldJewelry),
      buy(
        3,
        999999999999,
        123456.12345678,
        kind: InvestmentKind.crypto,
        name: 'یک ارز دیجیتال با اسم خیلی خیلی بلند',
      ),
    ];
    for (final screen in const <Widget>[
      InvestmentsScreen(),
      InvestmentFormScreen(),
      SaleFormScreen(),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await pumpScreen(
        tester,
        screen,
        investments: huge,
        size: const Size(320, 568),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull, reason: '$screen');
    }
  });

  group('forms', () {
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

    Future<void> open(WidgetTester tester, Widget form) async {
      tester.view.physicalSize = const Size(400, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProviderOverride(db)],
          child: MaterialApp(
            theme: buildAppTheme(),
            locale: const Locale('fa'),
            supportedLocales: const [Locale('fa')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: form,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Finder field(String label) => find.ancestor(
      of: find.textContaining(label),
      matching: find.byType(TextFormField),
    );

    Future<void> choose(WidgetTester tester, String label, String item) async {
      await tester.tap(find.textContaining(label).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(item).last);
      await tester.pumpAndSettle();
    }

    Future<void> save(WidgetTester tester) async {
      await tester.tap(find.text('ذخیره'));
      await tester.pumpAndSettle();
    }

    Future<void> fill(
      WidgetTester tester,
      String kind,
      String label,
      String quantity,
    ) async {
      await open(tester, const InvestmentFormScreen());
      await tester.enterText(field('مبلغ'), '1000');
      await choose(tester, 'نوع', kind);
      await tester.enterText(field(label), quantity);
      await save(tester);
    }

    for (final (text, soot) in [('1.5', 1500.0), ('۱٫۰۰۱', 1001.0)]) {
      testWidgets('$text grams is saved as soot', (tester) async {
        await fill(tester, 'طلای آب‌شده', 'وزن', text);

        expect((await db.select(db.investments).get()).single.quantity, soot);
      });
    }

    testWidgets('a weight finer than a soot is refused', (tester) async {
      await fill(tester, 'طلای آب‌شده', 'وزن', '1.2345');

      expect(find.textContaining('دقیق‌تر از سوت'), findsOneWidget);
      expect(await db.select(db.investments).get(), isEmpty);
    });

    testWidgets('a coin count needs its type and whole coins', (tester) async {
      await fill(tester, 'سکه', 'تعداد', '2.5');

      expect(find.text('نوع سکه را انتخاب کنید'), findsOneWidget);
      expect(find.text('تعداد باید عدد کامل باشد'), findsOneWidget);
      expect(await db.select(db.investments).get(), isEmpty);
    });

    Future<void> own(double? quantity, {int amount = 100}) => db
        .into(db.investments)
        .insert(
          InvestmentsCompanion.insert(
            amount: amount,
            date: DateTime(2026, 1, 1),
            kind: InvestmentKind.goldMelted,
            quantity: Value(quantity),
          ),
        );

    testWidgets('selling more than held saves nothing', (tester) async {
      await own(2000);
      await own(null);
      await open(tester, const SaleFormScreen());

      await tester.tap(find.text('طلای آب‌شده'));
      await tester.pumpAndSettle();
      await tester.enterText(field('مقدار فروخته‌شده'), '3');
      await tester.enterText(field('مبلغ دریافتی'), '500');
      await save(tester);

      expect(find.textContaining('بیشتر از موجودی'), findsOneWidget);
      expect(find.textContaining('اول مقدارش را بنویس'), findsOneWidget);
      expect(await db.select(db.investmentSales).get(), isEmpty);
    });

    testWidgets('a description is saved, shown and can be cleared', (
      tester,
    ) async {
      await own(2000);
      await open(tester, const InvestmentFormScreen());
      await tester.enterText(field('مبلغ'), '500');
      await choose(tester, 'نوع', 'طلای آب‌شده');
      await tester.enterText(field('وزن'), '1');
      await tester.enterText(field('توضیحات'), 'هر گرم آن روز ۵ میلیون');
      await save(tester);

      var saved = (await db.select(db.investments).get()).last;
      expect(saved.description, 'هر گرم آن روز 5 میلیون');
      expect(saved.note, '');

      await tester.pumpWidget(const SizedBox());
      await open(tester, const InvestmentsScreen());
      expect(find.text('هر گرم آن روز 5 میلیون'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await open(tester, InvestmentFormScreen(purchase: saved));
      await tester.enterText(field('توضیحات'), '');
      await save(tester);
      saved = (await db.select(db.investments).get()).last;
      expect(saved.description, '');
    });

    testWidgets('a sale keeps a description', (tester) async {
      await own(2000);
      await open(tester, const SaleFormScreen());

      await tester.tap(find.text('طلای آب‌شده'));
      await tester.pumpAndSettle();
      await tester.enterText(field('مقدار فروخته‌شده'), '1');
      await tester.enterText(field('مبلغ دریافتی'), '500');
      await tester.enterText(field('توضیحات'), 'قیمت روز');
      await save(tester);

      final sale = (await db.select(db.investmentSales).get()).single;
      expect(sale.description, 'قیمت روز');
    });

    testWidgets('a purchase needs its quantity', (tester) async {
      await open(tester, const InvestmentFormScreen());
      await tester.enterText(field('مبلغ'), '500');
      await choose(tester, 'نوع', 'طلای آب‌شده');
      await save(tester);

      expect(find.text('مقدار را وارد کنید'), findsOneWidget);
      expect(await db.select(db.investments).get(), isEmpty);
    });

    testWidgets('a parsian coin asks for its weight', (tester) async {
      await open(tester, const InvestmentFormScreen());
      await choose(tester, 'نوع', 'سکه');
      await choose(tester, 'نوع سکه', 'سکه پارسیان');

      expect(field('وزن سکه (سوت)'), findsOneWidget);
    });

    testWidgets('a sale is saved with its reason', (tester) async {
      await own(2000);
      await open(tester, const SaleFormScreen());

      await tester.tap(find.text('طلای آب‌شده'));
      await tester.pumpAndSettle();
      await tester.enterText(field('مقدار فروخته‌شده'), '1.5');
      await tester.enterText(field('مبلغ دریافتی'), '500');
      await tester.enterText(field('برای چی فروختی؟'), 'سفر');
      await save(tester);

      final sale = (await db.select(db.investmentSales).get()).single;
      expect(sale.quantity, 1500);
      expect(sale.amount, 500);
      expect(sale.note, 'سفر');
    });

    testWidgets('an item without a quantity leads to its purchase', (
      tester,
    ) async {
      await own(null);
      await open(tester, const SaleFormScreen());

      expect(find.text('اول مقدارش را بنویس'), findsOneWidget);
      await tester.tap(find.text('طلای آب‌شده'));
      await tester.pumpAndSettle();

      expect(find.byType(InvestmentFormScreen), findsOneWidget);
    });

    Future<void> priceGold(WidgetTester tester, String price) async {
      await tester.tap(find.text('طلای آب‌شده').first);
      await tester.pumpAndSettle();
      await tester.enterText(field('قیمت هر گرم'), price);
      await tester.pumpAndSettle();
      await save(tester);
    }

    testWidgets('a price changes the total and shows its date', (tester) async {
      await own(2000, amount: 1000);
      await open(tester, const InvestmentsScreen());

      await priceGold(tester, '600');

      expect(find.text('1,200'), findsWidgets);
      expect(find.text('پول خرید: 1,000'), findsOneWidget);
      expect(find.text(priceDate(DateTime.now())), findsOneWidget);
      final saved = (await PriceRepository(db).getAll())[gold]!;
      expect(saved.price, 600);
    });

    testWidgets('a price far from what was paid is asked about', (
      tester,
    ) async {
      await own(2000, amount: 1000);
      await open(tester, const InvestmentsScreen());

      await priceGold(tester, '6000');
      expect(find.textContaining('ریال به‌جای تومان'), findsOneWidget);
      await tester.tap(find.text('اصلاح می‌کنم'));
      await tester.pumpAndSettle();
      expect(await PriceRepository(db).getAll(), isEmpty);

      await save(tester);
      await tester.tap(find.text('درست است'));
      await tester.pumpAndSettle();
      expect((await PriceRepository(db).getAll())[gold]!.price, 6000);
    });

    testWidgets('an empty or zero price is refused', (tester) async {
      await own(2000, amount: 1000);
      await open(tester, const InvestmentsScreen());

      await priceGold(tester, '0');

      expect(find.text('مبلغ باید بزرگتر از صفر باشد'), findsOneWidget);
      expect(await PriceRepository(db).getAll(), isEmpty);
    });

    testWidgets('a removed price goes back to what was paid', (tester) async {
      await own(2000, amount: 1000);
      await PriceRepository(db).save(gold, 600, DateTime.now());
      await open(tester, const InvestmentsScreen());

      await tester.tap(find.text('طلای آب‌شده').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('حذف قیمت'));
      await tester.pumpAndSettle();

      expect(await PriceRepository(db).getAll(), isEmpty);
      expect(find.text('1,200'), findsNothing);
      expect(find.textContaining('پول خرید'), findsNothing);
    });

    Future<void> turnOn(WidgetTester tester) async {
      await tester.tap(find.widgetWithText(SwitchListTile, 'قسطی'));
      await tester.pumpAndSettle();
    }

    Future<Investment> boughtCoin({int? paidBefore, int payment = 0}) async {
      await InvestmentRepository(db).savePurchase(
        InvestmentsCompanion.insert(
          amount: 1000,
          date: DateTime(2026, 1, 1),
          kind: InvestmentKind.coin,
          coinType: const Value(CoinType.half),
          quantity: const Value(1),
        ),
        installments: paidBefore == null
            ? null
            : (paidBefore: paidBefore, schedule: null),
      );
      if (payment > 0) {
        final debt = await db.select(db.debts).getSingle();
        await DebtRepository(db)
            .pay(debt.id, amount: payment, date: DateTime(2026, 2, 1));
      }
      return db.select(db.investments).getSingle();
    }

    testWidgets('چه خریدی sits directly under the amount', (tester) async {
      await open(tester, const InvestmentFormScreen());

      double top(String label) => tester.getTopLeft(field(label)).dy;
      expect(top('چه خریدی؟'), greaterThan(top('مبلغ')));
      expect(
        top('چه خریدی؟'),
        lessThan(
          tester
              .getTopLeft(find.byType(DropdownButtonFormField<InvestmentKind>))
              .dy,
        ),
      );
    });

    testWidgets('an installment purchase is saved with its debt', (
      tester,
    ) async {
      await open(tester, const InvestmentFormScreen());
      await tester.enterText(field('مبلغ'), '1000');
      await choose(tester, 'نوع', 'طلای آب‌شده');
      await tester.enterText(field('وزن'), '1');
      await turnOn(tester);
      await tester.enterText(field('تا الان چقدر داده‌ام'), '400');
      await save(tester);

      final debt = await db.select(db.debts).getSingle();
      expect(
        (debt.kind, debt.paidBefore, debt.monthly),
        (DebtKind.investment, 400, null),
      );
      expect(
        debt.investmentId,
        (await db.select(db.investments).getSingle()).id,
      );
    });

    testWidgets('an old purchase can be turned into installments', (
      tester,
    ) async {
      final coin = await boughtCoin();
      await open(tester, InvestmentFormScreen(purchase: coin));
      await turnOn(tester);
      await save(tester);

      expect((await db.select(db.debts).getSingle()).investmentId, coin.id);
    });

    testWidgets('saving an unchanged installment purchase keeps its debt', (
      tester,
    ) async {
      final coin = await boughtCoin(paidBefore: 100, payment: 300);
      final before = await db.select(db.debts).getSingle();
      await open(tester, InvestmentFormScreen(purchase: coin));
      await save(tester);

      expect(await db.select(db.debts).getSingle(), before);
    });

    testWidgets('it cannot be turned off while payments are recorded', (
      tester,
    ) async {
      final coin = await boughtCoin(paidBefore: 0, payment: 300);
      await open(tester, InvestmentFormScreen(purchase: coin));
      await turnOn(tester);
      await save(tester);

      expect(find.text('اول پرداخت‌هایش را حذف کن.'), findsOneWidget);
      expect(await db.select(db.debts).get(), hasLength(1));
    });

    testWidgets('a price below what was paid is refused', (tester) async {
      final coin = await boughtCoin(paidBefore: 400, payment: 300);
      await open(tester, InvestmentFormScreen(purchase: coin));
      await tester.enterText(find.widgetWithText(TextFormField, 'مبلغ'), '500');
      await save(tester);

      expect(find.text('از مبلغی که داده‌ای کمتر است.'), findsOneWidget);
      expect((await db.select(db.investments).getSingle()).amount, 1000);
    });

    testWidgets('deleting an installment purchase says its payments go', (
      tester,
    ) async {
      final coin = await boughtCoin(paidBefore: 0, payment: 300);
      await open(tester, InvestmentFormScreen(purchase: coin));
      await tester.tap(find.byTooltip('حذف'));
      await tester.pumpAndSettle();

      expect(find.textContaining('قسط‌های ثبت‌شده‌اش'), findsOneWidget);
    });
  });

  ItemPrice price(String key, int amount, DateTime date) =>
      ItemPrice(key: key, price: amount, date: date);

  testWidgets('what has no price is counted at what was paid', (tester) async {
    await pumpScreen(
      tester,
      const InvestmentsScreen(),
      investments: holdings,
      prices: {gold: price(gold, 10000000, DateTime(2026, 11, 20))},
      now: DateTime(2026, 12, 29),
    );

    // 12.5 grams, the coins and the unweighed gold at what was paid.
    expect(find.text('352,000,000'), findsOneWidget);
    expect(find.text('پول خرید: 338,000,000'), findsOneWidget);
    expect(find.text('2 مورد هنوز به قیمت خرید'), findsOneWidget);
    expect(find.textContaining('قدیمی'), findsOneWidget);
    expect(find.textContaining('وزن یا مقدارشان را بنویسی'), findsOneWidget);
  });

  testWidgets('a price left behind by a renamed item is said to be missing', (
    tester,
  ) async {
    final old = priceKey(
      itemKey(InvestmentKind.currency, null, null, 'دلار'),
    );
    await pumpScreen(
      tester,
      const InvestmentsScreen(),
      investments: [
        buy(1, 500, 300, kind: InvestmentKind.currency, name: 'دلار آمریکا'),
      ],
      prices: {old: price(old, 2, DateTime(2026, 12, 28))},
      now: DateTime(2026, 12, 29),
    );

    expect(find.text('بدون قیمت'), findsOneWidget);
  });

  testWidgets('nothing is said to be missing before the first price', (
    tester,
  ) async {
    await pumpScreen(tester, const InvestmentsScreen(), investments: holdings);

    expect(find.text('بدون قیمت'), findsNothing);
  });

  testWidgets('hidden amounts hide worth and cost, in the dialog too', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const InvestmentsScreen(),
      investments: [holdings.first],
      prices: {gold: price(gold, 10000000, DateTime(2026, 12, 28))},
      now: DateTime(2026, 12, 29),
      hidden: true,
    );
    expect(find.textContaining('125,000,000'), findsNothing);
    expect(find.textContaining('111,000,000'), findsNothing);

    await tester.tap(find.text('طلای آب‌شده').first);
    await tester.pumpAndSettle();

    expect(find.text('ارزش: ••••••'), findsOneWidget);
  });

  testWidgets('the summary shows what is left of installments', (tester) async {
    await pumpScreen(
      tester,
      const InvestmentsScreen(),
      investments: holdings,
      debts: const [
        Debt(
          cashPart: 0,
          id: 1,
          kind: DebtKind.investment,
          name: '',
          paidBefore: 11000000,
          investmentId: 1,
        ),
      ],
    );

    expect(find.text('مانده‌ی قسط: 100,000,000'), findsOneWidget);
  });
}
