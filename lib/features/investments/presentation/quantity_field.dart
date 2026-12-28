import 'package:flutter/material.dart';

import '../../../core/database/database.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/latin_digits.dart';
import '../domain/quantity.dart';
import 'labels.dart';

String? validateAmount(String? value) {
  if (value == null || value.trim().isEmpty) return 'مبلغ را وارد کنید';
  final amount = parseAmount(value);
  if (amount == null) return 'عدد معتبر وارد کنید';
  return amount <= 0 ? 'مبلغ باید بزرگتر از صفر باشد' : null;
}

/// What is stored for the typed [text]: soot for gold, else the number
/// itself. Null when the text is not a quantity of this kind.
double? storedQuantity(
  InvestmentKind kind,
  String text, {
  required bool grams,
}) {
  final value = parseQuantity(text);
  if (value == null) return null;
  if (isGold(kind)) return wholeQuantity(grams ? value * 1000 : value);
  return kind == InvestmentKind.coin ? wholeQuantity(value) : value;
}

/// A stored quantity as it would be typed.
String quantityInput(
  InvestmentKind kind,
  double quantity, {
  required bool grams,
}) =>
    formatQuantity(isGold(kind) && grams ? quantity / 1000 : quantity)
        .replaceAll(',', '');

/// How much of something; for gold it also asks in grams or soot.
class QuantityField extends StatelessWidget {
  const QuantityField({
    super.key,
    required this.kind,
    required this.controller,
    required this.label,
    this.grams = true,
    this.onUnit,
    this.required = false,
    this.helperText,
    this.check,
  });

  final InvestmentKind kind;
  final TextEditingController controller;
  final String label;
  final bool grams;

  /// Given for gold only.
  final ValueChanged<bool>? onUnit;
  final bool required;
  final String? helperText;

  /// A further rule for a valid stored quantity.
  final String? Function(double)? check;

  String? _validate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'مقدار را وارد کنید' : null;
    }
    if (parseQuantity(value) == null) return 'عدد معتبر وارد کنید';
    final stored = storedQuantity(kind, value, grams: grams);
    if (stored != null) return check?.call(stored);
    return isGold(kind)
        ? 'وزن را دقیق‌تر از سوت ننویسید'
        : 'تعداد باید عدد کامل باشد';
  }

  @override
  Widget build(BuildContext context) {
    final field = TextFormField(
      inputFormatters: latinDigits,
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        helperMaxLines: 3,
        errorMaxLines: 3,
      ),
      validator: _validate,
    );
    final unit = onUnit;
    if (unit == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        field,
        const SizedBox(height: 8),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: true, label: Text('گرم')),
            ButtonSegment(value: false, label: Text('سوت')),
          ],
          selected: {grams},
          onSelectionChanged: (selection) => unit(selection.first),
        ),
      ],
    );
  }
}
