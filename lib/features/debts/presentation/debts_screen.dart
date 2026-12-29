import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/time/now_provider.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/help_button.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../../core/widgets/icon_box.dart';
import '../../../core/widgets/state_views.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import '../../investments/presentation/labels.dart';
import '../domain/debt_category.dart';
import '../domain/debt_math.dart';
import 'debt_category_screen.dart';
import 'month_card.dart';
import 'providers/debts_provider.dart';

/// Every installment month by month, and the way into each kind.
class DebtsScreen extends ConsumerWidget {
  const DebtsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final states = ref.watch(debtStatesProvider);
    final services = ref.watch(creditServicesProvider).value ?? const [];
    final now = ref.watch(nowProvider);

    return HiddenAmounts(
      hidden: ref.watch(hideAmountsProvider),
      child: AppScaffold(
        appBar: AppBar(
          title: const Text('وام و قسط‌ها'),
          actions: const [HelpButton(HelpTopic.debts)],
        ),
        body: states.when(
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(error),
          data: (all) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              if (all.isEmpty)
                const EmptyState(
                  'هنوز قسطی ثبت نکرده‌ای. یکی از دسته‌های پایین را باز کن.',
                  icon: Icons.account_balance_outlined,
                )
              else
                MonthCard(
                  all,
                  now,
                  serviceNames: {for (final s in services) s.id: s.name},
                ),
              for (final category in DebtCategory.values) ...[
                const SizedBox(height: 10),
                _CategoryCard(category, inCategory(category, all)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard(this.category, this.states);
  final DebtCategory category;
  final List<DebtState> states;

  @override
  Widget build(BuildContext context) {
    final summary = categorySummary(states);
    final muted = TextStyle(fontSize: 12, color: context.palette.textMuted);
    String money(int amount) => maskable(context, formatToman(amount));
    return AppCard(
      key: Key('category-${category.name}'),
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: IconBox(switch (category) {
          DebtCategory.loans => Icons.account_balance_outlined,
          DebtCategory.purchases => Icons.shopping_bag_outlined,
          DebtCategory.services => Icons.credit_card_outlined,
        }),
        title: Text(
          categoryTitle(category),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: summary.left <= 0
            ? Text('قسطی نداری', style: muted)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (summary.thisMonth case final amount?)
                    Text('تا آخر این ماه: ${money(amount)}', style: muted),
                  Text('مانده: ${money(summary.left)}', style: muted),
                  if (summary.overdue > 0)
                    Text(
                      '${money(summary.overdue)} عقب‌افتاده',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.palette.expense,
                      ),
                    ),
                ],
              ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => DebtCategoryScreen(category)),
        ),
      ),
    );
  }
}
