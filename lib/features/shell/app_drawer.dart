import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_version.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_font.dart';
import '../../core/theme/app_palette.dart';
import '../../core/utils/currency_format.dart';
import '../../core/utils/currency_provider.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/icon_box.dart';
import '../backup/presentation/backup_screen.dart';
import '../budget/presentation/budget_screen.dart';
import '../categories/presentation/categories_screen.dart';
import '../claims/presentation/claims_screen.dart';
import '../gifts/presentation/gifts_screen.dart';
import '../import/presentation/import_screen.dart';
import '../debts/presentation/debts_screen.dart';
import '../investments/presentation/investments_screen.dart';
import '../payments/presentation/payments_screen.dart';
import '../recurring/presentation/recurring_screen.dart';
import '../security/presentation/pin_setup_screen.dart';
import '../telegram/presentation/telegram_screen.dart';

/// The side menu: everything that is not one of the tabs.
class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final font = ref.watch(fontProvider);
    final color = ref.watch(paletteProvider);
    Widget item(IconData icon, String title, Widget screen) => ListTile(
      leading: IconBox(icon),
      title: Text(title),
      onTap: () {
        final navigator = Navigator.of(context);
        // The menu closes, so that back returns to the tab.
        Scaffold.maybeOf(context)?.closeDrawer();
        navigator.push(MaterialPageRoute(builder: (_) => screen));
      },
    );

    Widget heading(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(),
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        ],
      ),
    );

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Text(
                'مدیریت مالی',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            item(
              Icons.diamond_outlined,
              'سرمایه‌ی من',
              const InvestmentsScreen(),
            ),
            item(
              Icons.event_available_outlined,
              'پرداخت‌های این ماه',
              const PaymentsScreen(),
            ),
            item(
              Icons.account_balance_outlined,
              'وام و قسط‌ها',
              const DebtsScreen(),
            ),
            item(Icons.handshake_outlined, 'طلب و بدهی', const ClaimsScreen()),
            item(Icons.flag_outlined, 'بودجه و هدف', const BudgetScreen()),
            item(Icons.card_giftcard, 'هدیه‌ها', const GiftsScreen()),
            heading('دفتر'),
            item(Icons.category_outlined, 'دسته‌ها', const CategoriesScreen()),
            item(Icons.repeat, 'تراکنش‌های تکراری', const RecurringScreen()),
            heading('داده‌ها'),
            item(Icons.save_alt, 'پشتیبان‌گیری', const BackupScreen()),
            item(Icons.upload_file, 'ورود از اکسل', const ImportScreen()),
            if (kIsWeb)
              item(
                Icons.send_outlined,
                'ارسال به تلگرام',
                const TelegramScreen(),
              ),
            heading('تنظیمات'),
            item(Icons.lock_outline, 'قفل امنیتی', const PinSetupScreen()),
            ListTile(
              leading: const IconBox(Icons.text_fields),
              title: const Text('فونت برنامه'),
              subtitle: Text(font.label),
              onTap: () => _chooseFont(context, ref),
            ),
            ListTile(
              leading: const IconBox(Icons.palette_outlined),
              title: const Text('رنگ برنامه'),
              subtitle: Text(color.label),
              onTap: () => _choosePalette(context, ref),
            ),
            ListTile(
              leading: const IconBox(Icons.payments_outlined),
              title: const Text('واحد پول'),
              subtitle: Text(ref.watch(currencyProvider).label),
              onTap: () => _chooseCurrency(context, ref),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                'نسخه $appVersion · ${formatJalaliDate(appReleaseDate)}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _chooseCurrency(BuildContext context, WidgetRef ref) async {
  final current = ref.read(currencyProvider);
  final chosen = await showDialog<CurrencyUnit>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const Text('واحد پول'),
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
          child: Text(
            'فقط نام واحد عوض می‌شود؛ عددها تبدیل نمی‌شوند.',
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        ),
        for (final unit in CurrencyUnit.values)
          ListTile(
            title: Text(unit.label),
            trailing: unit == current
                ? const Icon(Icons.check, color: AppColors.primary)
                : null,
            onTap: () => Navigator.of(context).pop(unit),
          ),
      ],
    ),
  );
  if (chosen != null) await ref.read(currencyProvider.notifier).choose(chosen);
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

Future<void> _choosePalette(BuildContext context, WidgetRef ref) async {
  final current = ref.read(paletteProvider);
  final chosen = await showDialog<AppPaletteId>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const Text('رنگ برنامه'),
      children: [
        for (final id in AppPaletteId.values)
          ListTile(
            leading: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: AppPalette.of(id).swatch,
                shape: BoxShape.circle,
                // The lightest colors would be lost on the white window.
                border: Border.all(color: Colors.black26, width: 1.5),
              ),
            ),
            title: Text(id.label),
            trailing: id == current
                ? Icon(Icons.check, color: context.palette.primary)
                : null,
            onTap: () => Navigator.of(context).pop(id),
          ),
      ],
    ),
  );
  if (chosen != null) await ref.read(paletteProvider.notifier).choose(chosen);
}
