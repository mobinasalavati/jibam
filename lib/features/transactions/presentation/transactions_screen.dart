import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/currency_format.dart';
import '../../../core/database/database.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/digit_normalizer.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../../../core/widgets/latin_digits.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import '../../import/domain/entry_import.dart' show foldName;
import '../data/transaction_repository.dart';
import 'entry_tile.dart';
import 'providers/transactions_provider.dart';
import 'transaction_form_screen.dart';
import '../../../core/widgets/help_button.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  /// Null while the search field is closed.
  String? _query;

  /// Matches the category, the note or the amount.
  bool _matches(TransactionEntry entry, Map<int, Category> categories) {
    final query = foldName(normalizeDigits(_query ?? '')).replaceAll(',', '');
    if (query.isEmpty) return true;
    return [
      categories[entry.categoryId]?.name ?? '',
      entry.note,
      formatNumber(entry.amount).replaceAll(',', ''),
    ].any((text) => foldName(normalizeDigits(text)).contains(query));
  }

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
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(filteredTransactionsProvider);
    final categoriesAsync = ref.watch(allCategoriesProvider);
    final filter = ref.watch(transactionFilterProvider);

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
                PageHeader(
                  title: 'تراکنش‌ها',
                  actions: const [
                    HelpHeaderButton(HelpTopic.transactions),
                    SizedBox(width: 8),
                  ],
                  subtitle: 'مدیریت مالی',
                  icon: _query == null ? Icons.search : Icons.close,
                  tooltip: _query == null ? 'جستجو' : 'بستن جستجو',
                  onPressed: () =>
                      setState(() => _query = _query == null ? '' : null),
                ),
                if (_query != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TextField(
                      inputFormatters: latinDigits,
                      autofocus: true,
                      decoration: const InputDecoration(
                        labelText: 'جستجو در دسته، یادداشت یا مبلغ',
                      ),
                      onChanged: (value) => setState(() => _query = value),
                    ),
                  ),
                _DateRangeRow(filter: filter),
              ],
            ),
          ),
          Expanded(
            child: transactionsAsync.when(
              data: (all) {
                final transactions = [
                  for (final entry in all)
                    if (_matches(entry, categories)) entry,
                ];
                if (transactions.isEmpty) {
                  return EmptyState(
                    all.isEmpty ? 'تراکنشی ثبت نشده است' : 'چیزی پیدا نشد',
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
                            style: TextStyle(
                              fontSize: 12,
                              color: context.palette.textMuted,
                            ),
                          ),
                        ),
                        AppListCard(
                          children: [
                            for (final entry in group)
                              EntryTile(entry: entry, categories: categories),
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

    Widget button(
      String label,
      DateTime? value,
      ValueChanged<DateTime> onPick,
    ) {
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
