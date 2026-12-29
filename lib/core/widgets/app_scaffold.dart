import 'package:flutter/material.dart';

import '../theme/app_palette.dart';

/// A [Scaffold] over the ice-blue gradient with its soft glows and sparkles.
/// Each screen paints its own background so route transitions stay opaque.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.bottomAction,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;

  /// A full-width action pinned below the body.
  final Widget? bottomAction;

  @override
  Widget build(BuildContext context) {
    final action = bottomAction;
    return DecoratedBox(
      decoration: BoxDecoration(color: context.palette.background),
      child: CustomPaint(
        painter: _BackgroundPainter(context.palette),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: appBar,
          floatingActionButton: floatingActionButton,
          body: SafeArea(
            top: appBar == null,
            child: action == null
                ? body
                : Column(
                    children: [
                      Expanded(child: body),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                        child: action,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  const _BackgroundPainter(this.palette);
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    void glow(Offset center, double radius, Color color) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }

    glow(Offset.zero, size.width * 0.75, palette.glow1);
    glow(
      Offset(size.width, size.height * 0.4),
      size.width * 0.6,
      palette.glow2,
    );
    final sparkle = Paint()..color = palette.sparkle;
    canvas.drawPath(sparklePath(Offset(size.width * 0.42, 34), 6), sparkle);
    canvas.drawPath(sparklePath(Offset(size.width * 0.3, 62), 3.5), sparkle);
  }

  @override
  bool shouldRepaint(_BackgroundPainter oldDelegate) =>
      oldDelegate.palette != palette;
}

/// A four-pointed decorative star.
Path sparklePath(Offset c, double r) => Path()
  ..moveTo(c.dx, c.dy - r)
  ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
  ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
  ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
  ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
  ..close();
