import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/icon_box.dart';
import '../../../core/widgets/page_header.dart';
import '../../accounts/presentation/accounts_screen.dart';
import '../../categories/presentation/categories_screen.dart';
import '../../recurring/presentation/recurring_screen.dart';
import '../../security/presentation/pin_setup_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String title, Widget screen) => ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      leading: IconBox(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
      onTap: () =>
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen)),
    );

    return AppScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        children: [
          const PageHeader(
            title: 'تنظیمات',
            subtitle: 'مدیریت مالی',
            icon: Icons.settings_outlined,
          ),
          AppListCard(
            children: [
              item(
                Icons.account_balance_wallet_outlined,
                'حساب‌ها',
                const AccountsScreen(),
              ),
              item(
                Icons.category_outlined,
                'دسته‌ها',
                const CategoriesScreen(),
              ),
              item(Icons.repeat, 'تراکنش‌های تکراری', const RecurringScreen()),
              item(Icons.lock_outline, 'قفل امنیتی', const PinSetupScreen()),
            ],
          ),
        ],
      ),
    );
  }
}
