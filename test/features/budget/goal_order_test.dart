import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/budget/domain/goal_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('big goals come first, then more stars, then the older', () {
    Goal goal(int id, {required bool big, required int stars}) => Goal(
      id: id,
      name: '$id',
      targetAmount: 1,
      savedAmount: 0,
      targetDate: DateTime(2027),
      countsInvestments: false,
      salePending: false,
      isBig: big,
      stars: stars,
    );
    final ordered = goalsInOrder([
      goal(1, big: false, stars: 3),
      goal(2, big: true, stars: 1),
      goal(3, big: true, stars: 3),
      goal(4, big: true, stars: 1),
      goal(5, big: false, stars: 1),
    ]);
    expect([for (final g in ordered) g.id], [3, 2, 4, 1, 5]);
  });
}
