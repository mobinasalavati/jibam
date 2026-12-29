import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/database_provider.dart';
import 'package:financial_management/core/time/now_provider.dart';
import 'package:financial_management/features/debts/data/credit_repository.dart';
import 'package:financial_management/features/debts/data/debt_repository.dart';
import 'package:financial_management/features/debts/presentation/credit_purchase_form_screen.dart';
import 'package:financial_management/features/debts/presentation/credit_service_screen.dart';
import 'package:financial_management/features/debts/presentation/debt_card.dart';
import 'package:financial_management/features/debts/domain/debt_category.dart';
import 'package:financial_management/features/debts/presentation/debt_category_screen.dart';
import 'package:financial_management/features/debts/presentation/purchase_debt_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'ui_harness.dart';

DateTime day(int month, int d) {
  final date = Jalali(1405, month, d).toDateTime();
  return DateTime(date.year, date.month, date.day);
}

void main() {
  late AppDatabase db;
  late CreditRepository credit;
  final today = day(1, 10);

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    credit = CreditRepository(db);
  });
  tearDown(() => db.close());

  Future<int> service([int limit = 4000000]) async {
    await credit.save(name: 'اسنپ‌پی', limit: limit);
    return (await db.select(db.creditServices).getSingle()).id;
  }

  Future<int> buy(int service, String name, int price, {int paidCount = 1}) =>
      credit.buy(
        serviceId: service,
        name: name,
        price: price,
        date: today,
        now: today,
        paidCount: paidCount,
        asExpense: true,
      );

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    DateTime? now,
  }) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProviderOverride(db),
          nowProvider.overrideWith((ref) => now ?? today),
        ],
        child: MaterialApp(home: screen),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<List<TransactionEntry>> entries() =>
      db.select(db.transactionEntries).get();

  testWidgets('a service is made and chosen inside the purchase form', (
    tester,
  ) async {
    await pump(tester, const DebtCategoryScreen(DebtCategory.purchases));
    expect(find.text('سرویس جدید'), findsNothing);

    await tap(tester, find.byKey(const Key('add-debt')));
    await tap(tester, find.text('سرویس جدید'));
    await tap(tester, find.text('تعریف سرویس تازه'));
    await tap(tester, find.text('ترب‌پی'));
    await tester.enterText(find.byType(TextFormField).last, '5000000');
    await tap(tester, find.text('ذخیره'));
    await tap(tester, find.text('ترب‌پی'));

    // Its page takes the form's place, and the purchase is made from there.
    expect(find.byType(CreditServiceScreen), findsOneWidget);
    expect(find.byType(PurchaseDebtFormScreen), findsNothing);
    await tap(tester, find.text('خرید جدید'));
    expect(find.text('خرید از ترب‌پی'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'کفش');
    await tester.enterText(find.byType(TextFormField).at(1), '400000');
    await tester.pumpAndSettle();
    await tap(tester, find.text('ذخیره'));
    expect(find.byType(CreditServiceScreen), findsOneWidget);
    expect(find.widgetWithText(DebtCard, 'کفش'), findsOneWidget);
  });

  testWidgets('the ordinary form is shown first, and the services on request', (
    tester,
  ) async {
    await service();
    await pump(tester, const PurchaseDebtFormScreen());
    expect(find.text('قیمت کامل'), findsOneWidget);

    await tap(tester, find.text('سرویس جدید'));
    expect(find.text('قیمت کامل'), findsNothing);
    expect(find.text('ذخیره'), findsNothing);
    expect(find.text('اسنپ‌پی'), findsOneWidget);

    await tap(tester, find.text('معمولی'));
    expect(find.text('قیمت کامل'), findsOneWidget);
  });

  testWidgets('its card shows this month, what is left and its purchases', (
    tester,
  ) async {
    await buy(await service(), 'کفش', 4000000, paidCount: 0);
    await pump(tester, const DebtCategoryScreen(DebtCategory.services));
    final card = find.byKey(const Key('service-card'));
    Finder inCard(String text) =>
        find.descendant(of: card, matching: find.textContaining(text));

    expect(inCard('اسنپ‌پی'), findsOneWidget);
    expect(inCard('امروز'), findsOneWidget);
    expect(inCard('قسط این ماه'), findsOneWidget);
    // The first installment and this month's end, both due this month.
    expect(inCard('2,000,000'), findsWidgets);
    expect(inCard('مانده: 4,000,000'), findsOneWidget);
    expect(inCard('اعتبار مانده: 0'), findsOneWidget);
    expect(inCard('کفش'), findsOneWidget);
    expect(inCard('4 قسط مانده'), findsOneWidget);
  });

  testWidgets('with nothing due this month the next installment shows', (
    tester,
  ) async {
    final id = await service();
    await buy(id, 'کفش', 4000000, paidCount: 1);
    await credit.payMonth(id, now: today);
    await pump(tester, const DebtCategoryScreen(DebtCategory.services));

    expect(find.textContaining('قسط بعدی'), findsOneWidget);
    expect(find.textContaining('روز مانده'), findsOneWidget);
  });

  testWidgets('a service can be deleted from the purchase form', (
    tester,
  ) async {
    await service();
    await credit.save(name: 'دیجی‌پی', limit: 100);
    await pump(tester, const PurchaseDebtFormScreen());
    await tap(tester, find.text('سرویس جدید'));
    expect(find.text('اعتبار کل 4,000,000'), findsOneWidget);

    await tap(tester, find.byTooltip('ویرایش').last);
    await tap(tester, find.byTooltip('حذف'));
    await tap(tester, find.text('حذف').last);

    expect(find.text('اسنپ‌پی'), findsOneWidget);
    expect(find.text('دیجی‌پی'), findsNothing);
    expect((await db.select(db.creditServices).get()).length, 1);
  });

  testWidgets('the service page lists open and settled purchases', (
    tester,
  ) async {
    final id = await service(8000000);
    await buy(id, 'کفش', 4000000, paidCount: 1);
    final paid = await buy(id, 'گوشی', 400000);
    await DebtRepository(db).pay(paid, amount: 300000, date: today);
    await DebtRepository(db).savePurchase(name: 'میز', total: 900, date: today);
    await credit.attach(id, [(await db.select(db.debts).get()).last.id]);
    await pump(tester, CreditServiceScreen(id));

    expect(find.textContaining('3 قسط مانده'), findsOneWidget);
    expect(find.text('تسویه‌شده‌ها'), findsOneWidget);
    expect(find.text('گوشی'), findsOneWidget);
    // Without a schedule it says what is left of it.
    expect(find.textContaining('مانده: 900'), findsOneWidget);
  });

  testWidgets('paying the month asks, records and can be taken back', (
    tester,
  ) async {
    final id = await service();
    await buy(id, 'کفش', 4000000, paidCount: 0);
    await pump(tester, CreditServiceScreen(id));
    await tap(tester, find.text('پرداخت قسط این ماه'));
    await tap(tester, find.text('ثبت'));

    expect(await entries(), hasLength(2));
    expect(find.text('پرداخت قسط این ماه'), findsNothing);
    await tap(tester, find.text('برگشت'));
    expect(await entries(), isEmpty);
    expect(find.text('پرداخت قسط این ماه'), findsOneWidget);
  });

  testWidgets('earlier purchases join and can leave', (tester) async {
    final id = await service();
    await DebtRepository(db).savePurchase(name: 'میز', total: 900, date: today);
    await pump(tester, CreditServiceScreen(id));
    await tap(tester, find.text('وصل کردن قسطی‌های قبلی'));
    await tap(tester, find.byType(CheckboxListTile));
    await tap(tester, find.text('وصل کن'));

    expect((await db.select(db.debts).getSingle()).serviceId, id);
    expect(find.text('وصل کردن قسطی‌های قبلی'), findsNothing);
    await tap(tester, find.text('میز'));
    await tap(tester, find.text('جدا کردن از سرویس'));
    expect((await db.select(db.debts).getSingle()).serviceId, isNull);
    expect(find.text('جدا کردن از سرویس'), findsNothing);
  });

  testWidgets('a deleted purchase takes its transactions with it', (
    tester,
  ) async {
    final id = await service(8000000);
    await buy(id, 'کفش', 4000000, paidCount: 1);
    await pump(tester, CreditServiceScreen(id));
    await tap(tester, find.widgetWithText(DebtCard, 'کفش'));
    await tap(tester, find.byTooltip('حذف'));
    expect(find.textContaining('تراکنش‌هایش هم حذف می‌شود'), findsOneWidget);
    await tap(tester, find.text('حذف').last);

    expect(await db.select(db.debts).get(), isEmpty);
    expect(await entries(), isEmpty);
  });

  testWidgets('also when its service was deleted before', (tester) async {
    // Part of it in cash, which still marks it as a credit purchase.
    final id = await service(2000000);
    await buy(id, 'کفش', 4000000);
    await credit.delete(id);
    await pump(tester, const DebtCategoryScreen(DebtCategory.purchases));
    await tap(tester, find.widgetWithText(DebtCard, 'کفش'));
    expect(await entries(), isNotEmpty);
    await tap(tester, find.byTooltip('حذف'));
    await tap(tester, find.text('حذف').last);

    expect(await db.select(db.debts).get(), isEmpty);
    expect(await entries(), isEmpty);
  });

  testWidgets('a deleted ordinary purchase keeps its transactions', (
    tester,
  ) async {
    final debts = DebtRepository(db);
    final id = await debts.savePurchase(name: 'میز', total: 900, date: today);
    await debts.pay(id, amount: 300, date: today);
    await pump(tester, const DebtCategoryScreen(DebtCategory.purchases));
    await tap(tester, find.widgetWithText(DebtCard, 'میز'));
    await tap(tester, find.byTooltip('حذف'));
    await tap(tester, find.text('حذف').last);

    expect(await db.select(db.debts).get(), isEmpty);
    expect(await entries(), hasLength(1));
  });

  testWidgets('the service with the nearest installment is at the top', (
    tester,
  ) async {
    await buy(await service(), 'کفش', 4000000);
    await credit.save(name: 'دیجی‌پی', limit: 4000000);
    final later = (await db.select(db.creditServices).get()).last.id;
    await credit.buy(
      serviceId: later,
      name: 'کیف',
      price: 4000000,
      date: today,
      now: today,
      paidCount: 0,
      asExpense: true,
    );
    await pump(tester, const DebtCategoryScreen(DebtCategory.services));

    expect(
      tester.getTopLeft(find.text('دیجی‌پی')).dy,
      lessThan(tester.getTopLeft(find.text('اسنپ‌پی')).dy),
    );
  });

  testWidgets('the service page shows its credit and its months', (
    tester,
  ) async {
    final id = await service(8000000);
    await buy(id, 'کفش', 4000000, paidCount: 0);
    await pump(tester, CreditServiceScreen(id));

    expect(find.text('اعتبار مانده'), findsOneWidget);
    expect(find.text('اعتبار کل 8,000,000'), findsOneWidget);
    expect(find.byKey(const Key('month-installments')), findsOneWidget);
  });

  testWidgets('the service list hides the credit with the eye', (tester) async {
    await SharedPreferencesAsync().setBool('hide_home_amounts', true);
    await service();
    await pump(tester, const PurchaseDebtFormScreen());
    await tap(tester, find.text('سرویس جدید'));

    expect(find.textContaining('4,000,000'), findsNothing);
  });

  testWidgets('a deleted service leaves its purchases', (tester) async {
    final id = await service();
    await buy(id, 'کفش', 4000000);
    await pump(tester, const DebtCategoryScreen(DebtCategory.services));
    await tap(tester, find.text('اسنپ‌پی'));
    await tap(tester, find.byTooltip('ویرایش'));
    await tap(tester, find.byTooltip('حذف'));
    expect(find.text('خریدها و تراکنش‌هایش می‌مانند و به «خرید قسطی» می‌روند.'), findsOneWidget);
    await tap(tester, find.text('حذف'));

    expect(await db.select(db.creditServices).get(), isEmpty);
    expect(find.byType(CreditServiceScreen), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await pump(tester, const DebtCategoryScreen(DebtCategory.purchases));
    expect(find.textContaining('3 قسط مانده'), findsOneWidget);
  });

  testWidgets('a service that is gone says so', (tester) async {
    await pump(tester, const CreditServiceScreen(9));

    expect(find.text('این سرویس دیگر نیست'), findsOneWidget);
    expect(find.byTooltip('راهنمای این صفحه'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hidden amounts stay hidden in what it asks', (tester) async {
    await SharedPreferencesAsync().setBool('hide_home_amounts', true);
    final id = await service();
    await buy(id, 'کفش', 2000000, paidCount: 0);
    await DebtRepository(db).savePurchase(name: 'میز', total: 900, date: today);
    await pump(tester, CreditServiceScreen(id));

    await tap(tester, find.text('پرداخت قسط این ماه'));
    expect(find.textContaining('2 قسط، جمعاً'), findsOneWidget);
    expect(find.textContaining('1,000,000'), findsNothing);
    await tap(tester, find.text('انصراف'));

    await tap(tester, find.text('وصل کردن قسطی‌های قبلی'));
    expect(find.textContaining('مانده:'), findsWidgets);
    expect(find.textContaining('مانده: 900'), findsNothing);
  });

  testWidgets('hidden amounts stay hidden', (tester) async {
    await pumpScreen(
      tester,
      const CreditServiceScreen(1),
      hidden: true,
      creditServices: const [
        CreditService(id: 1, name: 'اسنپ‌پی', creditLimit: 4000000),
      ],
    );

    expect(find.text('اسنپ‌پی'), findsOneWidget);
    expect(find.textContaining('4,000,000'), findsNothing);
  });
  group('a new purchase', () {
    const chosen = 'چقدرش قسطی شد';
    Finder field(String label) => find.widgetWithText(TextFormField, label);

    Future<int> open(WidgetTester tester, {int limit = 4000000}) async {
      final id = await service(limit);
      await pump(tester, CreditServiceScreen(id));
      await tap(tester, find.text('خرید جدید'));
      return id;
    }

    Future<void> write(WidgetTester tester, String price) async {
      await tester.enterText(field('چه خریدی؟'), 'کفش');
      await tester.enterText(field('قیمت'), price);
      await tester.pumpAndSettle();
    }

    Finder ticks() => find.byType(CheckboxListTile);
    List<bool?> ticked(WidgetTester tester) => [
      for (final box in tester.widgetList<CheckboxListTile>(ticks()))
        box.value,
    ];
    bool asExpense(WidgetTester tester) =>
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value;

    testWidgets('shows what it will cost before it is saved', (tester) async {
      await open(tester);
      await write(tester, '7000000');

      expect(find.textContaining('4,000,000'), findsWidgets);
      expect(
        find.text('قسط اول 1,000,000 + نقدی 3,000,000'),
        findsOneWidget,
      );
      expect(find.text('اعتبار بعد از این خرید: 1,000,000'), findsOneWidget);
      // Short of credit, the user may know better.
      expect(field(chosen), findsOneWidget);
      // Only today's installment can be marked paid, and it is.
      expect(ticked(tester), [true]);
      expect(asExpense(tester), isTrue);
    });

    testWidgets('with enough credit today nothing more is asked', (
      tester,
    ) async {
      await open(tester);
      await write(tester, '2000000');

      expect(field(chosen), findsNothing);
      await tap(tester, find.text('ذخیره'));
      expect((await entries()).single.amount, 500000);
      expect(find.textContaining('3 قسط مانده'), findsOneWidget);
    });

    testWidgets('saving twice makes one, and it can be taken back', (
      tester,
    ) async {
      await open(tester);
      await write(tester, '2000000');
      await tester.tap(find.text('ذخیره'));
      await tester.tap(find.text('ذخیره'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(await db.select(db.debts).get(), hasLength(1));
      await tap(tester, find.text('برگشت'));
      expect(await db.select(db.debts).get(), isEmpty);
      expect(await entries(), isEmpty);
    });

    testWidgets('a past one asks which installments were paid', (tester) async {
      // Bought on the 5th, seen on the 10th.
      final id = await service();
      await pump(tester, CreditPurchaseFormScreen(id));
      await write(tester, '2000000');
      await tester.tap(find.text('تاریخ'));
      await tester.pumpAndSettle();
      await tap(tester, find.text('5'));
      await tap(tester, find.text('تأیید'));

      expect(field(chosen), findsOneWidget);
      expect(ticked(tester), [true]);
      expect(asExpense(tester), isFalse);
      await tap(tester, ticks());
      expect(ticked(tester), [false]);
      await tap(tester, find.text('ذخیره'));
      expect(await entries(), isEmpty);
    });

    testWidgets('the credit left counts every installment marked paid', (
      tester,
    ) async {
      // Bought on the 5th, seen on the month's last day: two days have come.
      final id = await service();
      await pump(tester, CreditPurchaseFormScreen(id), now: day(1, 31));
      await write(tester, '2000000');
      await tester.tap(find.text('تاریخ'));
      await tester.pumpAndSettle();
      await tap(tester, find.text('5'));
      await tap(tester, find.text('تأیید'));

      expect(ticked(tester), [true, true]);
      expect(find.text('اعتبار بعد از این خرید: 3,000,000'), findsOneWidget);
      // With none marked, the first is taken as paid, as before it is saved.
      await tap(tester, ticks().first);
      expect(find.text('اعتبار بعد از این خرید: 2,500,000'), findsOneWidget);
    });

    testWidgets('a typed share stays while the price changes', (tester) async {
      await open(tester, limit: 1000000);
      await write(tester, '2000000');
      expect(
        tester.widget<TextFormField>(field(chosen)).controller!.text,
        '1,000,000',
      );
      await write(tester, '800000');
      // Enough credit again: hidden, and not sent.
      expect(field(chosen), findsNothing);
      await write(tester, '2000000');
      await tester.enterText(field(chosen), '400000');
      await write(tester, '3000000');
      expect(
        tester.widget<TextFormField>(field(chosen)).controller!.text,
        '400,000',
      );
      expect(find.text('قسط اول 100,000 + نقدی 2,600,000'), findsOneWidget);
    });

    testWidgets('without credit nothing is saved', (tester) async {
      await open(tester, limit: 0);
      await write(tester, '2000000');

      expect(find.text('اعتبار تمام است'), findsOneWidget);
      await tap(tester, find.text('ذخیره'));
      expect(await db.select(db.debts).get(), isEmpty);
      await tester.enterText(field(chosen), '2000000');
      await tester.pumpAndSettle();
      expect(find.text('اعتبار بعد از این خرید: 0'), findsOneWidget);
    });

    testWidgets('for a service that is gone says so', (tester) async {
      await pump(tester, const CreditPurchaseFormScreen(9));

      expect(find.text('این سرویس دیگر نیست'), findsOneWidget);
      expect(find.byTooltip('راهنمای این صفحه'), findsOneWidget);
    });
  });
}
