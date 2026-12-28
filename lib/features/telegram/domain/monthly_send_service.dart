import 'dart:convert';
import 'dart:typed_data';

import '../../backup/domain/backup_codec.dart';
import '../../reports/domain/report_period.dart';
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
    required ReportPeriod period,
    required BackupData data,
    required DateTime now,
  })
  _render;

  /// Sends every finished period not sent yet, and once a month one backup
  /// file.
  Future<void> sendDue(DateTime now) async {
    final settings = await _store.read();
    if (settings == null) return;
    final periods = periodsToSend(
      kind: settings.frequency,
      sentUntil: settings.sentUntil,
      now: now,
    );
    final fileMonths = monthsToSend(lastSent: settings.lastFileMonth, now: now);
    if (periods.isEmpty && fileMonths.isEmpty) return;
    final token = _require(settings.token);
    final data = await _readData();

    for (final period in periods) {
      await _sendReport(token, settings.chatId, data, period, now);
      await _store.setSentUntil(period.endExclusive);
    }
    if (fileMonths.isNotEmpty) {
      // One file holds everything, however many months were missed.
      await _sendFile(token, settings.chatId, data, now);
      await _store.setLastFileMonth(fileMonths.last);
    }
    await _store.setLastSuccessAt(now);
  }

  /// The running period so far and a backup file, on request. The schedule is
  /// left as it was.
  Future<void> sendNow(DateTime now) async {
    final settings = await _store.read();
    if (settings == null) return;
    final token = _require(settings.token);
    final data = await _readData();

    await _sendReport(
      token,
      settings.chatId,
      data,
      ReportPeriod.of(settings.frequency, now),
      now,
    );
    await _sendFile(token, settings.chatId, data, now);
    await _store.setLastSuccessAt(now);
  }

  /// Only the backup file, when the user takes one. False when Telegram is
  /// not connected. The schedule is left as it was.
  Future<bool> sendBackup(DateTime now) async {
    final settings = await _store.read();
    final token = settings?.token;
    if (settings == null || token == null) return false;
    await _sendFile(token, settings.chatId, await _readData(), now);
    await _store.setLastSuccessAt(now);
    return true;
  }

  /// The report of one chosen period.
  Future<void> sendPeriod(ReportPeriod period, DateTime now) async {
    final settings = await _store.read();
    if (settings == null) return;
    final token = _require(settings.token);
    await _sendReport(token, settings.chatId, await _readData(), period, now);
    await _store.setLastSuccessAt(now);
  }

  String _require(String? token) =>
      token ?? (throw const TelegramException(TelegramError.badToken));

  Future<void> _sendReport(
    String token,
    int chatId,
    BackupData data,
    ReportPeriod period,
    DateTime now,
  ) async {
    String two(int value) => value.toString().padLeft(2, '0');
    final start = period.start;
    await _client.sendDocument(
      token,
      chatId,
      'Jibam-${period.kind.name}-report-'
      '${start.year}-${two(start.month)}-${two(start.day)}.pdf',
      await _render(period: period, data: data, now: now),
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
      'Jibam-backup-${now.year}-${two(now.month)}-${two(now.day)}.json',
      utf8.encode(encodeBackup(data, createdAt: now)),
    );
  }
}
