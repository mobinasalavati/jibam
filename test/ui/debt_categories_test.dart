import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/database_provider.dart';
import 'package:financial_management/core/time/now_provider.dart';
import 'package:financial_management/features/debts/data/credit_repository.dart';
import 'package:financial_management/features/debts/data/debt_repository.dart';
import 'package:financial_management/features/debts/domain/debt_category.dart';
import 'package:financial_management/features/debts/presentation/credit_purchase_form_screen.dart';
import 'package:financial_management/features/debts/presentation/debt_card.dart';
import 'package:financial_management/features/debts/presentation/debt_category_screen.dart';
import 'package:financial_management/features/debts/presentation/debts_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

DateTime day(int month, int d) {
  final date = Jalali(1405, month, d).toDateTime();
  return DateTime(date.year, date.month, date.day);
}

void main() {
  late AppDatabase db;
  late CreditRepository credit;
  late DebtRepository debts;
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
    debts = DebtRepository(db);
  });
  tearDown(() => db.close());

  Future<int> service(String name, [int limit = 4000000]) async {
    await credit.save(name: name, limit: limit);
    return (await db.select(db.creditServices).get()).last.id;
  }

  Future<void> loan(String name, {DateTime? due, int total = 900}) =>
      debts.saveLoan(
        name: name,
        total: total,
        date: today,
        schedule: due == null ? null : (monthly: 300, firstDue: due),
      );

  Future<int> purchase(String name, {DateTime? due, int total = 900}) =>
      debts.savePurchase(
        name: name,
        total: total,
        date: today,
        plan: due == null ? null : [(date: due, amount: total)],
      );

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    Size size = const Size(360, 1600),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProviderOverride(db),
          nowProvider.overrideWith((ref) => today),
        ],
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: child!,
            ),
          ),
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder category(DebtCategory c) => find.byKey(Key('category-${c.name}'));
  Finder inCard(DebtCategory c, String text) =>
      find.descendant(of: category(c), matching: find.textContaining(text));
  Finder months() => find.byKey(const Key('month-installments'));

  testWidgets('the main page has three categories and no debt cards', (
    tester,
  ) async {
    await loan('بانک', due: today);
    final id = await service('اسنپ‌پی');
    await credit.buy(
      serviceId: id,
      name: 'گوشی',
      price: 4000000,
      date: today,
      now: today,
      paidCount: 0,
      asExpense: true,
    );
    await pump(tester, const DebtsScreen());

    for (final c in DebtCategory.values) {
      expect(category(c), findsOneWidget);
    }
    expect(find.byType(DebtCard), findsNothing);
    expect(find.byKey(const Key('service-card')), findsNothing);
    expect(find.byKey(const Key('add-debt')), findsNothing);
    expect(
      find.descendant(of: months(), matching: find.text('گوشی (اسنپ‌پی)')),
      findsWidgets,
    );
    expect(inCard(DebtCategory.purchases, 'قسطی نداری'), findsOneWidget);
    expect(inCard(DebtCategory.loans, 'تا آخر این ماه: 300'), findsOneWidget);
  });

  testWidgets('a card without a schedule shows only what is left', (
    tester,
  ) async {
    await loan('دایی');
    await pump(tester, const DebtsScreen());

    expect(inCard(DebtCategory.loans, 'مانده: 900'), findsOneWidget);
    expect(inCard(DebtCategory.loans, 'تا آخر این ماه'), findsNothing);
  });

  testWidgets('an empty category says so', (tester) async {
    await pump(tester, const DebtsScreen());
    expect(months(), findsNothing);

    await tap(tester, category(DebtCategory.loans));
    expect(find.text('وامی برای پرداخت نداری'), findsOneWidget);
    expect(months(), findsNothing);
    expect(find.byKey(const Key('add-debt')), findsOneWidget);
  });

  testWidgets('a late installment shows on its category card', (tester) async {
    await purchase('میز', due: day(1, 1));
    await pump(tester, const DebtsScreen());

    expect(inCard(DebtCategory.purchases, 'عقب‌افتاده'), findsOneWidget);
    expect(inCard(DebtCategory.loans, 'عقب‌افتاده'), findsNothing);
  });

  testWidgets('a page lists its own debts, nearest first, settled last', (
    tester,
  ) async {
    await purchase('بی‌تاریخ');
    await purchase('دور', due: day(3, 1));
    await purchase('نزدیک', due: day(1, 15));
    final done = await purchase('تمام');
    await debts.pay(done, amount: 900, date: today);
    await loan('بانک', due: today);
    await pump(tester, const DebtCategoryScreen(DebtCategory.purchases));

    Finder card(String name) => find.widgetWithText(DebtCard, name);
    expect(card('بانک'), findsNothing);
    final order = [
      for (final name in ['نزدیک', 'دور', 'بی‌تاریخ', 'تمام'])
        tester.getTopLeft(card(name)).dy,
    ];
    expect(order, [...order]..sort());
    expect(find.text('تسویه‌شده‌ها'), findsOneWidget);
  });

  testWidgets('a new purchase asks which service when there are two', (
    tester,
  ) async {
    await service('اسنپ‌پی');
    await service('ترب‌پی');
    await pump(tester, const DebtCategoryScreen(DebtCategory.services));
    await tap(tester, find.byKey(const Key('add-debt')));
    expect(find.text('از کدام سرویس؟'), findsOneWidget);

    await tap(
      tester,
      find.descendant(
        of: find.byType(SimpleDialog),
        matching: find.text('ترب‌پی'),
      ),
    );
    expect(find.text('خرید از ترب‌پی'), findsOneWidget);
    expect(find.byType(CreditPurchaseFormScreen), findsOneWidget);
  });

  testWidgets('without a service only making one is offered', (tester) async {
    await pump(tester, const DebtCategoryScreen(DebtCategory.services));

    expect(find.byKey(const Key('add-debt')), findsNothing);
    expect(find.byKey(const Key('add-service')), findsOneWidget);
  });

  testWidgets('a service owing without a date stays above one owing nothing', (
    tester,
  ) async {
    await service('خالی');
    final owing = await service('بدهکار');
    await purchase('میز');
    await credit.attach(owing, [(await db.select(db.debts).get()).last.id]);
    await pump(tester, const DebtCategoryScreen(DebtCategory.services));

    expect(
      tester.getTopLeft(find.text('بدهکار')).dy,
      lessThan(tester.getTopLeft(find.text('خالی')).dy),
    );
    expect(find.textContaining('مانده: 900'), findsWidgets);
    expect(find.text('قسطی باقی نمانده'), findsOneWidget);
  });

  testWidgets('hidden amounts stay hidden on the cards and pages', (
    tester,
  ) async {
    await SharedPreferencesAsync().setBool('hide_home_amounts', true);
    await loan('بانک', due: today, total: 123000);
    await pump(tester, const DebtsScreen());
    expect(find.textContaining('123,000'), findsNothing);

    await tap(tester, category(DebtCategory.loans));
    expect(find.textContaining('123,000'), findsNothing);
  });

  testWidgets('after a form the page lists the new item', (tester) async {
    await pump(tester, const DebtCategoryScreen(DebtCategory.services));
    await tap(tester, find.byKey(const Key('add-service')));
    await tap(tester, find.text('ترب‌پی'));
    await tester.enterText(find.byType(TextFormField).last, '5000000');
    await tap(tester, find.text('ذخیره'));

    expect(find.byKey(const Key('service-card')), findsOneWidget);
    expect(find.byKey(const Key('add-debt')), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    final id = await service('سرویس اعتباری با نامی بسیار بلند برای آزمودن');
    await credit.buy(
      serviceId: id,
      name: 'گوشی',
      price: 4000000,
      date: today,
      now: today,
      paidCount: 0,
      asExpense: true,
    );
    await loan('بانک', due: day(1, 1));
    await purchase('میز', due: today);
    for (final c in DebtCategory.values) {
      await pump(
        tester,
        DebtCategoryScreen(c),
        size: const Size(360, 640),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
    await pump(
      tester,
      const DebtsScreen(),
      size: const Size(360, 640),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
  });
}
