import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/database/storage_status.dart';
import 'core/platform/web_env.dart';
import 'core/theme/app_font.dart';
import 'core/theme/app_palette.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/currency_provider.dart';
import 'features/install/presentation/install_gate.dart';
import 'features/security/presentation/lock_gate.dart';
import 'features/shell/app_shell.dart';
import 'features/telegram/presentation/providers/telegram_provider.dart';

class FinanceApp extends ConsumerStatefulWidget {
  const FinanceApp({super.key});

  @override
  ConsumerState<FinanceApp> createState() => _FinanceAppState();
}

/// Sits above the lock, so refreshing also happens while locked.
class _FinanceAppState extends ConsumerState<FinanceApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
    ref.listenManual(
      paletteProvider,
      (_, id) => setThemeColor(AppPalette.of(id).cssBackground),
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  void _refresh() {
    // Where nothing is kept the database is empty: sending it would deliver an
    // empty report and backup, and mark the month as sent.
    if (isIosBrowserNotInstalled ||
        ref.read(storageStatusProvider) == StorageStatus.memoryOnly) {
      return;
    }
    ref.read(refreshCoordinatorProvider).run();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // A new unit rebuilds every screen, also the ones built as constants.
      key: ValueKey(ref.watch(currencyProvider)),
      title: 'Jibam',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa'),
      supportedLocales: const [Locale('fa')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildAppTheme(
        ref.watch(fontProvider).family,
        AppPalette.of(ref.watch(paletteProvider)),
      ),
      builder: (context, child) => InstallGate(
        blocked: isIosBrowserNotInstalled,
        status: ref.watch(storageStatusProvider),
        child: LockGate(child: child!),
      ),
      home: const AppShell(),
    );
  }
}
