import 'package:flutter/material.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/transaction_tile.dart';
import 'investment_form_screen.dart';
import 'labels.dart';
import 'sale_form_screen.dart';

/// A purchase or a sale as a tappable row that opens its edit form. Money
/// going in shows like an expense and money coming back like income.
class InvestmentTile extends StatelessWidget {
  const InvestmentTile.purchase(
    Investment this.purchase, {
    super.key,
    this.dayLabel,
  }) : sale = null;
  const InvestmentTile.sale(
    InvestmentSale this.sale, {
    super.key,
    this.dayLabel,
  }) : purchase = null;

  final Investment? purchase;
  final InvestmentSale? sale;

  /// Shown instead of the Jalali date.
  final String? dayLabel;

  @override
  Widget build(BuildContext context) {
    final p = purchase;
    final s = sale;
    final kind = p?.kind ?? s!.kind;
    final label = itemLabel(
      kind,
      p?.coinType ?? s?.coinType,
      p?.coinSoot ?? s?.coinSoot,
      p?.name ?? s!.name,
    );
    final quantity = p == null ? s!.quantity : p.quantity;
    final note = p?.note ?? s!.note;
    final word = p != null ? 'خرید' : 'فروش';
    final amountOf = quantity == null
        ? null
        : maskable(context, quantityText(kind, quantity));
    return TransactionTile(
      type: p != null ? TransactionType.expense : TransactionType.income,
      amount: p?.amount ?? s!.amount,
      iconKey: isNamed(kind) ? 'salary' : 'gold',
      title: note.isNotEmpty ? note : '$word $label',
      titleLines: 2,
      // Without a note the title already says what it is.
      details: [
        note.isNotEmpty
            ? '$word: ${[label, ?amountOf].join(' · ')}'
            : amountOf ?? '',
        dayLabel ?? formatJalaliDate(p?.date ?? s!.date),
      ],
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => p != null
              ? InvestmentFormScreen(purchase: p)
              : SaleFormScreen(sale: s),
        ),
      ),
    );
  }
}
