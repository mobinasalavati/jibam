import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/time/now_provider.dart';
import '../../../core/widgets/app_card.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import '../../transactions/presentation/providers/transactions_provider.dart';
import '../domain/budget_messages.dart';
import '../domain/budget_status.dart';
import '../domain/goal_math.dart';
import 'providers/budget_provider.dart';

/// This month's limit warnings; takes no room when there are none.
class BudgetBanner extends ConsumerWidget {
  const BudgetBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(nowProvider);
    final month = JalaliMonth.of(now);
    final categories =
        ref.watch(allCategoriesProvider).value ?? const <Category>[];
    final names = {for (final c in categories) c.id: c.name};
    final statuses = budgetStatuses(
      budgets: ref.watch(budgetsProvider).value ?? const [],
      transactions: ref.watch(allTransactionsProvider).value ?? const [],
      month: month,
    );
    final messages = [
      for (final status in statuses)
        if (names[status.categoryId] case final name?)
          ?categoryMessage(status, categoryName: name, month: month),
    ];
    if (messages.isEmpty) return const SizedBox.shrink();
    final impact = impactMessage(
      overspend: totalOverspend(statuses),
      requiredMonthly: totalRequiredMonthly(
        ref.watch(countedGoalsProvider).value ?? const [],
        now,
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final message in [...messages, ?impact])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(
                  message,
                  style: const TextStyle(color: AppColors.expense),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
