import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../investments/presentation/labels.dart';
import '../domain/limit_suggestion.dart';

/// The suggested limits with what they leave; [onAccept] is offered only when
/// there is something to accept.
class SuggestionCard extends StatelessWidget {
  const SuggestionCard({
    super.key,
    required this.suggestion,
    required this.monthly,
    required this.categoryNames,
    required this.onAccept,
  });

  final LimitSuggestion suggestion;
  final int monthly;
  final Map<int, String> categoryNames;
  final VoidCallback onAccept;

  String _explanation(BuildContext context) {
    String money(int amount) => maskable(context, formatToman(amount));
    return switch (suggestion.status) {
      SuggestionStatus.noCompleteMonth =>
        'برای پیشنهاد، دست‌کم یک ماه کامل داده لازم است.',
      SuggestionStatus.noIncome =>
        'درآمدی ثبت نشده؛ برای پیشنهاد سقف، درآمدت را ثبت کن.',
      SuggestionStatus.noSaving =>
        'ماهی چقدر می‌خواهی پس‌انداز کنی؟ آن را در «بودجه و هدف» بنویس.',
      SuggestionStatus.enough =>
        'با همین خرج هم می‌توانی ماهی ${money(monthly)} کنار بگذاری.',
      SuggestionStatus.reachable =>
        'با این سقف‌ها ماهی ${money(monthly)} کنار می‌ماند.',
      SuggestionStatus.short =>
        'با این سقف‌ها حدود ${money(suggestion.remains)} در ماه می‌ماند.',
    };
  }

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
          Text(
            _explanation(context),
            style: TextStyle(color: context.palette.textMuted),
          ),
          for (final (name, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                children: [
                  Text(name),
                  Text(maskable(context, formatToman(value))),
                ],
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
