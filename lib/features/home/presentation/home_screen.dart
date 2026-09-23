import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/transaction_display.dart';
import '../../transactions/presentation/transaction_form_screen.dart';
import 'providers/home_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(homeDashboardProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('خانه')),
      body: dashboardAsync.when(
        data: (dashboard) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text('موجودی کل'),
                    const SizedBox(height: 8),
                    Text(
                      formatToman(dashboard.totalBalance),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    label: 'درآمد این ماه',
                    amount: dashboard.monthlySummary.totalIncome,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryCard(
                    label: 'هزینه این ماه',
                    amount: dashboard.monthlySummary.totalExpense,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'آخرین تراکنش‌ها',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (dashboard.recentTransactions.isEmpty)
              const Text('تراکنشی ثبت نشده است')
            else
              ...dashboard.recentTransactions.map(
                (entry) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(formatDate(entry.date)),
                  subtitle: entry.note.isEmpty ? null : Text(entry.note),
                  trailing: Text(
                    '${transactionAmountSign(entry.type)}${formatToman(entry.amount)}',
                    style: TextStyle(
                      color: transactionAmountColor(entry.type),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('خطا: $error')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const TransactionFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.color,
  });
  final String label;
  final int amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: color)),
            const SizedBox(height: 8),
            Text(
              formatToman(amount),
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
