import 'package:flutter/material.dart';

import '../utils/currency_format.dart';
import 'hidden_amounts.dart';

/// A Toman amount on one line that shrinks rather than wraps or clips.
/// The signed number is laid out left-to-right so the sign stays in front of
/// it inside right-to-left text.
class AmountText extends StatelessWidget {
  const AmountText(
    this.amount, {
    super.key,
    this.sign = '',
    this.color,
    this.fontSize = 14,
    this.showUnit = true,
    this.alignment = AlignmentDirectional.centerStart,
  });

  final int amount;

  /// `+` or `-`; a negative [amount] gets its `-` on its own.
  final String sign;
  final Color? color;
  final double fontSize;
  final bool showUnit;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final hidden = HiddenAmounts.of(context);
    final prefix = amount < 0 ? '-' : sign;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            hidden
                ? HiddenAmounts.mask
                : '$prefix${formatNumber(amount.abs())}',
            textDirection: TextDirection.ltr,
            style: TextStyle(
              color: color,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (showUnit) ...[
            const SizedBox(width: 4),
            Text(
              currencyUnit.label,
              style: TextStyle(color: color, fontSize: fontSize * 0.7),
            ),
          ],
        ],
      ),
    );
  }
}
