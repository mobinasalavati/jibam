import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../accounts/presentation/providers/accounts_provider.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import 'providers/transactions_provider.dart';
import 'transaction_form_screen.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  Color _amountColor(TransactionType type) {
    switch (type) {
      case TransactionType.income:
        return Colors.green;
      case TransactionType.expense:
        return Colors.red;
      case TransactionType.transfer:
        return Colors.blueGrey;
    }
  }

  String _sign(TransactionType type) {
    switch (type) {
      case TransactionType.income:
        return '+';
      case TransactionType.expense:
        return '-';
      case TransactionType.transfer:
        return '';
    }
  }

  String _entryLocation(
    TransactionEntry entry,
    Map<int, String> accountNames,
    Map<int, String> categoryNames,
  ) {
    final accountName = accountNames[entry.accountId] ?? '';
    if (entry.type == TransactionType.transfer) {
      final toAccountName = accountNames[entry.toAccountId] ?? '';
      return '$accountName → $toAccountName';
    }
    final categoryName = entry.categoryId != null
        ? categoryNames[entry.categoryId]
        : null;
    return categoryName != null ? '$accountName · $categoryName' : accountName;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(filteredTransactionsProvider);
    final accountsAsync = ref.watch(accountsProvider);
    final categoriesAsync = ref.watch(allCategoriesProvider);
    final filter = ref.watch(transactionFilterProvider);

    final accountNames = {
      for (final account in accountsAsync.value ?? const <Account>[])
        account.id: account.name,
    };
    final categoryNames = {
      for (final category in categoriesAsync.value ?? const <Category>[])
        category.id: category.name,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('تراکنش‌ها'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: accountsAsync.when(
              data: (accounts) => DropdownButton<int?>(
                isExpanded: true,
                value: filter.accountId,
                hint: const Text('همه حساب‌ها'),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('همه حساب‌ها'),
                  ),
                  ...accounts.map(
                    (a) => DropdownMenuItem(value: a.id, child: Text(a.name)),
                  ),
                ],
                onChanged: (value) =>
                    ref.read(transactionFilterProvider.notifier).state = filter
                        .copyWith(accountId: Value(value)),
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
      body: transactionsAsync.when(
        data: (transactions) {
          if (transactions.isEmpty) {
            return const Center(child: Text('تراکنشی ثبت نشده است'));
          }
          return ListView.builder(
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final entry = transactions[index];
              final subtitleLines = <String>[
                _entryLocation(entry, accountNames, categoryNames),
                if (entry.note.isNotEmpty) entry.note,
              ];
              return ListTile(
                title: Text(formatDate(entry.date)),
                subtitle: Text(subtitleLines.join('\n')),
                trailing: Text(
                  '${_sign(entry.type)}${formatToman(entry.amount)}',
                  style: TextStyle(
                    color: _amountColor(entry.type),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TransactionFormScreen(entry: entry),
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
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const TransactionFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
