import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/digit_normalizer.dart';
import 'providers/security_provider.dart';

class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key});

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _enable() async {
    final pin = normalizeDigits(_pinController.text.trim());
    final confirm = normalizeDigits(_confirmController.text.trim());
    if (pin.length < 4) {
      setState(() => _error = 'رمز باید حداقل ۴ رقم باشد');
      return;
    }
    if (pin != confirm) {
      setState(() => _error = 'رمزها یکسان نیستند');
      return;
    }
    await ref.read(pinStorageProvider).setPin(pin);
    ref.invalidate(securityEnabledProvider);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _disable() async {
    await ref.read(pinStorageProvider).clearPin();
    ref.invalidate(securityEnabledProvider);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final securityEnabledAsync = ref.watch(securityEnabledProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('قفل امنیتی')),
      body: securityEnabledAsync.when(
        data: (enabled) {
          if (enabled) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('قفل امنیتی فعال است'),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: _disable,
                    child: const Text('غیرفعال کردن قفل'),
                  ),
                ],
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _pinController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'رمز جدید'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _confirmController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'تکرار رمز',
                    errorText: _error,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _enable,
                  child: const Text('فعال کردن قفل'),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('خطا: $error')),
      ),
    );
  }
}
