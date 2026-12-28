import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/digit_normalizer.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/icon_box.dart';
import '../../../core/widgets/latin_digits.dart';
import '../../../core/widgets/state_views.dart';
import '../../telegram/presentation/providers/telegram_provider.dart';
import 'providers/security_provider.dart';
import '../../../core/widgets/help_button.dart';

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
      setState(() => _error = 'رمز باید حداقل 4 رقم باشد');
      return;
    }
    if (pin != confirm) {
      setState(() => _error = 'رمزها یکسان نیستند');
      return;
    }
    await ref.read(pinStorageProvider).setPin(pin);
    // Whoever just chose the PIN is already here; lock from the next time on.
    ref.read(isLockedProvider.notifier).state = false;
    ref.invalidate(securityEnabledProvider);
    if (mounted) Navigator.of(context).pop();
  }

  /// Asks for the PIN again: an unlocked phone in another hand is not enough.
  Future<void> _disable() async {
    final storage = ref.read(pinStorageProvider);
    final pin = normalizeDigits(_pinController.text.trim());
    if (!await storage.verifyPin(pin)) {
      if (mounted) setState(() => _error = 'رمز نادرست است');
      return;
    }
    await storage.clearPin();
    ref.invalidate(securityEnabledProvider);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final securityEnabledAsync = ref.watch(securityEnabledProvider);

    return AppScaffold(
      appBar: AppBar(
        title: const Text('قفل امنیتی'),
        actions: const [HelpButton(HelpTopic.security)],
      ),
      body: securityEnabledAsync.when(
        data: (enabled) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: AppCard(
            radius: 22,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: IconBox(
                    enabled ? Icons.lock_outline : Icons.lock_open_outlined,
                    size: 64,
                  ),
                ),
                const SizedBox(height: 16),
                if (enabled) ...[
                  const Text(
                    'قفل امنیتی فعال است',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    inputFormatters: latinDigits,
                    controller: _pinController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'رمز فعلی',
                      errorText: _error,
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: _disable,
                    child: const Text('غیرفعال کردن قفل'),
                  ),
                ] else ...[
                  TextField(
                    inputFormatters: latinDigits,
                    controller: _pinController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'رمز جدید'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    inputFormatters: latinDigits,
                    controller: _confirmController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'تکرار رمز',
                      errorText: _error,
                    ),
                  ),
                  const SizedBox(height: 16),
                  GradientButton(label: 'فعال کردن قفل', onPressed: _enable),
                ],
                const SizedBox(height: 16),
                Text(
                  ref.watch(telegramSettingsProvider).value?.token == null
                      ? 'اگر «ارسال به تلگرام» را وصل کنی، موقع فراموشی رمز '
                            'می‌توانی با کد تلگرام قفل را برداری.'
                      : 'اگر رمز را فراموش کنی، از صفحه‌ی قفل کد به تلگرامت '
                            'فرستاده می‌شود.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(error),
      ),
    );
  }
}
