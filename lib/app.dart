import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/database/storage_status.dart';
import 'core/platform/web_env.dart';
import 'core/theme/app_font.dart';
import 'core/theme/app_theme.dart';
import 'features/install/presentation/install_gate.dart';
import 'features/security/presentation/lock_gate.dart';
import 'features/shell/app_shell.dart';

class FinanceApp extends ConsumerWidget {
  const FinanceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'مدیریت مالی',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa'),
      supportedLocales: const [Locale('fa')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildAppTheme(ref.watch(fontProvider).family),
      builder: (context, child) => InstallGate(
        blocked: isIosBrowserNotInstalled,
        status: ref.watch(storageStatusProvider),
        child: LockGate(child: child!),
      ),
      home: const AppShell(),
    );
  }
}
