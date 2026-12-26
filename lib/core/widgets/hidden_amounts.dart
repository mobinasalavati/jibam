import 'package:flutter/widgets.dart';

/// Below this, with [hidden] set, amounts are not shown.
class HiddenAmounts extends InheritedWidget {
  const HiddenAmounts({super.key, required this.hidden, required super.child});

  final bool hidden;

  static const mask = '••••••';

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HiddenAmounts>()?.hidden ??
      false;

  @override
  bool updateShouldNotify(HiddenAmounts oldWidget) =>
      oldWidget.hidden != hidden;
}
