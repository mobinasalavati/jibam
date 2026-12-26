import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PinStorage {
  PinStorage(this._storage, this._flags);
  final FlutterSecureStorage _storage;

  /// Remembers that a PIN exists even if the credential can no longer be read
  /// (a browser can drop the key that decrypts it), so the app stays locked.
  final SharedPreferencesAsync _flags;

  static const _credentialKey = 'pin_credential';

  static const _enabledKey = 'pin_enabled';

  Future<bool> isPinSet() async =>
      (await _flags.getBool(_enabledKey) ?? false) ||
      (await _storage.read(key: _credentialKey)) != null;

  /// Stores the salt and hash as a single value under one key, so the
  /// write is atomic: two concurrent [setPin] calls can't leave a salt
  /// from one call paired with a hash from another.
  Future<void> setPin(String pin) async {
    final salt = _generateSalt();
    await _storage.write(
      key: _credentialKey,
      value: '$salt:${hashPin(pin, salt)}',
    );
    await _flags.setBool(_enabledKey, true);
  }

  Future<bool> verifyPin(String pin) async {
    try {
      final stored = await _storage.read(key: _credentialKey);
      if (stored == null) return false;
      final separator = stored.indexOf(':');
      if (separator == -1) return false;
      final salt = stored.substring(0, separator);
      final storedHash = stored.substring(separator + 1);
      return hashPin(pin, salt) == storedHash;
    } catch (_) {
      // Never grant access on doubt: a storage read failure denies
      // verification instead of throwing out of the caller's UI.
      return false;
    }
  }

  Future<void> clearPin() async {
    await _storage.delete(key: _credentialKey);
    await _flags.remove(_enabledKey);
  }

  String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64Url.encode(bytes);
  }

  static String hashPin(String pin, String salt) {
    return sha256.convert(utf8.encode('$salt:$pin')).toString();
  }
}
