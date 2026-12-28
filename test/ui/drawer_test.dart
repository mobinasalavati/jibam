import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/gold_migration.dart';
import 'package:financial_management/features/investments/presentation/investments_screen.dart';
import 'package:financial_management/features/shell/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  testWidgets('the bottom bar has three tabs', (tester) async {
    await pumpScreen(tester, const AppShell());

    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(
      [for (final d in bar.destinations) (d as NavigationDestination).label],
      ['خانه', 'تراکنش‌ها', 'گزارش'],
    );
  });

  testWidgets('the menu opens on the right with everything', (tester) async {
    await pumpScreen(tester, const AppShell());

    await tester.tap(find.byTooltip('منو'));
    await tester.pumpAndSettle();

    expect(tester.getTopRight(find.byType(Drawer)).dx, 360);
    for (final item in [
      'سرمایه‌ی من',
      'بودجه و هدف',
      'دسته‌ها',
      'تراکنش‌های تکراری',
      'قفل امنیتی',
      'ورود از اکسل',
      'پشتیبان‌گیری',
      'فونت برنامه',
    ]) {
      expect(
        find.descendant(of: find.byType(Drawer), matching: find.text(item)),
        findsOneWidget,
        reason: item,
      );
    }
  });

  testWidgets('the menu is grouped', (tester) async {
    await pumpScreen(tester, const AppShell(), size: const Size(360, 1000));

    await tester.tap(find.byTooltip('منو'));
    await tester.pumpAndSettle();

    final inMenu = [
      for (final text in [
        'سرمایه‌ی من',
        'وام و قسط‌ها',
        'طلب و بدهی',
        'بودجه و هدف',
        'هدیه‌ها',
        'دفتر',
        'دسته‌ها',
        'تراکنش‌های تکراری',
        'داده‌ها',
        'پشتیبان‌گیری',
        'ورود از اکسل',
        'تنظیمات',
        'قفل امنیتی',
        'فونت برنامه',
      ])
        tester
            .getTopLeft(
              find.descendant(
                of: find.byType(Drawer),
                matching: find.text(text),
              ),
            )
            .dy,
    ];
    expect(inMenu, [...inMenu]..sort());
  });

  testWidgets('the home icon opens the investments', (tester) async {
    await pumpScreen(tester, const AppShell());

    await tester.tap(find.byTooltip('سرمایه‌ی من'));
    await tester.pumpAndSettle();

    expect(find.byType(InvestmentsScreen), findsOneWidget);
  });

  testWidgets('a removed gold rule is told once', (tester) async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await db
        .into(db.notices)
        .insert(NoticesCompanion.insert(key: goldRuleNotice));
    await pumpScreen(tester, const AppShell(), db: db);

    expect(find.textContaining('قانون تکراری طلا حذف شد'), findsOneWidget);
    await tester.tap(find.byTooltip('بستن'));
    await tester.pumpAndSettle();

    expect(find.textContaining('قانون تکراری طلا حذف شد'), findsNothing);
    expect(await db.select(db.notices).get(), isEmpty);
  });
}
