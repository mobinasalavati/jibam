import 'package:flutter/material.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/transaction_tile.dart';
import 'investment_form_screen.dart';
import 'labels.dart';
import 'sale_form_screen.dart';
import 'top_up_form_screen.dart';

/// A purchase or a sale as a tappable row that opens its edit form. Money
/// going in shows like an expense and money coming back like income.
class InvestmentTile extends StatelessWidget {
  const InvestmentTile.purchase(
    Investment this.purchase, {
    super.key,
    this.dayLabel,
    this.counted,
    this.mark = false,
  }) : sale = null,
       payment = null,
       topUp = null,
       onPayment = null;
  const InvestmentTile.sale(
    InvestmentSale this.sale, {
    super.key,
    this.dayLabel,
    this.mark = false,
  }) : purchase = null,
       counted = null,
       payment = null,
       topUp = null,
       onPayment = null;

  /// More money paid later for [purchase].
  const InvestmentTile.topUp(
    InvestmentTopUp this.topUp,
    Investment this.purchase, {
    super.key,
    this.dayLabel,
    this.mark = false,
  }) : sale = null,
       counted = null,
       payment = null,
       onPayment = null;

  /// A later payment for an investment bought in installments.
  const InvestmentTile.installment(
    InvestmentPayment this.payment,
    Investment this.purchase, {
    super.key,
    this.dayLabel,
    this.onPayment,
    this.mark = false,
  }) : sale = null,
       topUp = null,
       counted = null;

  final Investment? purchase;
  final InvestmentSale? sale;

  final InvestmentPayment? payment;
  final VoidCallback? onPayment;
  final InvestmentTopUp? topUp;

  /// Shown instead of the price, when only that much of it was paid.
  final int? counted;

  /// Shown instead of the Jalali date.
  final String? dayLabel;

  /// Says «سرمایه», for lists that hold other rows too.
  final bool mark;

  List<String> _details(List<String> lines) => [
    if (!mark)
      ...lines
    else ...[
      lines.first.isEmpty ? 'سرمایه' : 'سرمایه · ${lines.first}',
      ...lines.skip(1),
    ],
  ];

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
    final paid = payment;
    if (paid != null) {
      return TransactionTile(
        type: TransactionType.expense,
        amount: paid.amount,
        iconKey: isNamed(kind) ? 'salary' : 'gold',
        title: 'قسط $label',
        titleLines: 2,
        details: _details([
          paid.note == label ? '' : paid.note,
          dayLabel ?? formatJalaliDate(paid.date),
        ]),
        onTap: onPayment,
      );
    }
    final added = topUp;
    if (added != null) {
      final weight = added.quantity;
      return TransactionTile(
        type: TransactionType.expense,
        amount: added.amount,
        iconKey: isNamed(kind) ? 'salary' : 'gold',
        title: 'پول اضافه',
        details: _details([
          [
            p!.note.isNotEmpty ? p.note : label,
            if (weight != null) maskable(context, quantityText(kind, weight)),
          ].join(' · '),
          dayLabel ?? formatJalaliDate(added.date),
        ]),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => TopUpFormScreen(purchase: p, topUp: added),
          ),
        ),
      );
    }
    final quantity = p == null ? s!.quantity : p.quantity;
    final note = p?.note ?? s!.note;
    final word = p != null ? 'خرید' : 'فروش';
    final amountOf = quantity == null
        ? null
        : maskable(context, quantityText(kind, quantity));
    return TransactionTile(
      type: p != null ? TransactionType.expense : TransactionType.income,
      amount: counted ?? p?.amount ?? s!.amount,
      iconKey: isNamed(kind) ? 'salary' : 'gold',
      title: note.isNotEmpty ? note : '$word $label',
      titleLines: 2,
      // Without a note the title already says what it is.
      details: _details([
        note.isNotEmpty
            ? '$word: ${[label, ?amountOf].join(' · ')}'
            : amountOf ?? '',
        dayLabel ?? formatJalaliDate(p?.date ?? s!.date),
        p?.description ?? s?.description ?? '',
      ]),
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
