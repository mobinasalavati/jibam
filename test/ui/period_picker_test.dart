import 'package:financial_management/features/reports/domain/report_period.dart';
import 'package:financial_management/features/reports/presentation/reports_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

/// 5 Dey 1405.
final _now = DateTime(2026, 12, 26);

Future<void> _pump(WidgetTester tester) => pumpScreen(
  tester,
  const ReportsScreen(),
  size: const Size(360, 1600),
  now: _now,
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _inWindow(String text) =>
    find.descendant(of: find.byType(Dialog), matching: find.text(text));

Future<void> _open(WidgetTester tester) =>
    _tap(tester, find.byTooltip('انتخاب تاریخ'));

String _label(PeriodKind kind, DateTime day) =>
    ReportPeriod.of(kind, day).label;

void main() {
  testWidgets('a month of another year can be picked', (tester) async {
    await _pump(tester);
    await _open(tester);
    await _tap(tester, find.byTooltip('سال قبل'));
    await _tap(tester, _inWindow('آبان'));

    expect(find.byType(Dialog), findsNothing);
    expect(find.text('آبان 1404'), findsOneWidget);
  });

  testWidgets('a season and a year can be picked', (tester) async {
    await _pump(tester);
    await _tap(tester, find.text('فصل'));
    await _open(tester);
    await _tap(tester, _inWindow('بهار'));
    expect(find.text('بهار 1405'), findsOneWidget);

    await _tap(tester, find.text('سال'));
    await _open(tester);
    await _tap(tester, _inWindow('1403'));
    expect(find.text('سال 1403'), findsOneWidget);
  });

  testWidgets('a day of another month can be picked', (tester) async {
    await _pump(tester);
    await _tap(tester, find.text('روز'));
    await _open(tester);
    await _tap(tester, find.byTooltip('انتخاب ماه'));
    await _tap(tester, _inWindow('آذر'));
    await _tap(tester, _inWindow('10'));

    // 10 Azar 1405.
    expect(
      find.text(_label(PeriodKind.day, DateTime(2026, 12, 1))),
      findsOneWidget,
    );
  });

  testWidgets('picking a day shows its week', (tester) async {
    await _pump(tester);
    await _tap(tester, find.text('هفته'));
    await _open(tester);
    await _tap(tester, _inWindow('15'));

    // 15 Dey 1405.
    expect(
      find.text(_label(PeriodKind.week, DateTime(2027, 1, 5))),
      findsOneWidget,
    );
  });

  testWidgets('closing the window changes nothing', (tester) async {
    await _pump(tester);
    await _open(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsNothing);
    expect(find.text('دی 1405'), findsOneWidget);
  });

  testWidgets('the window fits a small phone with large text', (tester) async {
    for (final kind in ['روز', 'ماه', 'فصل', 'سال']) {
      await pumpScreen(
        tester,
        const ReportsScreen(),
        size: const Size(320, 568),
        textScale: 1.3,
        now: _now,
      );
      await _tap(tester, find.text(kind));
      await _open(tester);
      expect(tester.takeException(), isNull, reason: kind);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
    }
  });
}
