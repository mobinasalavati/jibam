import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/time/now_provider.dart';
import '../home/presentation/home_screen.dart';
import '../reports/presentation/reports_screen.dart';
import '../settings/presentation/settings_screen.dart';
import '../telegram/presentation/providers/telegram_provider.dart';
import '../transactions/presentation/transactions_screen.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  int _currentIndex = 0;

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
  }

  @override
  Widget build(BuildContext context) {
    final error = ref.watch(telegramErrorProvider);
    final pages = IndexedStack(
      index: _currentIndex,
      children: [
        HomeScreen(
          onShowAllTransactions: () => setState(() => _currentIndex = 1),
        ),
        const TransactionsScreen(),
        const ReportsScreen(),
        const SettingsScreen(),
      ],
    );
    return Scaffold(
      body: Column(
        children: [
          if (error != null)
            Material(
              color: AppColors.expenseSoft,
              child: SafeArea(
                bottom: false,
                child: ListTile(
                  dense: true,
                  title: Text(
                    telegramErrorText(error),
                    style: const TextStyle(color: AppColors.expense),
                  ),
                  trailing: IconButton(
                    tooltip: 'بستن',
                    icon: const Icon(Icons.close),
                    onPressed: () =>
                        ref.read(telegramErrorProvider.notifier).state = null,
                  ),
                ),
              ),
            ),
          Expanded(
            // The banner, when shown, already covers the status bar area.
            child: MediaQuery.removePadding(
              context: context,
              removeTop: error != null,
              child: pages,
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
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
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'تنظیمات',
          ),
        ],
      ),
    );
  }
}
