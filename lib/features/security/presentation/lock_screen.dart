import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/utils/digit_normalizer.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/icon_box.dart';
import '../../../core/widgets/latin_digits.dart';
import '../../telegram/data/telegram_client.dart';
import '../../telegram/presentation/providers/telegram_provider.dart';
import '../data/pin_recovery.dart';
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

  final _codeController = TextEditingController();
  bool _codeSent = false;
  bool _sending = false;
  String? _codeError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryBiometric());
  }

  @override
  void dispose() {
    _pinController.dispose();
    _codeController.dispose();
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

  PinRecovery get _recovery => PinRecovery(
    ref.read(telegramClientProvider),
    ref.read(telegramStoreProvider),
    ref.read(pinStorageProvider),
    SharedPreferencesAsync(),
  );

  Future<void> _sendCode() async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _codeError = null;
    });
    String? error;
    try {
      await _recovery.send(DateTime.now());
    } on TelegramException catch (e) {
      error = telegramErrorText(e.kind);
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      _codeSent = error == null;
      _codeError = error;
    });
  }

  Future<void> _submitCode() async {
    final code = normalizeDigits(_codeController.text.trim());
    final removed = await _recovery.redeem(code, DateTime.now());
    if (!mounted) return;
    if (!removed) {
      setState(() => _codeError = 'کد نادرست است');
      return;
    }
    ref.read(isLockedProvider.notifier).state = false;
    ref.invalidate(securityEnabledProvider);
  }

  List<Widget> _forgotten() {
    if (ref.watch(telegramSettingsProvider).value?.token == null) return const [];
    return [
      const SizedBox(height: 4),
      TextButton(
        onPressed: _sending ? null : _sendCode,
        child: Text(
          _codeSent ? 'فرستادن دوباره‌ی کد' : 'رمز را فراموش کرده‌ام',
        ),
      ),
      if (_codeSent) ...[
        const Text(
          'یک کد به تلگرامت فرستادیم. تا 10 دقیقه معتبر است.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 12),
        TextField(
          inputFormatters: latinDigits,
          controller: _codeController,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            labelText: 'کد پیام تلگرام',
            errorText: _codeError,
          ),
          onSubmitted: (_) => _submitCode(),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _submitCode,
          child: const Text('برداشتن قفل'),
        ),
      ] else if (_codeError != null)
        Text(
          _codeError!,
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
    ];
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
                  inputFormatters: latinDigits,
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
                ..._forgotten(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
