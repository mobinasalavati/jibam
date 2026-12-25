import 'package:financial_management/core/finance/finance_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('whole percentages always add up to 100', () {
    expect(calculatePercentages([1, 1, 1]), [34, 33, 33]);
    expect(calculatePercentages([40, 28, 18, 14]), [40, 28, 18, 14]);
    expect(calculatePercentages([2, 1]), [67, 33]);
  });

  test('an empty or all-zero list has no shares', () {
    expect(calculatePercentages([]), isEmpty);
    expect(calculatePercentages([0, 0]), [0, 0]);
  });
}
