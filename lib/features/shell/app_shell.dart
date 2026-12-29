import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import '../../core/database/gold_migration.dart';
import '../../core/theme/app_palette.dart';
import '../../core/time/now_provider.dart';
import '../debts/data/debt_check.dart';
import '../home/presentation/home_screen.dart';
import '../reports/presentation/providers/reports_provider.dart';
import '../reports/presentation/reports_screen.dart';
import '../telegram/presentation/providers/telegram_provider.dart';
import '../transactions/presentation/transactions_screen.dart';
import 'app_drawer.dart';
import 'notices.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  int _currentIndex = 0;
  final _scaffold = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) ref.invalidate(nowProvider);
    // Leaving the app is leaving the report too. Not on a mere "inactive",
    // which a pulled-down notification also raises.
    if (state == AppLifecycleState.hidden) ref.invalidate(reportDayProvider);
  }

  void _show(int index) {
    // Coming back to the report shows the current period, not the one that
    // was last looked through.
    if (index != _currentIndex) ref.invalidate(reportDayProvider);
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final error = ref.watch(telegramErrorProvider);
    final goldRuleRemoved =
        ref.watch(noticesProvider).value?.contains(goldRuleNotice) ?? false;
    final recurringInstallment =
        ref.watch(noticesProvider).value?.contains(installmentNotice) ?? false;
    final banners = [
      if (error != null)
        _Banner(
          telegramErrorText(error),
          onClose: () => ref.read(telegramErrorProvider.notifier).state = null,
        ),
      if (goldRuleRemoved)
        _Banner(
          'قانون تکراری طلا حذف شد؛ طلا حالا در «سرمایه‌ی من» ثبت می‌شود. '
          'اگر نوبت خریدی تازه رسیده بود، آن را آنجا اضافه کن.',
          onClose: () =>
              dismissNotice(ref.read(databaseProvider), goldRuleNotice),
        ),
      if (recurringInstallment)
        _Banner(
          'برای قسط «تراکنش تکراری» داری. حذفش کن تا دو بار ثبت نشود.',
          onClose: () =>
              dismissNotice(ref.read(databaseProvider), installmentNotice),
        ),
    ];
    final pages = IndexedStack(
      index: _currentIndex,
      children: [
        HomeScreen(
          onShowAllTransactions: () => _show(1),
          onMenu: () => _scaffold.currentState?.openDrawer(),
        ),
        const TransactionsScreen(),
        const ReportsScreen(),
      ],
    );
    return Scaffold(
      key: _scaffold,
      // In Persian the start side is the right.
      drawer: const AppDrawer(),
      // Only the menu button opens it, so that sideways swipes stay free.
      drawerEnableOpenDragGesture: false,
      body: Column(
        children: [
          if (banners.isNotEmpty)
            Material(
              color: context.palette.expenseSoft,
              child: SafeArea(bottom: false, child: Column(children: banners)),
            ),
          Expanded(
            // The banner, when shown, already covers the status bar area.
            child: MediaQuery.removePadding(
              context: context,
              removeTop: banners.isNotEmpty,
              child: pages,
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _show,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'خانه',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'تراکنش‌ها',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'گزارش',
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner(this.message, {required this.onClose});
  final String message;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      title: Text(message, style: TextStyle(color: context.palette.expense)),
      trailing: IconButton(
        tooltip: 'بستن',
        icon: const Icon(Icons.close),
        onPressed: onClose,
      ),
    );
  }
}
