import 'package:flutter/material.dart';

import '../../../core/database/database.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../outings/presentation/outing_screen.dart';
import 'transaction_form_screen.dart';

/// A stored transaction as a tappable row that opens its edit form.
class EntryTile extends StatelessWidget {
  const EntryTile({
    super.key,
    required this.entry,
    required this.categories,
    this.dayLabel,
  });

  final TransactionEntry entry;
  final Map<int, Category> categories;

  /// Shown first when the list is not already grouped by day.
  final String? dayLabel;

  @override
  Widget build(BuildContext context) {
    final isTransfer = entry.type == TransactionType.transfer;
    final category = categories[entry.categoryId];
    final name = isTransfer ? 'انتقال' : category?.name ?? 'بدون دسته';
    final hasNote = entry.note.isNotEmpty;
    return TransactionTile(
      type: entry.type,
      amount: entry.amount,
      iconKey: category?.icon,
      // What was bought says more than its category, which the icon shows too.
      title: hasNote ? entry.note : name,
      details: [?dayLabel, if (hasNote) name],
      // An outing's expense is changed only through the outing.
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => switch (entry.outingId) {
            final id? => OutingScreen(id),
            null => TransactionFormScreen(entry: entry),
          },
        ),
      ),
    );
  }
}
