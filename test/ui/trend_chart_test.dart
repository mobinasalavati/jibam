import 'package:financial_management/core/theme/app_theme.dart';
import 'package:financial_management/features/reports/presentation/report_charts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final line in [false, true]) {
    testWidgets('the ${line ? 'line' : 'bar'} chart runs from the left', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme('Vazirmatn'),
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: TrendChart(
                labels: const ['اول', 'دوم', 'سوم'],
                values: const [10, 20, 30],
                line: line,
                selected: null,
                onSelected: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getCenter(find.text('اول')).dx,
        lessThan(tester.getCenter(find.text('سوم')).dx),
      );
    });
  }
}
