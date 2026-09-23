import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

import '../../data/pin_storage.dart';
import '../../domain/auth_service.dart';

final pinStorageProvider = Provider<PinStorage>((ref) {
  return PinStorage(const FlutterSecureStorage());
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(LocalAuthentication());
});

final securityEnabledProvider = FutureProvider<bool>((ref) {
  return ref.watch(pinStorageProvider).isPinSet();
});

/// Starts `true` so a cold start of an app with security enabled always
/// requires unlocking; flipped to `false` once the user authenticates.
final isLockedProvider = StateProvider<bool>((ref) => true);
