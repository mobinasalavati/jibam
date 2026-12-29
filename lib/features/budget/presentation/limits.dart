import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/time/now_provider.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/help_button.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../../core/widgets/icon_box.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import '../../investments/presentation/labels.dart';
import '../../transactions/presentation/providers/transactions_provider.dart';
import '../domain/budget_status.dart';
import 'budget_banner.dart';
import 'providers/budget_provider.dart';

/// This month's standing of every category with a limit, and its name.
List<(String, BudgetStatus)> _monthLimits(WidgetRef ref) {
  final names = {
    for (final c
        in ref.watch(allCategoriesProvider).value ?? const <Category>[])
      c.id: c.name,
  };
  return [
    for (final status in budgetStatuses(
      budgets: ref.watch(budgetsProvider).value ?? const [],
      transactions: ref.watch(allTransactionsProvider).value ?? const [],
      month: JalaliMonth.of(ref.watch(nowProvider)),
    ))
      if (names[status.categoryId] case final name?) (name, status),
  ];
}

/// The limits one by one.
class LimitList extends ConsumerWidget {
  const LimitList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final limits = _monthLimits(ref);
    if (limits.isEmpty) {
      return AppCard(
        child: Text(
          'هنوز سقفی نگذاشته‌اید. از «منو ← دسته‌ها» برای هر دسته سقف '
          'بگذارید.',
          textAlign: TextAlign.center,
          style: TextStyle(color: context.palette.textMuted),
        ),
      );
    }
    return AppListCard(
      children: [
        for (final (name, status) in limits)
          _LimitRow(name: name, status: status),
      ],
    );
  }
}

/// The page behind home's card.
class LimitsScreen extends ConsumerWidget {
  const LimitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = ref.watch(hideAmountsProvider);
    return HiddenAmounts(
      hidden: hidden,
      child: AppScaffold(
        appBar: AppBar(
          title: const Text('سقف‌های این ماه'),
          actions: const [HelpButton(HelpTopic.budget)],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: [
            // Its messages spell out amounts.
            if (!hidden) const BudgetBanner(),
            const LimitList(),
          ],
        ),
      ),
    );
  }
}

/// All the limits in one line, on home; nothing without a limit.
class LimitsCard extends ConsumerWidget {
  const LimitsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final limits = _monthLimits(ref);
    if (limits.isEmpty) return const SizedBox.shrink();
    var left = 0, over = 0, near = 0;
    for (final (_, status) in limits) {
      if (status.spent < status.limit) left += status.limit - status.spent;
      if (status.level == BudgetLevel.over) over++;
      if (status.level == BudgetLevel.notice) near++;
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: AppCard(
        key: const Key('limits-card'),
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: const IconBox(Icons.speed_outlined),
          title: const Text('سقف‌های این ماه'),
          subtitle: Text(
            [
              '${maskable(context, formatToman(left))} مانده',
              if (over > 0) '$over دسته از سقف گذشته',
              if (near > 0) '$near دسته نزدیک سقف',
            ].join(' · '),
            style: over > 0
                ? TextStyle(color: context.palette.expense)
                : null,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const LimitsScreen())),
        ),
      ),
    );
  }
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
