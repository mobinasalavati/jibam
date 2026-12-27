import '../../../core/utils/digit_normalizer.dart';

/// A positive number as the user typed it, or null. A comma is not accepted:
/// it could be meant as the decimal point or as a thousands separator.
double? parseQuantity(String text) {
  final clean = normalizeDigits(text)
      .replaceAll('٫', '.')
      .replaceAll(RegExp(r'[\s٬\u200c-\u200f]'), '');
  final value = double.tryParse(clean);
  return value == null || !value.isFinite || value <= 0 ? null : value;
}

/// [value] as a whole number, or null when it has a real fraction.
double? wholeQuantity(double value) {
  final rounded = value.roundToDouble();
  return (value - rounded).abs() <= 1e-6 && rounded > 0 ? rounded : null;
}
