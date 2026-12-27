import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/currency_format.dart';
import '../utils/digit_normalizer.dart';

/// The number in an [AmountField]'s text, or null when there is none.
int? parseAmount(String text) =>
    int.tryParse(normalizeDigits(text).replaceAll(',', '').trim());

/// Shows the typed digits as Latin ones in groups of three.
class ThousandsFormatter extends TextInputFormatter {
  const ThousandsFormatter();

  /// More digits than an amount of money can have.
  static const _maxDigits = 15;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = normalizeDigits(newValue.text);
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > _maxDigits) return oldValue;
    final sign = text.trimLeft().startsWith('-') ? '-' : '';
    final formatted = digits.isEmpty
        ? sign
        : '$sign${formatNumber(int.parse(digits))}';

    // The cursor stays after the same number of digits.
    final end = newValue.selection.end.clamp(0, text.length);
    var before = text
        .substring(0, end)
        .replaceAll(RegExp(r'[^0-9]'), '')
        .length;
    var cursor = sign.length;
    while (cursor < formatted.length && before > 0) {
      if (formatted[cursor] != ',') before--;
      cursor++;
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}

/// A field for a sum of money in Toman.
class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    required this.label,
    this.validator,
    this.helperText,
    this.enabled,
    this.focusNode,
    this.onChanged,
  });
  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final String? helperText;
  final bool? enabled;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      focusNode: focusNode,
      onChanged: onChanged,
      keyboardType: TextInputType.number,
      inputFormatters: const [ThousandsFormatter()],
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        labelText: label,
        // Kept up so that the example and the unit show before typing.
        floatingLabelBehavior: FloatingLabelBehavior.always,
        hintText: '0',
        hintTextDirection: TextDirection.ltr,
        hintStyle: TextStyle(
          color: Theme.of(context).hintColor.withValues(alpha: 0.4),
        ),
        suffixText: 'تومان',
        helperText: helperText,
        helperMaxLines: 3,
      ),
      validator: validator,
    );
  }
}
