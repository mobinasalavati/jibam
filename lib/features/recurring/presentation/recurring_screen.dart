import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import 'providers/recurring_provider.dart';
import 'recurring_form_screen.dart';

const _frequencyLabels = {
  RecurrenceFrequency.daily: 'روزانه',
  RecurrenceFrequency.weekly: 'هفتگی',
  RecurrenceFrequency.monthly: 'ماهانه',
  RecurrenceFrequency.yearly: 'سالانه',
};

class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recurringAsync = ref.watch(recurringTransactionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('تراکنش‌های تکراری')),
      body: recurringAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('تراکنش تکراری‌ای ثبت نشده است'));
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                title: Text(
                  item.note.isEmpty ? formatToman(item.amount) : item.note,
                ),
                subtitle: Text(_frequencyLabels[item.frequency]!),
                trailing: Text(formatToman(item.amount)),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RecurringFormScreen(recurring: item),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('خطا: $error')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const RecurringFormScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}
