import '../../../core/calendar/jalali_month.dart';
import '../../../core/utils/currency_format.dart';
import 'budget_status.dart';
import 'goal_math.dart';

/// The warning for one category; null while it is within its limit.
String? categoryMessage(
  BudgetStatus status, {
  required String categoryName,
  required JalaliMonth month,
}) => switch (status.level) {
  BudgetLevel.ok => null,
  BudgetLevel.notice =>
    '«$categoryName» به ${status.spent * 100 ~/ status.limit}٪ سقف '
        '${month.name} رسیده است.',
  BudgetLevel.over =>
    '«$categoryName» در ${month.name}، '
        '${formatToman(status.spent - status.limit)} از سقف بیشتر شده است.',
};

/// What the overspend of all categories means for the goals.
String? impactMessage({required int overspend, required int requiredMonthly}) {
  final days = overspendDays(overspend, requiredMonthly);
  if (days == null) return null;
  return 'اضافه‌خرج این ماه (همه‌ی دسته‌ها) معادل حدود $days روز '
      'پس‌انداز لازم است.';
}
