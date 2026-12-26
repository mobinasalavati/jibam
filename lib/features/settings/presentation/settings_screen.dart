import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_font.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/icon_box.dart';
import '../../../core/widgets/page_header.dart';
import '../../accounts/presentation/accounts_screen.dart';
import '../../backup/presentation/backup_screen.dart';
import '../../categories/presentation/categories_screen.dart';
import '../../import/presentation/import_screen.dart';
import '../../recurring/presentation/recurring_screen.dart';
import '../../security/presentation/pin_setup_screen.dart';
import '../../telegram/presentation/telegram_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final font = ref.watch(fontProvider);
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
              item(Icons.upload_file, 'ورود از اکسل', const ImportScreen()),
              item(Icons.save_alt, 'پشتیبان‌گیری', const BackupScreen()),
              if (kIsWeb)
                item(
                  Icons.send_outlined,
                  'ارسال به تلگرام',
                  const TelegramScreen(),
                ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                leading: const IconBox(Icons.text_fields),
                title: const Text('فونت برنامه'),
                subtitle: Text(font.label),
                onTap: () => _chooseFont(context, ref),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<void> _chooseFont(BuildContext context, WidgetRef ref) async {
  final current = ref.read(fontProvider);
  final chosen = await showDialog<AppFont>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const Text('فونت برنامه'),
      children: [
        for (final font in AppFont.values)
          ListTile(
            // Each name is shown in its own font, as a preview.
            title: Text(font.label, style: TextStyle(fontFamily: font.family)),
            trailing: font == current
                ? const Icon(Icons.check, color: AppColors.primary)
                : null,
            onTap: () => Navigator.of(context).pop(font),
          ),
      ],
    ),
  );
  if (chosen != null) await ref.read(fontProvider.notifier).choose(chosen);
}
