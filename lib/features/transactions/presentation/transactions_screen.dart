import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/currency_format.dart';
import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/time/now_provider.dart';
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
import '../../investments/domain/investment_labels.dart';
import '../../reports/domain/period_report.dart';
import '../../reports/presentation/report_entry_row.dart';
import '../domain/money_log.dart';
import 'providers/money_rows_provider.dart';
import '../data/transaction_repository.dart';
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

  bool _found(Iterable<String> texts) {
    final query = foldName(normalizeDigits(_query ?? '')).replaceAll(',', '');
    if (query.isEmpty) return true;
    return texts.any((t) => foldName(normalizeDigits(t)).contains(query));
  }

  /// A transaction by its category, note or amount; investment money by what
  /// its row says and what it is.
  bool _matches(ReportEntry row, Map<int, Category> categories) {
    final amount = formatNumber(row.amount).replaceAll(',', '');
    if (row case TransactionReportEntry(:final entry)) {
      return _found([
        categories[entry.categoryId]?.name ?? '',
        entry.note,
        amount,
      ]);
    }
    final (word, purchase) = switch (row) {
      PurchaseReportEntry(:final purchase) => ('خرید', purchase),
      InstallmentReportEntry(:final purchase) => ('قسط', purchase),
      TopUpReportEntry(:final purchase) => ('پول اضافه', purchase),
      _ => ('فروش', null),
    };
    final sale = row is SaleReportEntry ? row.sale : null;
    final kind = purchase?.kind ?? sale!.kind;
    final label = itemLabel(
      kind,
      purchase?.coinType ?? sale?.coinType,
      purchase?.coinSoot ?? sale?.coinSoot,
      purchase?.name ?? sale!.name,
    );
    return _found([
      'سرمایه',
      '$word $label',
      kindName(kind),
      purchase?.note ?? sale!.note,
      purchase?.description ?? sale?.description ?? '',
      if (row case InstallmentReportEntry(:final payment)) payment.note,
      amount,
    ]);
  }

  /// [rows] arrive newest first, so each day is one consecutive run.
  List<List<ReportEntry>> _groupByDay(List<ReportEntry> rows) {
    final groups = <List<ReportEntry>>[];
    for (final row in rows) {
      if (groups.isNotEmpty &&
          DateUtils.isSameDay(groups.last.first.date, row.date)) {
        groups.last.add(row);
      } else {
        groups.add([row]);
      }
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final rowsAsync = ref.watch(moneyRowsProvider);
    final now = ref.watch(nowProvider);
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
                        labelText: 'جستجو',
                      ),
                      onChanged: (value) => setState(() => _query = value),
                    ),
                  ),
                _DateRangeRow(filter: filter),
              ],
            ),
          ),
          Expanded(
            child: rowsAsync.when(
              data: (data) {
                // Investment money has no category or account to filter by.
                final investments =
                    filter.categoryId == null && filter.accountId == null
                    ? data.investments
                    : const <ReportEntry>[];
                final all = moneyLog(
                  data.entries,
                  investments,
                  from: filter.from,
                  before: filter.before,
                );
                final rows = [
                  for (final row in all)
                    if (_matches(row, categories)) row,
                ];
                if (rows.isEmpty) {
                  return EmptyState(
                    all.isEmpty ? 'تراکنشی ثبت نشده است' : 'چیزی پیدا نشد',
                    icon: Icons.receipt_long_outlined,
                  );
                }
                final searching = (_query ?? '').isNotEmpty;
                final month =
                    !searching && filter.from == null && filter.before == null
                    ? JalaliMonth.of(now)
                    : null;
                final totals = moneyTotals(
                  month == null
                      ? rows
                      : moneyLog(
                          data.entries,
                          investments,
                          from: month.start,
                          before: month.endExclusive,
                        ),
                );
                final groups = _groupByDay(rows);
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  itemCount: groups.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _Totals(
                        totals,
                        title: month == null ? 'جمع این فهرست' : 'این ماه',
                        searching: searching,
                      );
                    }
                    final group = groups[index - 1];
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
                            for (final row in group)
                              ReportEntryRow(
                                row,
                                categories: categories,
                                // The day is the group's heading.
                                investmentDay: '',
                                mark: true,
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

/// Where the money went: the rows' sums and what is left of the income.
class _Totals extends StatelessWidget {
  const _Totals(this.totals, {required this.title, required this.searching});
  final MoneyTotals totals;
  final String title;

  /// A search shows only part, where a difference would mean nothing.
  final bool searching;

  @override
  Widget build(BuildContext context) {
    final (:income, :expense, :invested, :sold, :left) = totals;
    final sums = [
      for (final (label, value, always) in [
        ('درآمد', income, true),
        ('خرج', expense, true),
        ('سرمایه', invested, true),
        ('فروش سرمایه', sold, false),
      ])
        if (value > 0 || (always && !searching))
          '$label: ${formatNumber(value)}',
      if (!searching)
        left < 0
            ? 'بیشتر از درآمد: ${formatNumber(-left)}'
            : 'از درآمد ماند: ${formatNumber(left)}',
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: TextStyle(fontSize: 12, color: context.palette.textMuted),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                for (final sum in sums)
                  Text(sum, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ],
        ),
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
