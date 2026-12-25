import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../../core/finance/finance_calculator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/summary_cards.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import 'providers/reports_provider.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportAsync = ref.watch(reportDataProvider);
    final categoriesAsync = ref.watch(expenseCategoriesProvider);
    final month = ref.watch(selectedReportMonthProvider);

    return AppScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        children: [
          const PageHeader(
            title: 'گزارش',
            subtitle: 'خلاصه ماهانه',
            icon: Icons.pie_chart_outline,
          ),
          _MonthSelector(
            month: month,
            onChanged: (value) =>
                ref.read(selectedReportMonthProvider.notifier).state = value,
          ),
          const SizedBox(height: 12),
          ...reportAsync.when(
            data: (report) => categoriesAsync.when(
              data: (categories) => _report(report, categories),
              loading: () => const [LoadingView()],
              error: (error, _) => [ErrorView(error)],
            ),
            loading: () => const [LoadingView()],
            error: (error, _) => [ErrorView(error)],
          ),
        ],
      ),
    );
  }

  List<Widget> _report(ReportData report, List<Category> categories) {
    final names = {for (final c in categories) c.id: c.name};
    final entries = report.categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return [
      SummaryCards(
        incomeLabel: 'درآمد',
        expenseLabel: 'هزینه',
        income: report.summary.totalIncome,
        expense: report.summary.totalExpense,
      ),
      const SectionTitle('دسته‌بندی هزینه‌ها'),
      if (entries.isEmpty)
        const AppCard(
          padding: EdgeInsets.all(28),
          child: Text(
            'هزینه‌ای در این ماه ثبت نشده است',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted),
          ),
        )
      else
        _CategoryBreakdown(
          total: report.summary.totalExpense,
          names: [for (final e in entries) names[e.key] ?? '؟'],
          amounts: [for (final e in entries) e.value],
        ),
    ];
  }
}

class _MonthSelector extends StatelessWidget {
  const _MonthSelector({required this.month, required this.onChanged});
  final JalaliMonth month;
  final ValueChanged<JalaliMonth> onChanged;

  @override
  Widget build(BuildContext context) {
    // `دی 1405 · Dec 2026 – Jan 2027`: one calendar per line.
    final parts = month.label.split(' · ');
    return AppCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          // In right-to-left layout the first child is on the right, and
          // "back" points that way.
          IconButton(
            tooltip: 'ماه قبل',
            icon: const Icon(Icons.chevron_left),
            onPressed: () => onChanged(month.previous),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  parts.first,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  parts.last,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'ماه بعد',
            icon: const Icon(Icons.chevron_right),
            onPressed: () => onChanged(month.next),
          ),
        ],
      ),
    );
  }
}

class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({
    required this.total,
    required this.names,
    required this.amounts,
  });

  final int total;
  final List<String> names;
  final List<int> amounts;

  Color _color(int i) => AppColors.chart[i % AppColors.chart.length];

  @override
  Widget build(BuildContext context) {
    final percentages = calculatePercentages(amounts);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 20, 14, 8),
      child: Column(
        children: [
          SizedBox(
            height: 188,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    startDegreeOffset: -90,
                    sectionsSpace: 2,
                    centerSpaceRadius: 62,
                    sections: [
                      for (var i = 0; i < amounts.length; i++)
                        PieChartSectionData(
                          value: amounts[i].toDouble(),
                          color: _color(i),
                          radius: 28,
                          showTitle: false,
                        ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 104,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'کل هزینه',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                      AmountText(
                        total,
                        fontSize: 16,
                        showUnit: false,
                        alignment: Alignment.center,
                      ),
                      const Text(
                        'تومان',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < amounts.length; i++) ...[
            if (i > 0) const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _color(i),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: Text(
                      names[i],
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  Text(
                    '${percentages[i]}%',
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: AmountText(
                      amounts[i],
                      fontSize: 13,
                      alignment: AlignmentDirectional.centerEnd,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
