import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/digit_normalizer.dart';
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
      final authService = ref.read(authServiceProvider);
      if (await authService.canUseBiometrics()) {
        final success = await authService.authenticate();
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
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 48),
              const SizedBox(height: 16),
              const Text('برای ادامه رمز عبور را وارد کنید'),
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
              FilledButton(onPressed: _submitPin, child: const Text('ورود')),
              TextButton.icon(
                onPressed: _tryBiometric,
                icon: const Icon(Icons.fingerprint),
                label: const Text('ورود با اثرانگشت/چهره'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
