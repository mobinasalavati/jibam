import 'package:flutter/material.dart';

import '../../../core/database/database.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/latin_digits.dart';
import '../../investments/presentation/coin_fields.dart';
import '../../investments/presentation/quantity_field.dart';
import '../domain/received_kind.dart';

const receivedKindNames = {
  ReceivedKind.item: 'وسیله',
  ReceivedKind.coin: 'سکه',
  ReceivedKind.gold: 'طلا',
  ReceivedKind.cash: 'پول نقد',
};

/// What was received; which fields show depends on [kind].
class ReceivedFields extends StatelessWidget {
  const ReceivedFields({
    super.key,
    required this.kind,
    required this.what,
    required this.amount,
    required this.quantity,
    required this.coinType,
    required this.onCoinType,
    required this.coinSoot,
    required this.goldKind,
    required this.onGoldKind,
    required this.grams,
    required this.onGrams,
    required this.toInvestments,
    required this.onToInvestments,
  });

  final ReceivedKind kind;
  final TextEditingController what;
  final TextEditingController amount;
  final TextEditingController quantity;
  final CoinType? coinType;
  final ValueChanged<CoinType?> onCoinType;
  final TextEditingController coinSoot;
  final InvestmentKind goldKind;
  final ValueChanged<InvestmentKind> onGoldKind;
  final bool grams;
  final ValueChanged<bool> onGrams;
  final bool toInvestments;
  final ValueChanged<bool> onToInvestments;

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    final item = kind == ReceivedKind.item;
    final title = TextFormField(
      inputFormatters: latinDigits,
      key: const ValueKey('what'),
      controller: what,
      decoration: InputDecoration(labelText: item ? 'چی؟' : 'چی؟ (اختیاری)'),
      validator: (value) =>
          item && (value ?? '').trim().isEmpty ? 'بنویسید چی بود' : null,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (kind == ReceivedKind.coin) ...[
          CoinFields(type: coinType, onType: onCoinType, soot: coinSoot),
          gap,
          QuantityField(
            kind: InvestmentKind.coin,
            controller: quantity,
            label: 'تعداد',
            required: true,
          ),
          gap,
        ],
        if (kind == ReceivedKind.gold) ...[
          SegmentedButton<InvestmentKind>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: InvestmentKind.goldMelted,
                label: Text('آب‌شده'),
              ),
              ButtonSegment(
                value: InvestmentKind.goldJewelry,
                label: Text('زینتی'),
              ),
            ],
            selected: {goldKind},
            onSelectionChanged: (value) => onGoldKind(value.single),
          ),
          gap,
          QuantityField(
            kind: goldKind,
            controller: quantity,
            label: 'وزن',
            required: true,
            grams: grams,
            onUnit: onGrams,
          ),
          gap,
        ],
        if (kind == ReceivedKind.cash) ...[
          AmountField(
            controller: amount,
            label: 'مبلغ',
            validator: validateAmount,
            helperText: 'اگر قبلاً در درآمد ثبتش کرده‌ای، اول آن را حذف کن.',
          ),
          gap,
        ],
        title,
        if (kind == ReceivedKind.coin || kind == ReceivedKind.gold) ...[
          gap,
          AmountField(
            controller: amount,
            label: 'ارزش آن روز (اختیاری)',
            validator: (value) => (value ?? '').trim().isEmpty
                ? null
                : validateAmount(value),
            helperText: 'خالی یعنی صفر در جمع سرمایه',
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('به سرمایه‌ام اضافه شود'),
            subtitle: const Text(
              'اگر قبلاً در سرمایه ثبتش کرده‌ای، این کلید را خاموش کن.',
            ),
            value: toInvestments,
            onChanged: onToInvestments,
          ),
        ],
      ],
    );
  }
}
