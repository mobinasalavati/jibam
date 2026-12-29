import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/time/now_provider.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import '../../investments/presentation/labels.dart';
import '../../investments/presentation/providers/investments_provider.dart';
import '../../transactions/presentation/providers/transactions_provider.dart';
import '../domain/budget_status.dart';
import 'goal_card.dart';
import 'goal_done.dart';
import 'goal_form_screen.dart';
import 'providers/budget_provider.dart';
import 'saving_dialog.dart';
import '../../../core/widgets/help_button.dart';

/// This month's limits and the savings goals.
class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetsAsync = ref.watch(budgetsProvider);
    final goalsAsync = ref.watch(countedGoalsProvider);
    final stored = ref.watch(goalsProvider).value ?? const <Goal>[];
    final categoriesAsync = ref.watch(allCategoriesProvider);
    final transactionsAsync = ref.watch(allTransactionsProvider);
    final saving = ref.watch(savingProvider).value;
    final stale = ref.watch(valuationProvider).value?.stale ?? false;
    final now = ref.watch(nowProvider);

    return HiddenAmounts(
      hidden: ref.watch(hideAmountsProvider),
      child: AppScaffold(
        appBar: AppBar(
          title: const Text('بودجه و هدف'),
          actions: const [HelpButton(HelpTopic.budget)],
        ),
        body: Builder(
          builder: (inner) {
            for (final async in [
              budgetsAsync,
              goalsAsync,
              categoriesAsync,
              transactionsAsync,
            ]) {
              if (async.hasError) return ErrorView(async.error!);
            }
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
            final open = [
              for (final g in goals)
                if (g.doneAt == null) g,
            ];
            final done = [
              for (final g in goals)
                if (g.doneAt != null) g,
            ]..sort((a, b) => b.doneAt!.compareTo(a.doneAt!));
            // A form saves the stored goal, without the investments.
            void edit(Goal goal) => _openGoal(
              context,
              stored.firstWhere((g) => g.id == goal.id, orElse: () => goal),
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
                  if (open.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'هر تاریخ یعنی اگر همه‌ی سرمایه و پس‌اندازت فقط برای '
                        'همان هدف باشد، با قیمت‌های امروز.',
                        style: _muted(context),
                      ),
                    ),
                  if (saving != null) ...[
                    AppCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Builder(
                              builder: (context) => Text(
                                'ماهی چقدر: ${saving.amount > 0 ? maskable(context, formatToman(saving.amount)) : 'ننوشته‌ای'}',
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => showSavingDialog(
                              context,
                              ref.read(savingRepositoryProvider),
                              current: saving.manual ? saving.amount : null,
                            ),
                            child: const Text('تغییر'),
                          ),
                        ],
                      ),
                    ),
                    if (saving.hadSale && !saving.manual)
                      Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          'در این ماه‌ها فروش داشته‌ای؛ شاید پولِ جابه‌جاشده '
                          'هم حساب شده باشد. عدد را اصلاح کن.',
                          style: _muted(context),
                        ),
                      ),
                    const SizedBox(height: 8),
                  ],
                  if (open.isEmpty)
                    const _Hint('هدفی ثبت نشده است')
                  else
                    for (final goal in open)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GoalCard(
                          goal: goal,
                          monthly: saving?.amount,
                          today: now,
                          onTap: () => edit(goal),
                          // The page's context: the card goes away.
                          onBought: () => buyGoal(
                            context,
                            ref.read(goalRepositoryProvider),
                            goal,
                          ),
                        ),
                      ),
                  if (stale && open.any((g) => g.countsInvestments))
                    Text(
                      'بعضی قیمت‌ها قدیمی‌اند؛ در «سرمایه‌ی من» تازه‌شان کن.',
                      style: _muted(context),
                    ),
                  if (done.isNotEmpty) ...[
                    const SectionTitle('انجام‌شده‌ها'),
                    DoneGoals(
                      goals: done,
                      spent: {for (final t in transactions) ?t.goalId},
                      repository: ref.read(goalRepositoryProvider),
                      pageContext: context,
                      onTap: edit,
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _openGoal(BuildContext context, [Goal? goal]) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => GoalFormScreen(goal: goal)));
}

TextStyle _muted(BuildContext context) =>

    TextStyle(fontSize: 12, color: context.palette.textMuted);

class _Hint extends StatelessWidget {
  const _Hint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(color: context.palette.textMuted),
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
      BudgetLevel.ok => ('در محدوده', context.palette.income),
      BudgetLevel.notice => ('نزدیک سقف', Colors.orange.shade800),
      BudgetLevel.over => ('بیشتر از سقف', context.palette.expense),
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
            backgroundColor: context.palette.divider,
          ),
          const SizedBox(height: 6),
          Text(
            maskable(
              context,
              '${formatToman(status.spent)} از ${formatToman(status.limit)}',
            ),
            style: TextStyle(color: context.palette.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
