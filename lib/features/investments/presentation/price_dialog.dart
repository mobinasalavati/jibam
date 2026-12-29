import 'package:flutter/material.dart';

import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../data/price_repository.dart';
import '../domain/holdings.dart';
import '../domain/valuation.dart';
import 'labels.dart';

/// Asks today's price of one unit of [holding], or takes it away.
Future<void> showPriceDialog(
  BuildContext context,
  PriceRepository repository,
  Holding holding, {
  required String title,
  required DateTime today,
  required bool hidden,
  int? current,
}) => showDialog<void>(
  context: context,
  // A dialog opens outside the page's own [HiddenAmounts].
  builder: (_) => HiddenAmounts(
    hidden: hidden,
    child: _PriceDialog(repository, holding, title, today, current),
  ),
);

class _PriceDialog extends StatefulWidget {
  const _PriceDialog(
    this.repository,
    this.holding,
    this.title,
    this.today,
    this.current,
  );
  final PriceRepository repository;
  final Holding holding;
  final String title;
  final DateTime today;
  final int? current;

  @override
  State<_PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends State<_PriceDialog> {
  late final _price = TextEditingController(
    text: widget.current == null ? '' : formatNumber(widget.current!),
  );
  final _formKey = GlobalKey<FormState>();

  String get _key => priceKey(widget.holding.item);

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  int? get _worth {
    final price = parseAmount(_price.text);
    return price == null || price <= 0
        ? null
        : worthOf(widget.holding.item, widget.holding.quantity, price);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (farFromCost(_worth!, widget.holding.cost) && !await _confirm()) return;
    if (!mounted) return;
    final navigator = Navigator.of(context);
    await widget.repository.save(
      _key,
      parseAmount(_price.text)!,
      widget.today,
    );
    navigator.pop();
  }

  Future<bool> _confirm() async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: const Text(
            'این ارزش خیلی با پول خرید فرق دارد. شاید ریال به‌جای تومان '
            'نوشته شده؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('اصلاح می‌کنم'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('درست است'),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _remove() async {
    final navigator = Navigator.of(context);
    await widget.repository.remove(_key);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final gold = isGold(widget.holding.item.kind);
    final worth = _worth;
    return AlertDialog(
      title: Text(widget.title),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AmountField(
              controller: _price,
              label: gold ? 'قیمت هر گرم' : 'قیمت هر واحد',
              helperText: gold ? 'قیمتی که طلافروش می‌خرد، بدون اجرت' : null,
              onChanged: (_) => setState(() {}),
              validator: (_) => (parseAmount(_price.text) ?? 0) > 0
                  ? null
                  : 'مبلغ باید بزرگتر از صفر باشد',
            ),
            if (worth != null) ...[
              const SizedBox(height: 8),
              Text('ارزش: ${maskable(context, formatToman(worth))}'),
            ],
          ],
        ),
      ),
      actions: [
        if (widget.current != null)
          TextButton(onPressed: _remove, child: const Text('حذف قیمت')),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('انصراف'),
        ),
        TextButton(onPressed: _save, child: const Text('ذخیره')),
      ],
    );
  }
}
