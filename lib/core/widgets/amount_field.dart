import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../utils/currency_format.dart';
import '../utils/digit_normalizer.dart';

/// The stored amount in an [AmountField]'s text, or null when there is none.
int? parseAmount(String text) => parseMoney(text);

/// Shows the typed digits as Latin ones in groups of three, with up to two
/// decimals.
class ThousandsFormatter extends TextInputFormatter {
  const ThousandsFormatter();

  /// More digits than an amount of money can have, cents included.
  static const _maxDigits = 13;

  static final _group = NumberFormat('#,###', 'en_US');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = normalizeDigits(newValue.text).replaceAll('٫', '.');
    final end = newValue.selection.end.clamp(0, text.length);
    final decimals = moneyScale > 1;
    // Some keyboards only offer a comma for the decimal point.
    if (decimals &&
        end > 0 &&
        text[end - 1] == ',' &&
        text.length == oldValue.text.length + 1 &&
        !text.contains('.')) {
      text = text.replaceRange(end - 1, end, '.');
    }

    final point = decimals ? text.indexOf('.') : -1;
    String digitsOf(String part) => part.replaceAll(RegExp(r'[^0-9]'), '');
    var digits = digitsOf(point < 0 ? text : text.substring(0, point));
    final cents = point < 0 ? '' : digitsOf(text.substring(point + 1));
    if (digits.length > _maxDigits || cents.length > 2) return oldValue;
    if (!decimals && text.contains('.')) digits = digitsOf(text);

    final sign = text.trimLeft().startsWith('-') ? '-' : '';
    var formatted = digits.isEmpty
        ? sign
        : '$sign${_group.format(int.parse(digits))}';
    var added = 0;
    if (point >= 0) {
      if (digits.isEmpty) {
        formatted = '${sign}0';
        added = 1;
      }
      formatted = '$formatted.$cents';
    }

    // The cursor stays after the same number of digits and points.
    final counted = RegExp(point < 0 ? r'[^0-9]' : r'[^0-9.]');
    var before =
        text.substring(0, end).replaceAll(counted, '').length +
        (point >= 0 && end > point ? added : 0);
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

/// A field for a sum of money.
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
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
        suffixText: currencyUnit.label,
        helperText: helperText,
        helperMaxLines: 3,
      ),
      validator: validator,
    );
  }
}
