import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../accounts/presentation/providers/accounts_provider.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import '../data/transaction_repository.dart';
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
                const SizedBox(height: 8),
                _DateRangeRow(filter: filter),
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

class _DateRangeRow extends ConsumerWidget {
  const _DateRangeRow({required this.filter});
  final TransactionFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final from = filter.from;
    final before = filter.before;
    // The user picks the last day to include; the filter keeps the day after.
    final to = before == null
        ? null
        : DateTime(before.year, before.month, before.day - 1);

    void apply(TransactionFilter next) =>
        ref.read(transactionFilterProvider.notifier).state = next;

    Widget button(String label, DateTime? value, ValueChanged<DateTime> onPick) {
      return Expanded(
        child: OutlinedButton(
          onPressed: () async {
            final picked = await pickJalaliDate(
              context,
              value ?? DateTime.now(),
            );
            if (picked != null) onPick(picked);
          },
          child: Text(
            value == null ? label : '$label ${formatJalaliDate(value)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      );
    }

    return Row(
      children: [
        button(
          'از تاریخ',
          from,
          (day) => apply(filter.copyWith(from: Value(day))),
        ),
        const SizedBox(width: 8),
        button(
          'تا تاریخ',
          to,
          (day) => apply(
            filter.copyWith(
              before: Value(DateTime(day.year, day.month, day.day + 1)),
            ),
          ),
        ),
        if (from != null || before != null)
          IconButton(
            tooltip: 'حذف بازه‌ی تاریخ',
            icon: const Icon(Icons.close),
            onPressed: () => apply(
              filter.copyWith(
                from: const Value(null),
                before: const Value(null),
              ),
            ),
          ),
      ],
    );
  }
}
