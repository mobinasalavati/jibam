import 'dart:convert';
import 'dart:typed_data';

import '../../../core/calendar/jalali_month.dart';
import '../../backup/domain/backup_codec.dart';
import '../data/telegram_client.dart';
import '../data/telegram_settings_store.dart';
import 'report_pdf.dart';
import 'send_plan.dart';

/// Sends the reports and the backup file. Progress is saved after each
/// delivery, so a failure only repeats what did not arrive.
class MonthlySendService {
  MonthlySendService(
    this._client,
    this._store,
    this._readData, {
    this._render = buildReportPdf,
  });
  final TelegramClient _client;
  final TelegramSettingsStore _store;
  final Future<BackupData> Function() _readData;
  final Future<Uint8List> Function({
    required JalaliMonth month,
    required BackupData data,
    DateTime? until,
  })
  _render;

  /// Sends every finished month not sent yet, then one backup file.
  Future<void> sendDue(DateTime now) async {
    final settings = await _store.read();
    if (settings == null) return;
    final months = monthsToSend(
      lastSent: settings.lastSummaryMonth,
      now: now,
    );
    final fileMonths = monthsToSend(
      lastSent: settings.lastFileMonth,
      now: now,
    );
    if (months.isEmpty && fileMonths.isEmpty) return;
    final token = _require(settings.token);
    final data = await _readData();

    for (final month in months) {
      await _sendReport(token, settings.chatId, data, month);
      await _store.setLastSummaryMonth(month);
    }
    if (fileMonths.isNotEmpty) {
      // One file holds everything, however many months were missed.
      await _sendFile(token, settings.chatId, data, now);
      await _store.setLastFileMonth(fileMonths.last);
    }
    await _store.setLastSuccessAt(now);
  }

  /// This month so far and a backup file, on request. The monthly schedule
  /// is left as it was.
  Future<void> sendNow(DateTime now) async {
    final settings = await _store.read();
    if (settings == null) return;
    final token = _require(settings.token);
    final data = await _readData();

    await _sendReport(
      token,
      settings.chatId,
      data,
      JalaliMonth.of(now),
      until: now,
    );
    await _sendFile(token, settings.chatId, data, now);
    await _store.setLastSuccessAt(now);
  }

  String _require(String? token) =>
      token ?? (throw const TelegramException(TelegramError.badToken));

  Future<void> _sendReport(
    String token,
    int chatId,
    BackupData data,
    JalaliMonth month, {
    DateTime? until,
  }) async {
    final number = month.month.toString().padLeft(2, '0');
    await _client.sendDocument(
      token,
      chatId,
      'finance-report-${month.year}-$number.pdf',
      await _render(month: month, data: data, until: until),
    );
  }

  Future<void> _sendFile(
    String token,
    int chatId,
    BackupData data,
    DateTime now,
  ) {
    String two(int value) => value.toString().padLeft(2, '0');
    return _client.sendDocument(
      token,
      chatId,
      'finance-backup-${now.year}-${two(now.month)}-${two(now.day)}.json',
      utf8.encode(encodeBackup(data, createdAt: now)),
    );
  }
}
