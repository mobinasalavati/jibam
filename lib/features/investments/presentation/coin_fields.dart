import 'package:flutter/material.dart';

import '../../../core/database/database.dart';
import '../../../core/widgets/latin_digits.dart';
import '../domain/quantity.dart';
import 'labels.dart';

/// Which coin, and for a parsian one how heavy.
class CoinFields extends StatelessWidget {
  const CoinFields({
    super.key,
    required this.type,
    required this.onType,
    required this.soot,
  });

  final CoinType? type;
  final ValueChanged<CoinType?> onType;
  final TextEditingController soot;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<CoinType>(
          initialValue: type,
          isExpanded: true,
          borderRadius: BorderRadius.circular(16),
          decoration: const InputDecoration(labelText: 'نوع سکه'),
          items: [
            for (final type in CoinType.values)
              DropdownMenuItem(value: type, child: Text(coinName(type))),
          ],
          onChanged: onType,
          validator: (value) =>
              value == null ? 'نوع سکه را انتخاب کنید' : null,
        ),
        if (type == CoinType.parsian) ...[
          const SizedBox(height: 16),
          TextFormField(
            inputFormatters: latinDigits,
            controller: soot,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'وزن سکه (سوت)'),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'وزن سکه را بنویسید';
              }
              final soot = parseQuantity(value);
              return soot == null || wholeQuantity(soot) == null
                  ? 'عدد کامل بنویسید'
                  : null;
            },
          ),
        ],
      ],
    );
  }
}
