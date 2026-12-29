import 'package:flutter/material.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../investments/presentation/labels.dart';
import '../domain/goal_math.dart';

/// How near a goal is and about when it is reached.
class GoalCard extends StatelessWidget {
  const GoalCard({
    super.key,
    required this.goal,
    required this.monthly,
    required this.today,
    required this.onTap,
    required this.onBought,
  });

  /// With the investments counted in its saved amount.
  final Goal goal;

  /// Null while it is loading.
  final int? monthly;
  final DateTime today;
  final VoidCallback onTap;
  final VoidCallback onBought;

  String? get _when {
    if (isReached(goal)) return 'رسیدی';
    final saving = monthly;
    if (saving == null) return null;
    if (saving <= 0) return 'پس‌انداز ماهانه را بنویس';
    final month = reachMonth(goal, saving, today);
    return month == null ? null : 'حدود ${month.name} ${month.year}';
  }

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(fontSize: 12, color: context.palette.textMuted);
    final hidden = HiddenAmounts.of(context);
    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      goal.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  for (var k = 0; k < goal.stars; k++)
                    Icon(Icons.star, size: 16, color: context.palette.primary),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: hidden ? 0 : percentOf(goal) / 100,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                      color: context.palette.primary,
                      backgroundColor: context.palette.divider,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(maskable(context, '${percentOf(goal)}%')),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                maskable(
                  context,
                  '${formatToman(goal.savedAmount)} از '
                  '${formatToman(goal.targetAmount)}',
                ),
                style: muted,
              ),
              if (_when case final text?)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    text,
                    style: TextStyle(
                      color: context.palette.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (goal.savedAmount > 0 && !goal.countsInvestments)
                Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    'سرمایه برای این هدف حساب نمی‌شود؛ اگر پس‌انداز '
                    'نوشته‌شده همان طلاست، آن را پاک و کلید را روشن کن.',
                    style: muted,
                  ),
                ),
              const SizedBox(height: 8),
              OutlinedButton(onPressed: onBought, child: const Text('خریدم')),
            ],
          ),
        ),
      ),
    );
  }
}
