import 'package:flutter/material.dart';

import '../../../core/database/database.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../gifts/presentation/gift_form_screen.dart';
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
      // An outing's or a bought gift's expense is changed only through it.
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => switch ((entry.outingId, entry.giftId)) {
            (final id?, _) => OutingScreen(id),
            (_, final id?) => GiftLink(id, entry),
            _ => TransactionFormScreen(entry: entry),
          },
        ),
      ),
    );
  }
}
