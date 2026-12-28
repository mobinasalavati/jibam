import 'package:flutter/material.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../domain/limit_suggestion.dart';

/// The suggested limits with the reasons for them; [onAccept] is offered only
/// when there is something to accept.
class SuggestionCard extends StatelessWidget {
  const SuggestionCard({
    super.key,
    required this.suggestion,
    required this.categoryNames,
    required this.goals,
    required this.onAccept,
  });

  final LimitSuggestion suggestion;
  final Map<int, String> categoryNames;
  final List<Goal> goals;
  final VoidCallback onAccept;

  List<String> get _explanations => [
    ...switch (suggestion.status) {
      SuggestionStatus.noCompleteMonth => const [
        'برای پیشنهاد، دست‌کم یک ماه کامل داده لازم است.',
      ],
      SuggestionStatus.noIncome => const [
        'درآمدی ثبت نشده؛ پیشنهادها فقط میانگین خرج شماست.',
      ],
      SuggestionStatus.noActiveGoal => const [
        'هدف فعالی ندارید؛ پیشنهادها میانگین خرج شماست.',
      ],
      SuggestionStatus.reachable => const ['با این سقف‌ها به هدف‌ها می‌رسید.'],
      SuggestionStatus.unreachable => const [
        'با کم کردن حداکثر 30٪ هم هدف تا تاریخ خودش نمی‌رسد.',
      ],
    },
    if (suggestion.spendingExceedsIncome) 'خرج شما از درآمد بیشتر است.',
    for (final goal in goals)
      if (suggestion.achievable[goal.id] case final month?)
        '«${goal.name}» با این وضع در ${month.name} ${month.year} '
            'دست‌یافتنی است.',
    if (suggestion.noAchievableDate) 'با وضع فعلی تاریخی قابل محاسبه نیست.',
  ];

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (final MapEntry(:key, :value) in suggestion.limits.entries)
        if (categoryNames[key] case final name?) (name, value),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final text in _explanations)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                text,
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ),
          for (final (name, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                children: [Text(name), Text(formatToman(value))],
              ),
            ),
          if (rows.isNotEmpty) ...[
            const SizedBox(height: 10),
            GradientButton(label: 'پذیرفتن پیشنهاد', onPressed: onAccept),
          ],
        ],
      ),
    );
  }
}
