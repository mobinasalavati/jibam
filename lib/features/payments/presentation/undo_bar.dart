import 'package:flutter/material.dart';

/// Says what was just done, for a few seconds, with a way to take it back.
/// [undo] may run after its page is gone, so it must not read from it.
void showUndo(
  ScaffoldMessengerState messenger,
  String message,
  Future<void> Function() undo,
) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 10),
        // With an action it would otherwise stay until tapped.
        persist: false,
        action: SnackBarAction(
          label: 'برگشت',
          onPressed: () async {
            try {
              await undo();
            } catch (_) {
              messenger.showSnackBar(
                const SnackBar(content: Text('برگشت انجام نشد')),
              );
            }
          },
        ),
      ),
    );
}
