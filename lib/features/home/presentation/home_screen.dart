import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/icon_box.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/summary_cards.dart';
import '../../../core/widgets/wallet_art.dart';
import '../../budget/presentation/budget_banner.dart';
import '../../budget/presentation/budget_screen.dart';
import '../../accounts/presentation/providers/accounts_provider.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import '../../transactions/presentation/entry_tile.dart';
import '../../transactions/presentation/transaction_form_screen.dart';
import 'providers/home_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, this.onShowAllTransactions});

  /// Switches the shell to the transactions tab.
  final VoidCallback? onShowAllTransactions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(homeDashboardProvider);
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    final categories =
        ref.watch(allCategoriesProvider).value ?? const <Category>[];
    final accountNames = {for (final a in accounts) a.id: a.name};
    final categoryById = {for (final c in categories) c.id: c};

    return AppScaffold(
      floatingActionButton: GradientButton(
        expand: false,
        icon: Icons.add,
        label: 'تراکنش جدید',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const TransactionFormScreen()),
        ),
      ),
      body: dashboardAsync.when(
        // A reload (new data, or coming back) must not throw the list away.
        skipLoadingOnReload: true,
        data: (dashboard) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          children: [
            const PageHeader(
              title: 'خانه',
              subtitle: 'مدیریت مالی',
              icon: Icons.account_balance_wallet_outlined,
            ),
            const BudgetBanner(),
            _BalanceCard(balance: dashboard.totalBalance),
            const SizedBox(height: 12),
            SummaryCards(
              incomeLabel: 'درآمد این ماه',
              expenseLabel: 'هزینه این ماه',
              income: dashboard.monthlySummary.totalIncome,
              expense: dashboard.monthlySummary.totalExpense,
            ),
            const SizedBox(height: 12),
            AppCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: const IconBox(Icons.flag_outlined),
                title: const Text('بودجه و هدف'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const BudgetScreen())),
              ),
            ),
            SectionTitle(
              'آخرین تراکنش‌ها',
              actionLabel: onShowAllTransactions == null ? null : 'مشاهده همه',
              onAction: onShowAllTransactions,
            ),
            if (dashboard.recentTransactions.isEmpty)
              const AppCard(
                padding: EdgeInsets.all(24),
                child: Text(
                  'تراکنشی ثبت نشده است',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted),
                ),
              )
            else
              AppListCard(
                children: [
                  for (final entry in dashboard.recentTransactions)
                    EntryTile(
                      entry: entry,
                      accountNames: accountNames,
                      categories: categoryById,
                      dayLabel: formatDayLabel(entry.date),
                    ),
                ],
              ),
          ],
        ),
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(error),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance});
  final int balance;

  @override
  Widget build(BuildContext context) {
    const soft = Color(0xFFE0EDFF);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x68FFFFFF)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40286BD1),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: CustomPaint(
        painter: const _RingsPainter(),
        child: Stack(
          children: [
            const PositionedDirectional(end: 12, top: 10, child: WalletArt()),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'موجودی کل',
                    style: TextStyle(color: soft, fontSize: 13),
                  ),
                  const SizedBox(height: 36),
                  AmountText(balance, color: Colors.white, fontSize: 30),
                  const SizedBox(height: 10),
                  const Divider(color: Color(0x40FFFFFF)),
                  const SizedBox(height: 10),
                  const Row(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 16,
                        color: soft,
                      ),
                      SizedBox(width: 7),
                      Text(
                        'مجموع حساب‌ها',
                        style: TextStyle(color: soft, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  const _RingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0x33FFFFFF);
    final center = Offset(size.width * 0.04, size.height * 0.1);
    canvas.drawCircle(center, 90, ring);
    canvas.drawCircle(center, 116, ring);
  }

  @override
  bool shouldRepaint(_RingsPainter oldDelegate) => false;
}
