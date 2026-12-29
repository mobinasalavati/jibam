import 'package:flutter/material.dart';

import '../database/database.dart';
import '../theme/app_palette.dart';
import '../utils/category_icons.dart';
import '../utils/transaction_display.dart';
import 'amount_text.dart';
import 'icon_box.dart';

/// One transaction (or recurring rule): icon, title and details, amount.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.type,
    required this.amount,
    required this.title,
    required this.details,
    this.iconKey,
    this.onTap,
    this.titleLines = 1,
  });

  final TransactionType type;
  final int amount;
  final String title;

  /// Lines under the title; empty ones are skipped.
  final List<String> details;

  /// The category's icon key; ignored for transfers.
  final String? iconKey;
  final VoidCallback? onTap;
  final int titleLines;

  @override
  Widget build(BuildContext context) {
    final icon = type == TransactionType.transfer
        ? Icons.swap_horiz
        : iconForCategory(iconKey ?? 'other');
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            switch (type) {
              TransactionType.income => IconBox.income(icon),
              TransactionType.expense => IconBox.expense(icon),
              TransactionType.transfer => IconBox(icon),
            },
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: titleLines,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  for (final line in details)
                    if (line.isNotEmpty)
                      Text(
                        line,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: context.palette.textMuted,
                        ),
                      ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: AmountText(
                amount,
                sign: transactionAmountSign(type),
                color: transactionAmountColor(type, context.palette),
                fontSize: 13,
                alignment: AlignmentDirectional.centerEnd,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
