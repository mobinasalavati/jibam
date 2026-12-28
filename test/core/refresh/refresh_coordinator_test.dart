import 'dart:async';

import 'package:financial_management/core/refresh/refresh_coordinator.dart';
import 'package:financial_management/features/telegram/data/telegram_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('concurrent runs generate once and send once', () async {
    final gate = Completer<void>();
    var generated = 0;
    var sent = 0;
    final coordinator = RefreshCoordinator(
      generate: () async {
        generated++;
        await gate.future;
      },
      send: () async => sent++,
    );

    final runs = [coordinator.run(), coordinator.run()];
    gate.complete();
    await Future.wait(runs);

    expect((generated, sent), (1, 1));
    await coordinator.run();
    expect((generated, sent), (2, 2));
  });

  test(
    'a failed generation still sends and a failed send is reported',
    () async {
      final errors = <TelegramError?>[];
      var fail = true;
      final coordinator = RefreshCoordinator(
        generate: () async => throw StateError('broken'),
        send: () async {
          if (fail) throw const TelegramException(TelegramError.network);
        },
        onSendResult: errors.add,
      );

      await coordinator.run();
      fail = false;
      await coordinator.run();

      expect(errors, [TelegramError.network, null]);
    },
  );
}
