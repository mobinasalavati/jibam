import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/claims/presentation/claim_detail_screen.dart';
import 'package:financial_management/features/claims/presentation/claim_form_screen.dart';
import 'package:financial_management/features/claims/presentation/claims_screen.dart';
import 'package:financial_management/features/home/presentation/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

Claim claim(
  int id,
  String person,
  int amount, {
  ClaimDirection direction = ClaimDirection.theyOwe,
  String note = '',
}) => Claim(
  id: id,
  person: person,
  direction: direction,
  amount: amount,
  date: DateTime(2026, 12, id),
  note: note,
);

final ali = claim(1, 'علی', 300000, note: 'شام');
final reza = claim(2, 'رضا', 500000, direction: ClaimDirection.iOwe);
final mina = claim(3, 'مینا', 70000);
final part = ClaimPayment(
  id: 1,
  claimId: 1,
  amount: 100000,
  date: DateTime(2026, 12, 5),
);
final all = ClaimPayment(
  id: 2,
  claimId: 3,
  amount: 70000,
  date: DateTime(2026, 12, 6),
);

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

  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    List<Claim>? claims,
    List<ClaimPayment>? payments,
    bool hidden = false,
    double textScale = 1,
    List<Outing>? outings,
    List<OutingPerson>? people,
  }) async {
    final rows = claims ?? [ali, reza, mina];
    final paid = payments ?? [part, all];
    await db.batch((batch) {
      batch.insertAll(db.claims, rows);
      batch.insertAll(db.claimPayments, paid);
    });
    await pumpScreen(
      tester,
      screen,
      db: db,
      claims: rows,
      claimPayments: paid,
      outings: outings,
      outingPeople: people,
      hidden: hidden,
      textScale: textScale,
    );
  }

  /// Puts [screen] over another one, so that it can close and report.
  Future<void> push(WidgetTester tester, Widget screen) async {
    Navigator.of(
      tester.element(find.byType(Scaffold).first),
    ).push(MaterialPageRoute(builder: (_) => screen));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('totals and each person, settled ones last', (tester) async {
    await show(tester, const ClaimsScreen());

    // Once as the total, once as the chip.
    expect(find.text('طلبم'), findsNWidgets(2));
    expect(find.text('بدهی‌ام'), findsNWidgets(2));
    expect(find.textContaining('200,000'), findsWidgets);
    expect(find.textContaining('500,000'), findsWidgets);
    expect(find.text('علی'), findsOneWidget);
    expect(find.text('رضا'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'گرفتم'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'دادم'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('تسویه‌شده‌ها'), 200);
    await tester.scrollUntilVisible(find.textContaining('مینا'), 200);
    expect(find.textContaining('مینا'), findsOneWidget);
  });

  testWidgets('a part paid is written under the whole amount', (tester) async {
    final debt = claim(2, 'رضا', 20000000, direction: ClaimDirection.iOwe);
    await show(
      tester,
      const ClaimsScreen(),
      claims: [debt],
      payments: [
        ClaimPayment(
          id: 1,
          claimId: 2,
          amount: 5000000,
          date: DateTime(2026, 12, 5),
        ),
        ClaimPayment(
          id: 2,
          claimId: 2,
          amount: 3000000,
          date: DateTime(2026, 12, 9),
        ),
      ],
    );

    expect(find.text('بدهی: 20,000,000 تومان'), findsOneWidget);
    expect(
      find.textContaining('دادم 5,000,000 · مانده 15,000,000'),
      findsOneWidget,
    );
    expect(
      find.textContaining('دادم 3,000,000 · مانده 12,000,000'),
      findsOneWidget,
    );
  });

  testWidgets('each settlement on the detail says what was left', (
    tester,
  ) async {
    await show(
      tester,
      const ClaimDetailScreen(1),
      claims: [ali],
      payments: [part],
    );

    expect(find.textContaining('مانده 200,000'), findsOneWidget);
  });

  testWidgets('settling part of a claim from the list', (tester) async {
    await show(tester, const ClaimsScreen());

    await tap(tester, find.widgetWithText(FilledButton, 'گرفتم'));
    expect(find.text('200,000'), findsOneWidget);
    await tester.enterText(field('مبلغ'), '250000');
    await tap(tester, find.text('ذخیره'));
    expect(find.text('از مانده بیشتر است.'), findsOneWidget);

    await tester.enterText(field('مبلغ'), '50000');
    await tap(tester, find.text('ذخیره'));

    final rows = await db.select(db.claimPayments).get();
    expect(rows.where((p) => p.claimId == 1).map((p) => p.amount), [
      100000,
      50000,
    ]);
    expect(await db.select(db.transactionEntries).get(), isEmpty);
  });

  for (final (label, direction) in [
    ('دادم', ClaimDirection.theyOwe),
    ('گرفتم', ClaimDirection.iOwe),
  ]) {
    testWidgets('the form stores «$label» as ${direction.name}', (
      tester,
    ) async {
      await show(tester, const Scaffold(), claims: [], payments: []);
      await push(tester, const ClaimFormScreen());

      if (direction == ClaimDirection.iOwe) {
        await tap(tester, find.text(label));
      }
      await tester.enterText(field('اسم'), 'سارا');
      await tester.enterText(field('مبلغ'), '40000');
      await tap(tester, find.text('ذخیره'));

      final row = (await db.select(db.claims).get()).single;
      expect((row.person, row.amount, row.direction), (
        'سارا',
        40000,
        direction,
      ));
    });
  }

  testWidgets('the keyboard done key keeps the typed name', (tester) async {
    await show(
      tester,
      const Scaffold(),
      claims: [claim(1, 'علیرضا', 100)],
      payments: [],
    );
    await push(tester, const ClaimFormScreen());

    await tester.enterText(field('اسم'), 'علی');
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextFormField, 'علی'), findsOneWidget);
  });

  testWidgets('a minus amount or no name is refused', (tester) async {
    await show(tester, const Scaffold(), claims: [], payments: []);
    await push(tester, const ClaimFormScreen());

    await tester.enterText(field('مبلغ'), '-40000');
    await tap(tester, find.text('ذخیره'));

    expect(find.text('مبلغ باید بزرگتر از صفر باشد'), findsOneWidget);
    expect(find.text('اسم را بنویسید'), findsOneWidget);
    expect(await db.select(db.claims).get(), isEmpty);
  });

  testWidgets('an amount below what was settled says so', (tester) async {
    await show(tester, const Scaffold(), claims: [ali], payments: [part]);
    await push(tester, ClaimFormScreen(existing: ali));

    await tester.enterText(field('مبلغ'), '90000');
    await tap(tester, find.text('ذخیره'));

    expect(find.text('از مبلغ تسویه‌شده کمتر است.'), findsOneWidget);
    expect((await db.select(db.claims).get()).single.amount, 300000);
  });

  testWidgets('deleting from the detail', (tester) async {
    await show(tester, const Scaffold(), claims: [ali], payments: [part]);
    await push(tester, const ClaimDetailScreen(1));

    await tap(tester, find.byTooltip('حذف'));
    expect(
      find.text(
        'این ردیف حذف می‌شود. اگر هزینه‌ای برایش ثبت شده، در تراکنش‌ها می‌ماند.',
      ),
      findsOneWidget,
    );
    await tap(tester, find.widgetWithText(TextButton, 'حذف'));

    expect(await db.select(db.claims).get(), isEmpty);
    expect(await db.select(db.claimPayments).get(), isEmpty);
  });

  testWidgets('a payment is deleted from the detail', (tester) async {
    await show(tester, const ClaimDetailScreen(1), claims: [ali], payments: [part]);

    await tap(tester, find.byTooltip('حذف تسویه'));
    await tap(tester, find.widgetWithText(TextButton, 'حذف'));

    expect(await db.select(db.claimPayments).get(), isEmpty);
  });

  testWidgets('a missing claim does not spin', (tester) async {
    await show(tester, const ClaimDetailScreen(99));

    expect(find.text('این مورد دیگر نیست'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('hidden amounts stay hidden', (tester) async {
    await show(tester, const ClaimsScreen(), hidden: true);

    expect(find.textContaining('200,000'), findsNothing);
    expect(find.textContaining('500,000'), findsNothing);
  });

  testWidgets('each side can be looked at alone', (tester) async {
    await show(tester, const ClaimsScreen(), payments: [part]);
    Finder chip(String label) => find.widgetWithText(ChoiceChip, label);

    await tap(tester, chip('طلبم'));
    expect(find.text('علی'), findsOneWidget);
    expect(find.text('مینا'), findsOneWidget);
    expect(find.text('رضا'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'دادم'), findsNothing);

    await tap(tester, chip('بدهی‌ام'));
    expect(find.text('رضا'), findsOneWidget);
    expect(find.text('علی'), findsNothing);
    expect(find.text('مینا'), findsNothing);

    await tap(tester, chip('همه'));
    expect(find.text('علی'), findsOneWidget);
    expect(find.text('رضا'), findsOneWidget);
  });

  testWidgets('a side with nothing says so', (tester) async {
    await show(tester, const ClaimsScreen(), claims: [ali], payments: []);
    await tap(tester, find.widgetWithText(ChoiceChip, 'بدهی‌ام'));

    expect(find.text('بدهی‌ای نیست'), findsOneWidget);
  });

  testWidgets('an outing is listed only under all', (tester) async {
    await show(
      tester,
      const ClaimsScreen(),
      outings: [
        Outing(id: 1, title: 'کوه', date: DateTime(2026, 12, 4), categoryId: 1),
      ],
      people: const [
        OutingPerson(id: 1, outingId: 1, name: 'من', isMe: true),
      ],
    );
    expect(find.text('کوه'), findsOneWidget);

    await tap(tester, find.widgetWithText(ChoiceChip, 'طلبم'));
    expect(find.text('کوه'), findsNothing);
    expect(find.text('دورهمی‌ها'), findsNothing);
  });

  testWidgets('home no longer has the claims card', (tester) async {
    await show(tester, const HomeScreen(), claims: [ali], payments: [part]);

    expect(find.text('طلب و بدهی'), findsNothing);
  });

  testWidgets('fits a narrow screen with large text', (tester) async {
    await show(tester, const ClaimsScreen(), textScale: 1.6);
    expect(tester.takeException(), isNull);
  });
}
