import 'package:flutter/material.dart';

import '../../../core/database/database.dart';
import '../../../core/widgets/transaction_tile.dart';
import 'transaction_form_screen.dart';

/// A stored transaction as a tappable row that opens its edit form.
class EntryTile extends StatelessWidget {
  const EntryTile({
    super.key,
    required this.entry,
    required this.accountNames,
    required this.categories,
    this.dayLabel,
  });

  final TransactionEntry entry;
  final Map<int, String> accountNames;
  final Map<int, Category> categories;

  /// Shown first when the list is not already grouped by day.
  final String? dayLabel;

  @override
  Widget build(BuildContext context) {
    final isTransfer = entry.type == TransactionType.transfer;
    final category = categories[entry.categoryId];
    final accountName = accountNames[entry.accountId] ?? '';
    final where = isTransfer
        ? 'از $accountName به ${accountNames[entry.toAccountId] ?? ''}'
        : accountName;
    return TransactionTile(
      type: entry.type,
      amount: entry.amount,
      iconKey: category?.icon,
      title: isTransfer ? 'انتقال' : category?.name ?? 'بدون دسته',
      details: [
        [?dayLabel, where].join(' · '),
        entry.note,
      ],
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => TransactionFormScreen(entry: entry)),
      ),
    );
  }
}
