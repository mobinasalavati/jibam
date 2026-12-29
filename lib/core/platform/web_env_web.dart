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

/// Colors the status bar where the phone supports it. The page's own tag is
/// written, not the one Flutter's engine manages.
void setThemeColor(String css) {
  try {
    web.document
        .querySelector('meta[name="theme-color"]:not(#flutterweb-theme)')
        ?.setAttribute('content', css);
  } catch (_) {
    // Only how the bar looks.
  }
}
