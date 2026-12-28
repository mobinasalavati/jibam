import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

const _size = Size(132, 60);
const _scale = 1.35;

/// From the middle of the typed line up to the middle of the lens.
const _lift = 76.0;

const _edge = 10.0;
const _hideBelow = 48.0;

/// Flutter's iPhone magnifier shows the line at its own size just above the
/// field, where it reads as a second copy mixed with what is behind it. This
/// one is larger, enlarges, floats higher and casts a shadow. Android keeps
/// its own magnifier.
void installTextLoupe() {
  final original = TextMagnifier.adaptiveMagnifierConfiguration;
  TextMagnifier.adaptiveMagnifierConfiguration = TextMagnifierConfiguration(
    shouldDisplayHandlesInMagnifier: original.shouldDisplayHandlesInMagnifier,
    magnifierBuilder: (context, controller, info) =>
        defaultTargetPlatform == TargetPlatform.iOS
        ? _TextLoupe(info)
        : original.magnifierBuilder(context, controller, info),
  );
}

class _TextLoupe extends StatelessWidget {
  const _TextLoupe(this.info);

  final ValueNotifier<MagnifierInfo> info;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    return ValueListenableBuilder(
      valueListenable: info,
      builder: (context, value, _) {
        final finger = value.globalGesturePosition;
        final line = value.caretRect.center.dy;
        // Dragged well below the line: the finger no longer covers it.
        if (finger.dy - line > _hideBelow) return const SizedBox.shrink();
        final center = Offset(
          finger.dx.clamp(
            _edge + _size.width / 2,
            screen.width - _edge - _size.width / 2,
          ),
          math.max(line - _lift, _size.height / 2),
        );
        return Stack(
          children: [
            Positioned(
              left: center.dx - _size.width / 2,
              top: center.dy - _size.height / 2,
              child: RawMagnifier(
                size: _size,
                magnificationScale: _scale,
                focalPointOffset: Offset(finger.dx, line) - center,
                clipBehavior: Clip.hardEdge,
                decoration: const MagnifierDecoration(
                  shape: StadiumBorder(
                    side: BorderSide(color: Color(0xFF2563C9), width: 2),
                  ),
                  shadows: [
                    BoxShadow(
                      color: Color(0x55000000),
                      blurRadius: 18,
                      blurStyle: BlurStyle.outer,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
