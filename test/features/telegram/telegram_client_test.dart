import 'dart:convert';

import 'package:financial_management/features/telegram/data/telegram_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _update(int id, String type, String name) => {
  'message': {
    'chat': {'id': id, 'type': type, 'first_name': name},
  },
};

TelegramClient _client(
  int status,
  Object body, [
  List<http.Request>? requests,
]) => TelegramClient(
  MockClient((request) async {
    requests?.add(request);
    return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
  }),
);

Matcher _fails(TelegramError kind) => throwsA(
  isA<TelegramException>().having((e) => e.kind, 'kind', kind),
);

void main() {
  test('finds private chats once each', () async {
    final client = _client(200, {
      'ok': true,
      'result': [
        _update(1, 'private', 'سارا'),
        _update(-5, 'group', 'گروه'),
        _update(1, 'private', 'سارا'),
        {'edited_message': <String, dynamic>{}},
      ],
    });

    final chats = await client.findChats('t');

    expect([for (final c in chats) (c.id, c.name)], [(1, 'سارا')]);
  });

  test('maps failures to kinds', () async {
    await expectLater(
      _client(401, {'ok': false}).findChats('t'),
      _fails(TelegramError.badToken),
    );
    await expectLater(
      _client(409, {'ok': false}).findChats('t'),
      _fails(TelegramError.webhook),
    );
    await expectLater(
      _client(500, {'ok': false}).sendMessage('t', 1, 'x'),
      _fails(TelegramError.other),
    );
    final offline = TelegramClient(
      MockClient((_) => throw http.ClientException('secret-token in url')),
    );
    await expectLater(
      offline.sendMessage('secret-token', 1, 'x'),
      _fails(TelegramError.network),
    );
    try {
      await offline.findChats('secret-token');
    } catch (error) {
      expect('$error', isNot(contains('secret-token')));
    }
  });

  // Telegram answers a CORS preflight with 501, so requests must stay simple.
  test('sends text form-encoded and files as multipart', () async {
    final requests = <http.Request>[];
    final client = _client(200, {'ok': true}, requests);

    await client.sendMessage('t', 7, 'سلام');
    await client.sendDocument('t', 7, 'a.json', utf8.encode('{}'));

    expect(requests[0].headers.keys, ['content-type']);
    expect(
      requests[0].headers['content-type'],
      startsWith('application/x-www-form-urlencoded'),
    );
    expect(requests[0].bodyFields, {'chat_id': '7', 'text': 'سلام'});
    expect(requests[1].headers.keys, ['content-type']);
    expect(
      requests[1].headers['content-type'],
      startsWith('multipart/form-data'),
    );
    expect(requests[1].body, contains('filename="a.json"'));
  });

  test('cleans a pasted token', () {
    expect(normalizeToken(' ۱۲:ab\n'), '12:ab');
    expect(normalizeToken('\u200f12: a b\u200e'), '12:ab');
  });
}
