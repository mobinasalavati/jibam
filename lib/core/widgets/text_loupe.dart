import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Takes the magnifier away on an iPhone: the user finds that it covers what
/// is being typed. Android keeps its own.
void installTextLoupe() {
  final original = TextMagnifier.adaptiveMagnifierConfiguration;
  TextMagnifier.adaptiveMagnifierConfiguration = TextMagnifierConfiguration(
    shouldDisplayHandlesInMagnifier: original.shouldDisplayHandlesInMagnifier,
    magnifierBuilder: (context, controller, info) =>
        defaultTargetPlatform == TargetPlatform.iOS
        ? null
        : original.magnifierBuilder(context, controller, info),
  );
}
