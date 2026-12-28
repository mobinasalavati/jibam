import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../../telegram/data/telegram_client.dart';
import '../../telegram/data/telegram_settings_store.dart';
import 'pin_storage.dart';

/// Removes a forgotten PIN with a one-time code sent to the user's own bot.
/// The code is kept on the device, as a hash, because iOS may close the app
/// while the message is being read.
class PinRecovery {
  PinRecovery(this._client, this._telegram, this._pins, this._prefs);
  final TelegramClient _client;
  final TelegramSettingsStore _telegram;
  final PinStorage _pins;
  final SharedPreferencesAsync _prefs;

  static const _hash = 'pin_recovery_hash';
  static const _expiry = 'pin_recovery_expiry';
  static const _tries = 'pin_recovery_tries';

  static const lifetime = Duration(minutes: 10);
  static const maxTries = 5;

  Future<bool> get isAvailable async =>
      (await _telegram.read())?.token != null;

  /// Throws [TelegramException] when the message cannot be sent.
  Future<void> send(DateTime now) async {
    final settings = await _telegram.read();
    final token = settings?.token;
    if (token == null) throw const TelegramException(TelegramError.badToken);
    final code = Random.secure().nextInt(1000000).toString().padLeft(6, '0');
    await _prefs.setString(_hash, PinStorage.hashPin(code, _hash));
    await _prefs.setInt(_expiry, now.add(lifetime).millisecondsSinceEpoch);
    await _prefs.setInt(_tries, 0);
    await _client.sendMessage(
      token,
      settings!.chatId,
      'کد برداشتن قفل جیبم: $code\nتا 10 دقیقه معتبر است. '
      'اگر خودت نخواسته‌ای، به آن توجه نکن.',
    );
  }

  /// True when [code] was right; the PIN is then gone.
  Future<bool> redeem(String code, DateTime now) async {
    final hash = await _prefs.getString(_hash);
    final expiry = await _prefs.getInt(_expiry) ?? 0;
    final tries = await _prefs.getInt(_tries) ?? 0;
    if (hash == null ||
        tries >= maxTries ||
        now.millisecondsSinceEpoch > expiry) {
      return false;
    }
    await _prefs.setInt(_tries, tries + 1);
    if (PinStorage.hashPin(code, _hash) != hash) return false;
    await _prefs.remove(_hash);
    await _pins.clearPin();
    return true;
  }
}
