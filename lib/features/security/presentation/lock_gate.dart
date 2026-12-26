import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'lock_screen.dart';
import 'providers/security_provider.dart';

/// Covers the whole navigator while the app is locked. The app stays mounted
/// underneath, so pushed screens and half-filled forms survive unlocking.
/// Use it from `MaterialApp.builder`.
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
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      ref.read(isLockedProvider.notifier).state = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final security = ref.watch(securityEnabledProvider);
    final locked = ref.watch(isLockedProvider);
    // Fail closed: if we can't determine whether a PIN is set, assume it might
    // be and require unlocking.
    final Widget? cover = security.when(
      data: (enabled) => enabled && locked ? const _LockOverlay() : null,
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, _) => const _LockOverlay(),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        Visibility(
          visible: cover == null,
          maintainState: true,
          child: ExcludeFocus(excluding: cover != null, child: widget.child),
        ),
        ?cover,
      ],
    );
  }
}

/// The lock screen sits above the navigator, so it brings its own overlay for
/// the text field.
class _LockOverlay extends StatefulWidget {
  const _LockOverlay();

  @override
  State<_LockOverlay> createState() => _LockOverlayState();
}

class _LockOverlayState extends State<_LockOverlay> {
  late final _entry = OverlayEntry(builder: (_) => const LockScreen());

  @override
  void dispose() {
    _entry
      ..remove()
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Overlay(initialEntries: [_entry]);
}
