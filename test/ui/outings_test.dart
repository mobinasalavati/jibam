import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/claims/data/claim_repository.dart';
import 'package:financial_management/features/claims/presentation/claim_detail_screen.dart';
import 'package:financial_management/features/claims/presentation/claims_screen.dart';
import 'package:financial_management/features/outings/data/outing_repository.dart';
import 'package:financial_management/features/outings/presentation/outing_form_screen.dart';
import 'package:financial_management/features/outings/presentation/outing_screen.dart';
import 'package:financial_management/features/transactions/presentation/entry_tile.dart';
import 'package:financial_management/features/transactions/presentation/transaction_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

final date = DateTime(2026, 12, 6);
const names = ['من', 'الف', 'ب'];

void main() {
  late AppDatabase db;
  late OutingRepository repo;

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    repo = OutingRepository(db);
  });
  tearDown(() => db.close());

  CostDraft cost(int payer, int amount, List<int> who) => CostDraft(
    payer: payer,
    amount: amount,
    shares: {for (final i in who) i: null},
  );

  Future<int> seed(List<CostDraft> costs, {int? id}) async {
    final old = await db.select(db.outingPeople).get();
    return repo.save(
      OutingDraft(
        title: 'شام',
        date: date,
        categoryId: 1,
        people: [
          for (var i = 0; i < names.length; i++)
            PersonDraft(names[i], id: id == null ? null : old[i].id),
        ],
        costs: costs,
      ),
      id: id,
    );
  }

  Future<void> settle(String person, int amount) async {
    final claim = (await db.select(db.claims).get()).singleWhere(
      (c) => c.person == person && c.direction == ClaimDirection.theyOwe,
    );
    await ClaimRepository(db).settle(claim.id, amount: amount, date: date);
  }

  /// Puts [screen] over an empty one, so that it can close.
  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    bool hidden = false,
    double textScale = 1,
  }) async {
    await pumpScreen(
      tester,
      const Scaffold(),
      db: db,
      hidden: hidden,
      textScale: textScale,
    );
    Navigator.of(tester.element(find.byType(Scaffold)))
        .push(MaterialPageRoute(builder: (_) => screen));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> chooseCategory(WidgetTester tester) async {
    await tap(tester, find.text('دسته').last);
    await tap(tester, find.text('خوراکی').last);
  }

  Future<List<OutingCost>> costs() => db.select(db.outingCosts).get();

  testWidgets('the number of people makes that many names', (tester) async {
    await show(tester, const OutingFormScreen());
    expect(field('اسم دوست'), findsOneWidget);

    await tap(tester, find.byTooltip('بیشتر'));
    await tap(tester, find.byTooltip('بیشتر'));
    expect(field('اسم دوست'), findsNWidgets(3));

    await tap(tester, find.byTooltip('کمتر'));
    await tap(tester, find.byTooltip('کمتر'));
    await tap(tester, find.byTooltip('کمتر'));
    expect(field('اسم دوست'), findsOneWidget);
  });

  testWidgets('the first save opens the outing', (tester) async {
    await show(tester, const OutingFormScreen());

    await tester.enterText(field('اسم دوست'), 'سارا');
    await chooseCategory(tester);
    await tap(tester, find.text('ذخیره'));

    expect(find.byType(OutingScreen), findsOneWidget);
    expect((await db.select(db.outings).get()).single.title, 'دورهمی');
    expect((await db.select(db.outingPeople).get()).map((p) => p.name), [
      'من',
      'سارا',
    ]);
  });

  testWidgets('two quick taps save one outing', (tester) async {
    await show(tester, const OutingFormScreen());
    await tester.enterText(field('اسم دوست'), 'سارا');
    await chooseCategory(tester);
    await tester.ensureVisible(find.text('ذخیره'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ذخیره'));
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    expect(await db.select(db.outings).get(), hasLength(1));
  });

  testWidgets('a repeated name says so', (tester) async {
    await show(tester, const OutingFormScreen());
    await tester.enterText(field('اسم دوست'), 'من');
    await chooseCategory(tester);
    await tap(tester, find.text('ذخیره'));

    expect(find.text('دو نفر هم‌نام‌اند.'), findsOneWidget);
    expect(await db.select(db.outings).get(), isEmpty);
  });

  testWidgets('adding a cost shows who pays whom', (tester) async {
    final id = await seed([]);
    await show(tester, OutingScreen(id));

    await tap(tester, find.text('افزودن خرج'));
    await tester.enterText(field('مبلغ'), '900000');
    await tap(tester, find.text('ذخیره'));

    expect(find.text('الف ← من: 300,000 تومان'), findsOneWidget);
    expect(find.text('ب ← من: 300,000 تومان'), findsOneWidget);
    expect(
      (await db.select(db.transactionEntries).get()).single.amount,
      300000,
    );
  });

  testWidgets('an unticked person gets no share', (tester) async {
    final id = await seed([]);
    await show(tester, OutingScreen(id));

    await tap(tester, find.text('افزودن خرج'));
    await tester.enterText(field('مبلغ'), '900000');
    await tap(tester, find.widgetWithText(CheckboxListTile, 'ب'));
    await tap(tester, find.text('ذخیره'));

    expect(await db.select(db.outingShares).get(), hasLength(2));
    expect(find.text('الف ← من: 450,000 تومان'), findsOneWidget);
    expect(find.textContaining('ب ← من'), findsNothing);
  });

  testWidgets('a typed share is kept and too big a one says so', (
    tester,
  ) async {
    final id = await seed([]);
    await show(tester, OutingScreen(id));

    await tap(tester, find.text('افزودن خرج'));
    await tester.enterText(field('مبلغ'), '900000');
    await tester.enterText(field('سهم الف'), '1000000');
    await tap(tester, find.text('ذخیره'));
    expect(find.text('سهم‌ها با مبلغ جور نیست.'), findsOneWidget);
    expect(await costs(), isEmpty);

    // The message lies over the button until it goes.
    ScaffoldMessenger.of(tester.element(field('مبلغ'))).removeCurrentSnackBar();
    await tester.enterText(field('سهم الف'), '500000');
    await tap(tester, find.text('ذخیره'));
    expect(find.text('الف ← من: 500,000 تومان'), findsOneWidget);
    expect(find.text('ب ← من: 200,000 تومان'), findsOneWidget);
  });

  testWidgets('a cost is edited and deleted', (tester) async {
    final id = await seed([
      cost(0, 300000, [0, 1, 2]),
    ]);
    await show(tester, OutingScreen(id));

    await tap(tester, find.text('من داد · 3 نفر'));
    await tester.enterText(field('مبلغ'), '600000');
    await tap(tester, find.text('ذخیره'));
    expect((await costs()).single.amount, 600000);

    await tap(tester, find.text('من داد · 3 نفر'));
    await tap(tester, find.byTooltip('حذف'));
    await tap(tester, find.widgetWithText(TextButton, 'حذف'));
    expect(await costs(), isEmpty);
    expect(find.byType(OutingScreen), findsOneWidget);
  });

  testWidgets('two quick taps save one cost and stay on the outing', (
    tester,
  ) async {
    final id = await seed([]);
    await show(tester, OutingScreen(id));
    await tap(tester, find.text('افزودن خرج'));
    await tester.enterText(field('مبلغ'), '900000');
    await tester.ensureVisible(find.text('ذخیره'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ذخیره'));
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    expect(await costs(), hasLength(1));
    expect(find.byType(OutingScreen), findsOneWidget);
  });

  testWidgets('a settled line says so and the copied text matches', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final id = await seed([
      cost(0, 300000, [0, 1, 2]),
    ]);
    await settle('الف', 100000);
    await show(tester, OutingScreen(id));

    expect(find.text('الف و من: تسویه شد'), findsOneWidget);
    await tap(tester, find.byTooltip('کپی نتیجه'));

    expect(copied, 'شام\nالف و من: تسویه شد\nب ← من: 100,000 تومان');
  });

  testWidgets('an outing with no claims is not an empty page', (tester) async {
    await seed([]);
    await show(tester, const ClaimsScreen());

    expect(find.text('دورهمی‌ها'), findsOneWidget);
    expect(find.text('شام'), findsOneWidget);
    await tap(tester, find.text('شام'));
    expect(find.byType(OutingScreen), findsOneWidget);
  });

  testWidgets('«دنگی» starts an outing', (tester) async {
    await show(tester, const ClaimsScreen());
    await tap(tester, find.text('دنگی'));

    expect(find.byType(OutingFormScreen), findsOneWidget);
  });

  testWidgets('hidden amounts stay hidden on the outing page', (tester) async {
    final id = await seed([
      cost(0, 900000, [0, 1, 2]),
    ]);
    await show(tester, OutingScreen(id), hidden: true);

    expect(find.textContaining('300,000'), findsNothing);
    expect(find.textContaining('900,000'), findsNothing);
  });

  testWidgets('editing the title keeps costs, expense and claims', (
    tester,
  ) async {
    final id = await seed([
      cost(0, 300000, [0, 1, 2]),
    ]);
    await settle('الف', 40000);
    await show(tester, OutingScreen(id));

    await tap(tester, find.byTooltip('ویرایش'));
    await tester.enterText(field('اسم دورهمی (اختیاری)'), 'کوه');
    await tap(tester, find.text('ذخیره'));

    expect((await db.select(db.outings).get()).single.title, 'کوه');
    expect((await costs()).single.amount, 300000);
    expect(
      (await db.select(db.transactionEntries).get()).single.amount,
      100000,
    );
    final claims = await db.select(db.claims).get();
    expect(claims.map((c) => c.amount), [100000, 100000]);
    expect(claims.map((c) => c.note), everyElement('کوه'));
    expect(await db.select(db.claimPayments).get(), hasLength(1));
  });

  testWidgets('a person in a cost stays when the number is lowered', (
    tester,
  ) async {
    final id = await seed([
      cost(0, 300000, [0, 1, 2]),
    ]);
    await show(tester, OutingScreen(id));
    await tap(tester, find.byTooltip('ویرایش'));

    await tap(tester, find.byTooltip('کمتر'));

    expect(field('اسم دوست'), findsNWidgets(2));
    expect(find.text('ب در خرج‌ها یا تسویه‌ها هست.'), findsOneWidget);
  });

  testWidgets('I owe a friend with no transfer between us', (tester) async {
    final id = await seed([
      cost(0, 300000, [0, 1, 2]),
    ]);
    await settle('الف', 100000);
    await seed([
      cost(0, 300000, [0, 1, 2]),
      cost(1, 200000, [1, 2]),
    ], id: id);
    await show(tester, OutingScreen(id));

    expect(find.text('من ← الف: 100,000 تومان'), findsOneWidget);
    expect(find.text('ب ← من: 200,000 تومان'), findsOneWidget);
  });

  testWidgets('an edit flips the line', (tester) async {
    final id = await seed([
      cost(0, 300000, [0, 1, 2]),
    ]);
    await settle('الف', 100000);
    await seed([
      cost(0, 240000, [0, 1, 2]),
    ], id: id);
    await show(tester, OutingScreen(id));

    expect(find.text('من ← الف: 20,000 تومان'), findsOneWidget);
    expect(find.text('ب ← من: 80,000 تومان'), findsOneWidget);
  });

  testWidgets('deleting the outing warns about its settlements', (
    tester,
  ) async {
    final id = await seed([
      cost(0, 300000, [0, 1, 2]),
    ]);
    await settle('الف', 40000);
    await show(tester, OutingScreen(id));

    await tap(tester, find.byTooltip('حذف'));
    expect(
      find.text(
        'خرج من و طلب‌های این دورهمی پاک می‌شوند.\n'
        '1 تسویه، جمعاً 40,000 تومان، هم پاک می‌شود.',
      ),
      findsOneWidget,
    );
    await tap(tester, find.widgetWithText(TextButton, 'حذف'));

    expect(await db.select(db.outings).get(), isEmpty);
    expect(await db.select(db.claims).get(), isEmpty);
  });

  testWidgets('tapping the outing expense opens the outing', (tester) async {
    await seed([
      cost(0, 300000, [0, 1, 2]),
    ]);
    final expense = (await db.select(db.transactionEntries).get()).single;
    await show(
      tester,
      Scaffold(
        body: EntryTile(entry: expense, categories: const {}),
      ),
    );

    await tap(tester, find.byType(EntryTile));

    expect(find.byType(OutingScreen), findsOneWidget);
    expect(find.byType(TransactionFormScreen), findsNothing);
  });

  testWidgets('an outing claim has no edit or delete, only «رفتن به دورهمی», '
      'and can still be settled', (tester) async {
    await seed([
      cost(0, 300000, [0, 1, 2]),
    ]);
    final claim = (await db.select(db.claims).get()).first;
    await show(tester, ClaimDetailScreen(claim.id));

    expect(find.byTooltip('ویرایش'), findsNothing);
    expect(find.byTooltip('حذف'), findsNothing);
    await tap(tester, find.text('گرفتم'));
    await tap(tester, find.text('ذخیره'));
    expect(await db.select(db.claimPayments).get(), hasLength(1));

    await tap(tester, find.text('رفتن به دورهمی'));
    expect(find.byType(OutingScreen), findsOneWidget);
  });

  testWidgets('fits a narrow screen with large text', (tester) async {
    final id = await seed([
      cost(1, 900000, [0, 1, 2]),
    ]);
    await show(tester, OutingScreen(id), textScale: 1.6);
    expect(tester.takeException(), isNull);
    await tap(tester, find.text('افزودن خرج'));
    expect(tester.takeException(), isNull);
  });
}
