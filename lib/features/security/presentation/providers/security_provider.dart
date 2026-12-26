import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/pin_storage.dart';
import '../../domain/auth_service.dart';

final pinStorageProvider = Provider<PinStorage>((ref) {
  return PinStorage(const FlutterSecureStorage(), SharedPreferencesAsync());
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(LocalAuthentication());
});

/// The browser has no biometric prompt, so the web build offers the PIN only.
final biometricsAvailableProvider = FutureProvider<bool>((ref) async {
  if (kIsWeb) return false;
  return ref.watch(authServiceProvider).canUseBiometrics();
});

final securityEnabledProvider = FutureProvider<bool>((ref) {
  return ref.watch(pinStorageProvider).isPinSet();
});

/// Starts `true` so a cold start of an app with security enabled always
/// requires unlocking; flipped to `false` once the user authenticates.
final isLockedProvider = StateProvider<bool>((ref) => true);
