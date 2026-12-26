import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/digit_normalizer.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/icon_box.dart';
import 'providers/security_provider.dart';

class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  final _pinController = TextEditingController();
  String? _error;
  bool _isAuthenticating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryBiometric());
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _tryBiometric() async {
    if (_isAuthenticating) return;
    _isAuthenticating = true;
    try {
      if (await ref.read(biometricsAvailableProvider.future)) {
        final success = await ref.read(authServiceProvider).authenticate();
        if (success && mounted) {
          ref.read(isLockedProvider.notifier).state = false;
        }
      }
    } finally {
      _isAuthenticating = false;
    }
  }

  Future<void> _submitPin() async {
    final valid = await ref
        .read(pinStorageProvider)
        .verifyPin(normalizeDigits(_pinController.text.trim()));
    if (valid) {
      ref.read(isLockedProvider.notifier).state = false;
    } else {
      setState(() => _error = 'رمز نادرست است');
    }
  }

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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: IconBox(Icons.lock_outline, size: 68)),
                const SizedBox(height: 16),
                const Text(
                  'برای ادامه رمز عبور را وارد کنید',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _pinController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    labelText: 'رمز عبور',
                    errorText: _error,
                  ),
                  onSubmitted: (_) => _submitPin(),
                ),
                const SizedBox(height: 16),
                GradientButton(label: 'ورود', onPressed: _submitPin),
                if (ref.watch(biometricsAvailableProvider).value ?? false) ...[
                  const SizedBox(height: 4),
                  TextButton.icon(
                    onPressed: _tryBiometric,
                    icon: const Icon(Icons.fingerprint),
                    label: const Text('ورود با اثرانگشت/چهره'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
