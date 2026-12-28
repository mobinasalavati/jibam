import 'package:flutter/services.dart';

import '../utils/digit_normalizer.dart';

/// Every text field takes this, so that a Persian keyboard writes Latin digits.
const latinDigits = [LatinDigitsFormatter()];

class LatinDigitsFormatter extends TextInputFormatter {
  const LatinDigitsFormatter();

  // One character for one, so the cursor stays where it is.
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: normalizeDigits(newValue.text));
}
