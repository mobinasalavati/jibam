import 'package:financial_management/core/calendar/jalali_month.dart';
import 'package:financial_management/features/budget/domain/budget_messages.dart';
import 'package:financial_management/features/budget/domain/budget_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const month = JalaliMonth(1405, 10);

  String? message(int spent, BudgetLevel level) => categoryMessage(
    BudgetStatus(1, spent, 1000000, level),
    categoryName: 'خوراکی',
    month: month,
  );

  test('near the limit says how much of it is used', () {
    expect(
      message(859999, BudgetLevel.notice),
      '«خوراکی» به 85٪ سقف دی رسیده است.',
    );
  });

  test('over the limit says by how much', () {
    expect(
      message(1250000, BudgetLevel.over),
      '«خوراکی» در دی، 250,000 تومان از سقف بیشتر شده است.',
    );
  });

  test('within the limit there is nothing to say', () {
    expect(message(100, BudgetLevel.ok), isNull);
  });

  test('the overspend is told as days of saving', () {
    expect(
      impactMessage(overspend: 500000, requiredMonthly: 3000000),
      'اضافه‌خرج این ماه (همه‌ی دسته‌ها) معادل حدود 5 روز پس‌انداز لازم است.',
    );
  });

  test('without a required saving there is no impact line', () {
    expect(impactMessage(overspend: 500000, requiredMonthly: 0), isNull);
    expect(impactMessage(overspend: 0, requiredMonthly: 3000000), isNull);
  });
}
