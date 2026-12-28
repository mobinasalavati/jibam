import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/fold_name.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../../core/widgets/latin_digits.dart';
import '../../../core/widgets/state_views.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import '../../investments/presentation/labels.dart';
import '../../transactions/presentation/providers/transactions_provider.dart';

/// Whether [entry] can be named as the gift with [giftId]: an expense of
/// mine that nothing else made or pays off.
bool canBeGift(TransactionEntry entry, int? giftId) =>
    entry.type == TransactionType.expense &&
    entry.outingId == null &&
    entry.debtId == null &&
    (entry.giftId == null || entry.giftId == giftId);

/// What the expense is called: what was bought, else its category.
String expenseTitle(TransactionEntry entry, Map<int, Category> categories) =>
    entry.note.isNotEmpty
    ? entry.note
    : categories[entry.categoryId]?.name ?? 'بدون دسته';

/// Returns the expense that was tapped.
class ExpensePickerScreen extends ConsumerStatefulWidget {
  const ExpensePickerScreen({super.key, this.giftId});
  final int? giftId;

  @override
  ConsumerState<ExpensePickerScreen> createState() =>
      _ExpensePickerScreenState();
}

class _ExpensePickerScreenState extends ConsumerState<ExpensePickerScreen> {
  var _search = '';

  @override
  Widget build(BuildContext context) {
    final entries = ref.watch(allTransactionsProvider);
    final categories = {
      for (final c
          in ref.watch(allCategoriesProvider).value ?? const <Category>[])
        c.id: c,
    };
    return HiddenAmounts(
      hidden: ref.watch(hideAmountsProvider),
      child: AppScaffold(
        appBar: AppBar(title: const Text('کدام خرید؟')),
        body: entries.when(
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(error),
          data: (all) => _body(all, categories),
        ),
      ),
    );
  }

  Widget _body(List<TransactionEntry> all, Map<int, Category> categories) {
    final sought = foldName(_search);
    final found = [
      for (final e in all)
        if (canBeGift(e, widget.giftId) &&
            foldName(expenseTitle(e, categories)).contains(sought))
          e,
    ]..sort((a, b) => b.date.compareTo(a.date));
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            inputFormatters: latinDigits,
            decoration: const InputDecoration(
              labelText: 'جست‌وجو',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) => setState(() => _search = value),
          ),
        ),
        Expanded(
          child: found.isEmpty
              ? const EmptyState(
                  'خریدی پیدا نشد. اول آن را در تراکنش‌ها ثبت کن.',
                  icon: Icons.receipt_long_outlined,
                )
              : ListView.builder(
                  itemCount: found.length,
                  itemBuilder: (context, index) {
                    final e = found[index];
                    return ListTile(
                      title: Text(expenseTitle(e, categories)),
                      subtitle: Text(
                        '${formatJalaliDate(e.date)} · '
                        '${maskable(context, formatToman(e.amount))}',
                      ),
                      onTap: () => Navigator.of(context).pop(e),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
