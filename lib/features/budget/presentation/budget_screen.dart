import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/time/now_provider.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import '../../transactions/presentation/providers/transactions_provider.dart';
import '../domain/budget_status.dart';
import '../domain/goal_math.dart';
import '../domain/limit_suggestion.dart';
import 'goal_form_screen.dart';
import 'providers/budget_provider.dart';
import 'suggestion_card.dart';
import '../../../core/widgets/help_button.dart';

/// This month's limits, the savings goals and the suggested limits.
class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetsAsync = ref.watch(budgetsProvider);
    final goalsAsync = ref.watch(countedGoalsProvider);
    final stored = ref.watch(goalsProvider).value ?? const <Goal>[];
    final categoriesAsync = ref.watch(allCategoriesProvider);
    final transactionsAsync = ref.watch(allTransactionsProvider);
    final now = ref.watch(nowProvider);

    return AppScaffold(
      appBar: AppBar(
        title: const Text('بودجه و هدف'),
        actions: const [HelpButton(HelpTopic.budget)],
      ),
      body: () {
        for (final async in [
          budgetsAsync,
          goalsAsync,
          categoriesAsync,
          transactionsAsync,
        ]) {
          if (async.hasError) return ErrorView(async.error!);
        }
        // All four, as accepting a suggestion from partial data would drop
        // the fixed flags.
        final budgets = budgetsAsync.value;
        final goals = goalsAsync.value;
        final categories = categoriesAsync.value;
        final transactions = transactionsAsync.value;
        if (budgets == null ||
            goals == null ||
            categories == null ||
            transactions == null) {
          return const LoadingView();
        }

        final names = {for (final c in categories) c.id: c.name};
        final statuses = budgetStatuses(
          budgets: budgets,
          transactions: transactions,
          month: JalaliMonth.of(now),
        );
        final fixed = {
          for (final b in budgets)
            if (b.isFixed) b.categoryId,
        };
        final suggestion = suggestLimits(
          transactions: transactions,
          fixedCategoryIds: fixed,
          goals: goals,
          today: now,
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionTitle('سقف‌های این ماه'),
              if (statuses.isEmpty)
                const _Hint(
                  'هنوز سقفی نگذاشته‌اید. از «منو ← دسته‌ها» برای هر '
                  'دسته سقف بگذارید.',
                )
              else
                AppListCard(
                  children: [
                    for (final status in statuses)
                      if (names[status.categoryId] case final name?)
                        _LimitRow(name: name, status: status),
                  ],
                ),
              SectionTitle(
                'هدف‌ها',
                actionLabel: 'هدف تازه',
                onAction: () => _openGoal(context),
              ),
              if (goals.isEmpty)
                const _Hint('هدفی ثبت نشده است')
              else
                AppListCard(
                  children: [
                    for (final goal in goals)
                      _GoalRow(
                        goal: goal,
                        today: now,
                        onTap: () => _openGoal(
                          context,
                          stored.firstWhere((g) => g.id == goal.id),
                        ),
                      ),
                  ],
                ),
              const SectionTitle('پیشنهاد سقف'),
              SuggestionCard(
                suggestion: suggestion,
                categoryNames: names,
                goals: goals,
                onAccept: () => _accept(context, ref, suggestion, fixed),
              ),
            ],
          ),
        );
      }(),
    );
  }

  void _openGoal(BuildContext context, [Goal? goal]) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => GoalFormScreen(goal: goal)));

  Future<void> _accept(
    BuildContext context,
    WidgetRef ref,
    LimitSuggestion suggestion,
    Set<int> fixed,
  ) async {
    final repository = ref.read(budgetRepositoryProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ثبت سقف‌های پیشنهادی'),
        content: const Text('سقف‌های فعلیِ این دسته‌ها جایگزین می‌شوند.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('انصراف'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('ثبت'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    for (final MapEntry(:key, :value) in suggestion.limits.entries) {
      if (value <= 0) continue;
      await repository.save(
        key,
        monthlyLimit: value,
        isFixed: fixed.contains(key),
      );
    }
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(color: AppColors.textMuted),
    ),
  );
}

class _LimitRow extends StatelessWidget {
  const _LimitRow({required this.name, required this.status});
  final String name;
  final BudgetStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status.level) {
      BudgetLevel.ok => ('در محدوده', AppColors.income),
      BudgetLevel.notice => ('نزدیک سقف', Colors.orange.shade800),
      BudgetLevel.over => ('بیشتر از سقف', AppColors.expense),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(label, style: TextStyle(color: color, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: (status.spent / status.limit).clamp(0.0, 1.0),
            color: color,
            backgroundColor: AppColors.divider,
          ),
          const SizedBox(height: 6),
          Text(
            '${formatToman(status.spent)} از ${formatToman(status.limit)}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({
    required this.goal,
    required this.today,
    required this.onTap,
  });
  final Goal goal;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final state = goalState(goal, today);
    return ListTile(
      onTap: onTap,
      title: Text(goal.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${formatToman(goal.savedAmount)} از '
            '${formatToman(goal.targetAmount)}',
          ),
          Text(formatDate(goal.targetDate)),
          if (goal.countsInvestments)
            const Text(
              'سرمایه هم حساب شده',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          Text(
            switch (state) {
              GoalState.completed => 'کامل شد',
              GoalState.overdue => 'تاریخ گذشته، تاریخ تازه بدهید',
              GoalState.active =>
                'هر ماه ${formatToman(requiredMonthly(goal, today))}',
            },
            style: TextStyle(
              color: state == GoalState.overdue
                  ? AppColors.expense
                  : AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
