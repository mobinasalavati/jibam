import '../../features/telegram/data/telegram_client.dart';

/// What happens each time the app comes to the front: recurring entries are
/// generated first, so that the reports sent afterwards include them.
class RefreshCoordinator {
  RefreshCoordinator({
    required this.generate,
    this.send,
    this.onSendResult,
  });

  final Future<void> Function() generate;

  /// Null where nothing is ever sent.
  final Future<void> Function()? send;

  /// Told after each attempt to send: null on success.
  final void Function(TelegramError? error)? onSendResult;

  Future<void>? _running;

  /// A call made while a run is in progress shares that run.
  Future<void> run() =>
      _running ??= _run().whenComplete(() => _running = null);

  Future<void> _run() async {
    try {
      await generate();
    } catch (_) {
      // Secondary to opening the app; retried next time.
    }
    final send = this.send;
    if (send == null) return;
    try {
      await send();
      onSendResult?.call(null);
    } on TelegramException catch (error) {
      onSendResult?.call(error.kind);
    } catch (_) {
      onSendResult?.call(TelegramError.other);
    }
  }
}
