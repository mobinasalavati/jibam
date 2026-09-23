import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/currency_format.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import 'providers/reports_provider.dart';

const _pieColors = [
  Colors.teal,
  Colors.orange,
  Colors.purple,
  Colors.blue,
  Colors.brown,
  Colors.pink,
  Colors.indigo,
  Colors.amber,
];

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportAsync = ref.watch(reportDataProvider);
    final categoriesAsync = ref.watch(expenseCategoriesProvider);
    final selectedMonth = ref.watch(selectedReportMonthProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'گزارش ${selectedMonth.year}/'
          '${selectedMonth.month.toString().padLeft(2, '0')}',
        ),
        actions: [
          IconButton(
            tooltip: 'ماه قبل',
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              final previous = DateTime(
                selectedMonth.year,
                selectedMonth.month - 1,
              );
              ref
                  .read(selectedReportMonthProvider.notifier)
                  .state = SelectedReportMonth(
                year: previous.year,
                month: previous.month,
              );
            },
          ),
          IconButton(
            tooltip: 'ماه بعد',
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              final next = DateTime(
                selectedMonth.year,
                selectedMonth.month + 1,
              );
              ref.read(selectedReportMonthProvider.notifier).state =
                  SelectedReportMonth(year: next.year, month: next.month);
            },
          ),
        ],
      ),
      body: reportAsync.when(
        data: (report) {
          return categoriesAsync.when(
            data: (categories) {
              final categoryNames = {for (final c in categories) c.id: c.name};
              final entries = report.categoryTotals.entries.toList();

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text(
                        'درآمد: ${formatToman(report.summary.totalIncome)}',
                        style: const TextStyle(color: Colors.green),
                      ),
                      Text(
                        'هزینه: ${formatToman(report.summary.totalExpense)}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (entries.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: Text('هزینه‌ای در این ماه ثبت نشده است'),
                      ),
                    )
                  else ...[
                    SizedBox(
                      height: 220,
                      child: PieChart(
                        PieChartData(
                          sections: [
                            for (var i = 0; i < entries.length; i++)
                              PieChartSectionData(
                                value: entries[i].value.toDouble(),
                                title: categoryNames[entries[i].key] ?? '؟',
                                color: _pieColors[i % _pieColors.length],
                                radius: 80,
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...entries.map(
                      (entry) => ListTile(
                        title: Text(categoryNames[entry.key] ?? '؟'),
                        trailing: Text(formatToman(entry.value)),
                      ),
                    ),
                  ],
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('خطا: $error')),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('خطا: $error')),
      ),
    );
  }
}
