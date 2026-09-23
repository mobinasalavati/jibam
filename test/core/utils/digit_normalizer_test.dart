import 'package:financial_management/core/utils/digit_normalizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('leaves Latin digits unchanged', () {
    expect(normalizeDigits('12345'), '12345');
  });

  test('converts Persian digits to Latin', () {
    expect(normalizeDigits('۱۲۳۴۵'), '12345');
  });

  test('converts Arabic-Indic digits to Latin', () {
    expect(normalizeDigits('١٢٣٤٥'), '12345');
  });

  test('leaves non-digit characters unchanged', () {
    expect(normalizeDigits('۱۲.۵'), '12.5');
  });
}
