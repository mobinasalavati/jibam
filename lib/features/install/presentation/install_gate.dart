import 'package:flutter/material.dart';

import '../../../core/database/storage_status.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/icon_box.dart';

/// Keeps data from being entered where it would be lost: an iOS browser tab,
/// or a browser that only offers memory storage.
class InstallGate extends StatelessWidget {
  const InstallGate({
    super.key,
    required this.blocked,
    required this.status,
    required this.child,
  });

  /// True in an iOS browser tab that has not been added to the Home Screen.
  final bool blocked;
  final StorageStatus status;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (blocked) {
      return const _Notice(
        icon: Icons.add_to_home_screen,
        title: 'اول برنامه را نصب کنید',
        message:
            'در Safari دکمه‌ی اشتراک‌گذاری را بزنید، «Add to Home Screen» را '
            'انتخاب کنید و برنامه را از آیکن صفحه‌ی اصلی باز کنید.\n\n'
            'داده‌ها فقط روی همین گوشی می‌مانند و پاک کردن آیکن ممکن است '
            'آن‌ها را هم پاک کند.',
      );
    }
    if (status == StorageStatus.memoryOnly) {
      return const _Notice(
        icon: Icons.error_outline,
        title: 'داده‌ها ذخیره نمی‌شوند',
        message:
            'در این مرورگر چیزی ذخیره نمی‌شود. حالت ناشناس را ببندید، صفحه را '
            'دوباره باز کنید یا از مرورگر دیگری استفاده کنید.',
      );
    }
    if (status == StorageStatus.persistent) return child;

    return Column(
      children: [
        Material(
          color: context.palette.expenseSoft,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'مرورگر ماندن داده‌ها را تضمین نمی‌کند؛ مرتب پشتیبان بگیرید.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: context.palette.expense),
              ),
            ),
          ),
        ),
        Expanded(
          // The banner already covers the status bar area.
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: child,
          ),
        ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: AppCard(
            radius: 24,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconBox(icon, size: 68),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Text(message, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
