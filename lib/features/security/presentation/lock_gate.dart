import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'lock_screen.dart';
import 'providers/security_provider.dart';

class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate>
    with WidgetsBindingObserver {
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
    if (state == AppLifecycleState.paused) {
      ref.read(isLockedProvider.notifier).state = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final securityEnabledAsync = ref.watch(securityEnabledProvider);
    return securityEnabledAsync.when(
      data: (enabled) {
        if (!enabled) return widget.child;
        final locked = ref.watch(isLockedProvider);
        return locked ? const LockScreen() : widget.child;
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      // Fail closed: if we can't determine whether a PIN is set, assume
      // it might be and require unlocking, rather than silently granting
      // access to financial data on a storage read error.
      error: (_, _) => const LockScreen(),
    );
  }
}
