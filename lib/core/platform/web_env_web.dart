import 'package:web/web.dart' as web;

/// Safari clears the data of a site that is only visited, not installed.
bool get isIosBrowserNotInstalled {
  final navigator = web.window.navigator;
  final agent = navigator.userAgent;
  // iPadOS reports itself as a Mac, but a Mac has no touch screen.
  final isIos =
      RegExp('iPhone|iPad|iPod').hasMatch(agent) ||
      (agent.contains('Macintosh') && navigator.maxTouchPoints > 1);
  final standalone = web.window
      .matchMedia('(display-mode: standalone)')
      .matches;
  return isIos && !standalone;
}
