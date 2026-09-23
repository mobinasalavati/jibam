import 'package:financial_management/core/utils/date_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('zero-pads single-digit month and day', () {
    expect(formatDate(DateTime(2026, 9, 3)), '2026/09/03');
  });

  test('leaves double-digit month and day unpadded', () {
    expect(formatDate(DateTime(2026, 12, 25)), '2026/12/25');
  });
}
