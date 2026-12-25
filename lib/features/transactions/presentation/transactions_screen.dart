import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../accounts/presentation/providers/accounts_provider.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import 'entry_tile.dart';
import 'providers/transactions_provider.dart';
import 'transaction_form_screen.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  /// [entries] arrive newest first, so each day is one consecutive run.
  List<List<TransactionEntry>> _groupByDay(List<TransactionEntry> entries) {
    final groups = <List<TransactionEntry>>[];
    for (final entry in entries) {
      if (groups.isNotEmpty &&
          DateUtils.isSameDay(groups.last.first.date, entry.date)) {
        groups.last.add(entry);
      } else {
        groups.add([entry]);
      }
    }
    return groups;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(filteredTransactionsProvider);
    final accountsAsync = ref.watch(accountsProvider);
    final categoriesAsync = ref.watch(allCategoriesProvider);
    final filter = ref.watch(transactionFilterProvider);

    final accounts = accountsAsync.value ?? const <Account>[];
    final accountNames = {for (final a in accounts) a.id: a.name};
    final categories = {
      for (final c in categoriesAsync.value ?? const <Category>[]) c.id: c,
    };

    return AppScaffold(
      bottomAction: GradientButton(
        icon: Icons.add,
        label: 'تراکنش جدید',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const TransactionFormScreen()),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              children: [
                const PageHeader(
                  title: 'تراکنش‌ها',
                  subtitle: 'مدیریت مالی',
                  icon: Icons.receipt_long_outlined,
                ),
                AppCard(
                  radius: 18,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 20,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int?>(
                            isExpanded: true,
                            borderRadius: BorderRadius.circular(18),
                            icon: const Icon(Icons.keyboard_arrow_down),
                            value: accountNames.containsKey(filter.accountId)
                                ? filter.accountId
                                : null,
                            items: [
                              const DropdownMenuItem(
                                value: null,
                                child: Text('همه حساب‌ها'),
                              ),
                              for (final a in accounts)
                                DropdownMenuItem(
                                  value: a.id,
                                  child: Text(
                                    a.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                            onChanged: (value) =>
                                ref
                                    .read(transactionFilterProvider.notifier)
                                    .state = filter.copyWith(
                                  accountId: Value(value),
                                ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: transactionsAsync.when(
              data: (transactions) {
                if (transactions.isEmpty) {
                  return const EmptyState(
                    'تراکنشی ثبت نشده است',
                    icon: Icons.receipt_long_outlined,
                  );
                }
                final groups = _groupByDay(transactions);
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  itemCount: groups.length,
                  itemBuilder: (context, index) {
                    final group = groups[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
                          child: Text(
                            formatDayLabel(group.first.date),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        AppListCard(
                          children: [
                            for (final entry in group)
                              EntryTile(
                                entry: entry,
                                accountNames: accountNames,
                                categories: categories,
                              ),
                          ],
                        ),
                      ],
                    );
                  },
                );
              },
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(error),
            ),
          ),
        ],
      ),
    );
  }
}
