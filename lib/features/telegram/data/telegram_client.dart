import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/utils/digit_normalizer.dart';

enum TelegramError { network, badToken, webhook, other }

/// Carries the kind only: a message or URL could contain the bot token.
class TelegramException implements Exception {
  const TelegramException(this.kind);
  final TelegramError kind;

  @override
  String toString() => 'TelegramException: ${kind.name}';
}

class TelegramChat {
  const TelegramChat(this.id, this.name);
  final int id;
  final String name;
}

/// Removes what comes along when a token is copied from a right-to-left chat.
String normalizeToken(String input) => normalizeDigits(
  input,
).replaceAll(RegExp(r'[\s\u200b-\u200f\u202a-\u202e\u2066-\u2069\ufeff]'), '');

/// Calls the Bot API with "simple" requests only: Telegram answers a CORS
/// preflight with 501, so no JSON bodies or custom headers.
class TelegramClient {
  TelegramClient(this._http);
  final http.Client _http;

  static const _timeout = Duration(seconds: 30);

  /// A file takes much longer than a message on a slow line.
  static const _uploadTimeout = Duration(minutes: 3);

  Uri _method(String token, String name) =>
      Uri.https('api.telegram.org', '/bot$token/$name');

  Future<Map<String, dynamic>> _call(
    Future<http.Response> Function() request, {
    Duration timeout = _timeout,
  }) async {
    final http.Response response;
    try {
      response = await request().timeout(timeout);
    } catch (_) {
      throw const TelegramException(TelegramError.network);
    }
    switch (response.statusCode) {
      case 200:
        break;
      case 401 || 404:
        throw const TelegramException(TelegramError.badToken);
      case 409:
        throw const TelegramException(TelegramError.webhook);
      default:
        throw const TelegramException(TelegramError.other);
    }
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      if (body is Map<String, dynamic> && body['ok'] == true) return body;
    } on FormatException {
      // Reported below, like any other unexpected answer.
    }
    throw const TelegramException(TelegramError.other);
  }

  /// The private chats that recently wrote to the bot.
  Future<List<TelegramChat>> findChats(String token) async {
    final body = await _call(() => _http.get(_method(token, 'getUpdates')));
    final chats = <int, TelegramChat>{};
    for (final update in body['result'] as List? ?? const []) {
      final chat = (update as Map)['message']?['chat'];
      if (chat is! Map || chat['type'] != 'private') continue;
      final id = chat['id'];
      if (id is! int) continue;
      final name = [
        chat['first_name'],
        chat['last_name'],
      ].whereType<String>().join(' ');
      chats[id] = TelegramChat(id, name.isEmpty ? '$id' : name);
    }
    return chats.values.toList();
  }

  Future<void> sendMessage(String token, int chatId, String text) async {
    await _call(
      () => _http.post(
        _method(token, 'sendMessage'),
        body: {'chat_id': '$chatId', 'text': text},
      ),
    );
  }

  Future<void> sendDocument(
    String token,
    int chatId,
    String fileName,
    List<int> bytes,
  ) async {
    await _call(() async {
      final request =
          http.MultipartRequest('POST', _method(token, 'sendDocument'))
            ..fields['chat_id'] = '$chatId'
            ..files.add(
              http.MultipartFile.fromBytes(
                'document',
                bytes,
                filename: fileName,
              ),
            );
      return http.Response.fromStream(await _http.send(request));
    }, timeout: _uploadTimeout);
  }
}
