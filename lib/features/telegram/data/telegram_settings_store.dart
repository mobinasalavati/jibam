import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../reports/domain/report_period.dart';
import 'telegram_client.dart';

class TelegramSettings {
  const TelegramSettings({
    required this.token,
    required this.chatId,
    required this.chatName,
    required this.frequency,
    required this.sentUntil,
    required this.lastFileMonth,
    this.lastSuccessAt,
  });

  /// Null when the stored token can no longer be read.
  final String? token;
  final int chatId;
  final String chatName;

  /// How often a report goes out by itself.
  final PeriodKind frequency;

  /// Reports cover everything before this day already.
  final DateTime sentUntil;
  final JalaliMonth lastFileMonth;
  final DateTime? lastSuccessAt;
}

class TelegramSettingsStore {
  TelegramSettingsStore(this._secure, this._prefs);
  final FlutterSecureStorage _secure;
  final SharedPreferencesAsync _prefs;

  static const _token = 'telegram_token';
  static const _chatId = 'telegram_chat_id';
  static const _chatName = 'telegram_chat_name';
  static const _summaryMonth = 'telegram_summary_month';
  static const _frequency = 'telegram_frequency';
  static const _sentUntil = 'telegram_sent_until';
  static const _fileMonth = 'telegram_file_month';
  static const _successAt = 'telegram_success_at';

  /// Null when no bot is connected.
  Future<TelegramSettings?> read() async {
    final chatId = await _prefs.getInt(_chatId);
    if (chatId == null) return null;
    String? token;
    try {
      token = await _secure.read(key: _token);
    } catch (_) {
      // Treated like a missing token: the user is asked to connect again.
    }
    final current = JalaliMonth.of(DateTime.now());
    final successAt = await _prefs.getInt(_successAt);
    return TelegramSettings(
      token: token,
      chatId: chatId,
      chatName: await _prefs.getString(_chatName) ?? '',
      frequency:
          PeriodKind.values.asNameMap()[await _prefs.getString(_frequency)] ??
          PeriodKind.month,
      sentUntil: await _readSentUntil(current),
      lastFileMonth:
          _parse(await _prefs.getString(_fileMonth)) ?? current.previous,
      lastSuccessAt: successAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(successAt),
    );
  }

  Future<DateTime> _readSentUntil(JalaliMonth current) async {
    final stored = DateTime.tryParse(
      await _prefs.getString(_sentUntil) ?? '',
    );
    if (stored != null) return stored;
    // Written by the version that only sent monthly.
    final month = _parse(await _prefs.getString(_summaryMonth));
    return month?.endExclusive ?? current.start;
  }

  /// Reports start with the month [now] is in, once it is over.
  Future<void> connect(String token, TelegramChat chat, DateTime now) async {
    final previous = JalaliMonth.of(now).previous;
    await _secure.write(key: _token, value: token);
    await _prefs.remove(_frequency);
    await setSentUntil(JalaliMonth.of(now).start);
    await setLastFileMonth(previous);
    await _prefs.setString(_chatName, chat.name);
    await _prefs.remove(_successAt);
    // Written last: its presence is what marks the bot as connected.
    await _prefs.setInt(_chatId, chat.id);
  }

  Future<void> disconnect() async {
    await _prefs.remove(_chatId);
    await _secure.delete(key: _token);
    for (final key in [
      _chatName,
      _summaryMonth,
      _frequency,
      _sentUntil,
      _fileMonth,
      _successAt,
    ]) {
      await _prefs.remove(key);
    }
  }

  Future<void> setSentUntil(DateTime day) =>
      _prefs.setString(_sentUntil, day.toIso8601String());

  /// Reports of the new length start with the one [now] is in.
  Future<void> setFrequency(PeriodKind kind, DateTime now) async {
    await setSentUntil(ReportPeriod.of(kind, now).start);
    await _prefs.setString(_frequency, kind.name);
  }

  Future<void> setLastFileMonth(JalaliMonth month) =>
      _prefs.setString(_fileMonth, '${month.year}-${month.month}');

  Future<void> setLastSuccessAt(DateTime at) =>
      _prefs.setInt(_successAt, at.millisecondsSinceEpoch);

  static JalaliMonth? _parse(String? stored) {
    final parts = stored?.split('-');
    if (parts == null || parts.length != 2) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    if (year == null || month == null) return null;
    return JalaliMonth(year, month);
  }
}
