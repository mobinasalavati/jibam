import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../investments/presentation/labels.dart';
import '../../debts/domain/debt_math.dart';
import '../../debts/presentation/providers/debts_provider.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/time/now_provider.dart';
import '../../../core/calendar/jalali_month.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../../core/widgets/icon_box.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/wallet_art.dart';
import '../../budget/presentation/budget_banner.dart';
import '../../budget/domain/budget_status.dart';
import '../../budget/presentation/providers/budget_provider.dart';
import '../../reports/domain/period_report.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import '../../investments/presentation/investments_screen.dart';
import '../../transactions/presentation/entry_tile.dart';
import '../../transactions/presentation/providers/transactions_provider.dart';
import '../../transactions/presentation/transaction_form_screen.dart';
import 'providers/hide_amounts_provider.dart';
import 'providers/home_provider.dart';
import '../../../core/widgets/help_button.dart';
import '../../payments/domain/month_payments.dart';
import '../../payments/presentation/payments_screen.dart';
import '../../payments/presentation/providers/payments_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, this.onShowAllTransactions, this.onMenu});

  /// Opens the shell's menu; the button is left out without it.
  final VoidCallback? onMenu;

  /// Switches the shell to the transactions tab.
  final VoidCallback? onShowAllTransactions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(homeDashboardProvider);
    final categories =
        ref.watch(allCategoriesProvider).value ?? const <Category>[];
    final categoryById = {for (final c in categories) c.id: c};
    final hidden = ref.watch(hideAmountsProvider);

    return AppScaffold(
      floatingActionButton: GradientButton(
        expand: false,
        icon: Icons.add,
        label: 'تراکنش جدید',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const TransactionFormScreen()),
        ),
      ),
      body: HiddenAmounts(
        hidden: hidden,
        child: dashboardAsync.when(
          // A reload (new data, or coming back) must not throw the list away.
          skipLoadingOnReload: true,
          data: (dashboard) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            children: [
              PageHeader(
                title: 'خانه',
                subtitle: 'مدیریت مالی',
                icon: hidden
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                tooltip: hidden ? 'نمایش مبلغ‌ها' : 'پنهان کردن مبلغ‌ها',
                onPressed: ref.read(hideAmountsProvider.notifier).toggle,
                leading: onMenu == null
                    ? null
                    : HeaderButton(
                        icon: Icons.menu,
                        tooltip: 'منو',
                        onPressed: onMenu,
                      ),
                actions: [
                  const HelpHeaderButton(HelpTopic.home),
                  const SizedBox(width: 8),
                  HeaderButton(
                    icon: Icons.diamond_outlined,
                    tooltip: 'سرمایه‌ی من',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const InvestmentsScreen(),
                      ),
                    ),
                  ),
                ],
              ),
              const _Reminders(),
              // Its messages spell out amounts.
              if (!hidden) const BudgetBanner(),
              _MonthCard(report: dashboard.month),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _SpendCard('خرج امروز', dashboard.today)),
                  const SizedBox(width: 10),
                  Expanded(child: _SpendCard('خرج این هفته', dashboard.week)),
                ],
              ),
              if (!hidden) const _LimitsLeft(),
              const _Payments(),
              const SizedBox(height: 12),
              SectionTitle(
                'آخرین تراکنش‌ها',
                actionLabel: onShowAllTransactions == null
                    ? null
                    : 'مشاهده همه',
                onAction: onShowAllTransactions,
              ),
              if (dashboard.recentTransactions.isEmpty)
                AppCard(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'تراکنشی ثبت نشده است',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.palette.textMuted),
                  ),
                )
              else
                AppListCard(
                  children: [
                    for (final entry in dashboard.recentTransactions)
                      EntryTile(
                        entry: entry,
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
      ),
    );
  }
}

class _MonthCard extends StatelessWidget {
  const _MonthCard({required this.report});
  final PeriodReport report;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final soft = palette.heroSoft;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: palette.heroGradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.heroBorder),
        boxShadow: [
          BoxShadow(
            color: palette.heroShadow,
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _RingsPainter(palette.ringStroke),
        child: Stack(
          children: [
            const PositionedDirectional(end: 12, top: 10, child: WalletArt()),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'خرج این ماه',
                    style: TextStyle(color: soft, fontSize: 13),
                  ),
                  const SizedBox(height: 36),
                  AmountText(report.expense, color: palette.heroText, fontSize: 30),
                  const SizedBox(height: 10),
                  Divider(color: palette.heroDivider),
                  const SizedBox(height: 10),
                  Text(
                    _comparison(context),
                    style: TextStyle(color: soft, fontSize: 12),
                  ),
                  if (report.income > 0)
                    Text(
                      'درآمد این ماه: ${_amount(context, report.income)}',
                      style: TextStyle(color: soft, fontSize: 12),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _amount(BuildContext context, int value) =>
      HiddenAmounts.of(context) ? HiddenAmounts.mask : formatToman(value);

  String _comparison(BuildContext context) {
    final change = changePercent(report.expense, report.previousTotal);
    if (change == null) return 'ماه قبل تا این روز خرجی ثبت نشده';
    if (change == 0) return 'مثل ماه قبل تا همین روز';
    return '${change.abs()}٪ ${change > 0 ? 'بیشتر' : 'کمتر'} '
        'از ماه قبل تا همین روز';
  }
}

/// The installments to be paid in the next few days, and the late ones.
class _Reminders extends ConsumerWidget {
  const _Reminders();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(nowProvider);
    final due = reminders(
      ref.watch(debtStatesProvider).value ?? const <DebtState>[],
      now,
    );
    final recurring = recurringReminders(
      ref.watch(unpaidDuesProvider).value ?? const [],
      now,
    );
    if (due.isEmpty && recurring.isEmpty) return const SizedBox.shrink();
    final names = {
      for (final c
          in ref.watch(allCategoriesProvider).value ?? const <Category>[])
        c.id: c.name,
    };
    String when(int left) => switch (left) {
      < 0 => '${-left} روز از سررسید گذشته',
      0 => 'امروز',
      1 => 'فردا',
      _ => '$left روز دیگر',
    };
    String money(int amount) => HiddenAmounts.of(context)
        ? HiddenAmounts.mask
        : formatToman(amount);
    void open() => Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const PaymentsScreen()));
    Widget bell(int left) => Icon(
      Icons.notifications_active_outlined,
      color: left < 0 ? context.palette.expense : context.palette.primary,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppListCard(
        children: [
          for (final (state, left) in due)
            ListTile(
              leading: bell(left),
              title: Text('قسط ${state.name}: ${when(left)}'),
              subtitle: Text(
                '${formatJalaliDate(state.nextDue!)} · '
                '${money(state.nextDueAmount)}',
              ),
              onTap: open,
            ),
          for (final r in recurring)
            ListTile(
              leading: bell(r.daysLeft),
              title: Text(
                '${ruleName(r.first.rule, names)}: ${when(r.daysLeft)}',
              ),
              subtitle: Text(
                '${formatJalaliDate(r.first.day)} · ${money(r.first.amount)}'
                '${r.dueCount > 1 ? ' · ${r.dueCount} نوبت پرداخت‌نشده' : ''}',
              ),
              onTap: open,
            ),
        ],
      ),
    );
  }
}

/// The way to this month's payments, with what is still unpaid.
class _Payments extends ConsumerWidget {
  const _Payments();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(paymentMonthsProvider).value?.first;
    if (month == null) return const SizedBox.shrink();
    final String line;
    if (month.total > 0) {
      line = 'پرداخت‌نشده: ${maskable(context, formatToman(month.total))}';
    } else if (ref.watch(paidThisMonthProvider).isNotEmpty) {
      line = 'همه پرداخت شد';
    } else {
      line = 'چیزی برای پرداخت نیست';
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: const IconBox(Icons.event_available_outlined),
          title: const Text('پرداخت‌های این ماه'),
          subtitle: Text(line),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const PaymentsScreen())),
        ),
      ),
    );
  }
}

/// What is left of each monthly limit not yet passed.
class _LimitsLeft extends ConsumerWidget {
  const _LimitsLeft();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final names = {
      for (final c
          in ref.watch(allCategoriesProvider).value ?? const <Category>[])
        c.id: c.name,
    };
    final left = budgetStatuses(
      budgets: ref.watch(budgetsProvider).value ?? const [],
      transactions: ref.watch(allTransactionsProvider).value ?? const [],
      month: JalaliMonth.of(ref.watch(nowProvider)),
    ).where((s) => s.spent <= s.limit && names[s.categoryId] != null);
    if (left.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final status in left)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(
                  'از سقف ${names[status.categoryId]}: '
                  '${formatToman(status.limit - status.spent)} مانده',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SpendCard extends StatelessWidget {
  const _SpendCard(this.label, this.amount);
  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) => AppCard(
    radius: 18,
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: TextStyle(color: context.palette.textMuted, fontSize: 12),
        ),
        AmountText(amount, color: context.palette.expense, fontSize: 17),
      ],
    ),
  );
}

class _RingsPainter extends CustomPainter {
  const _RingsPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = color;
    final center = Offset(size.width * 0.04, size.height * 0.1);
    canvas.drawCircle(center, 90, ring);
    canvas.drawCircle(center, 116, ring);
  }

  @override
  bool shouldRepaint(_RingsPainter oldDelegate) => oldDelegate.color != color;
}
