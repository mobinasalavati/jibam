import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/recurrence_frequency_labels.dart';
import '../../../core/utils/transaction_display.dart';
import '../../accounts/presentation/providers/accounts_provider.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import 'providers/recurring_provider.dart';
import 'recurring_form_screen.dart';

class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  String _location(
    RecurringTransaction item,
    Map<int, String> accountNames,
    Map<int, String> categoryNames,
  ) {
    final accountName = accountNames[item.accountId] ?? '';
    final categoryName = item.categoryId != null
        ? categoryNames[item.categoryId]
        : null;
    return categoryName != null ? '$accountName · $categoryName' : accountName;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recurringAsync = ref.watch(recurringTransactionsProvider);
    final accountsAsync = ref.watch(accountsProvider);
    final categoriesAsync = ref.watch(allCategoriesProvider);

    final accountNames = {
      for (final account in accountsAsync.value ?? const <Account>[])
        account.id: account.name,
    };
    final categoryNames = {
      for (final category in categoriesAsync.value ?? const <Category>[])
        category.id: category.name,
    };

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
              final subtitleLines = <String>[
                '${recurrenceFrequencyLabels[item.frequency]} · '
                    '${_location(item, accountNames, categoryNames)}',
                if (item.note.isNotEmpty) item.note,
              ];
              return ListTile(
                title: Text(
                  '${transactionAmountSign(item.type)}${formatToman(item.amount)}',
                  style: TextStyle(
                    color: transactionAmountColor(item.type),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(subtitleLines.join('\n')),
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
