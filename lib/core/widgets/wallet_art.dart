import 'package:flutter/material.dart';

import 'app_scaffold.dart';

/// The wallet-and-sparkles illustration of the balance card.
class WalletArt extends StatelessWidget {
  const WalletArt({super.key, this.width = 92});
  final double width;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(width, width * 66 / 80),
      painter: const _WalletPainter(),
    ),
  );
}

class _WalletPainter extends CustomPainter {
  const _WalletPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 80);
    Paint fill(Color color) => Paint()..color = color;
    Paint stroke(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    void shape(Path path, Paint body, Color edge) {
      canvas.drawPath(path, body);
      canvas.drawPath(path, stroke(edge));
    }

    RRect rect(double x, double y, double w, double h, double r) =>
        RRect.fromLTRBR(x, y, x + w, y + h, Radius.circular(r));

    canvas.drawCircle(const Offset(38, 34), 23, fill(const Color(0x1FFFFFFF)));
    shape(
      Path()
        ..moveTo(15, 24)
        ..lineTo(48, 15)
        ..lineTo(56, 24),
      fill(const Color(0xFFB9DCFF)),
      const Color(0xFFEFF8FF),
    );
    const bodyRect = Rect.fromLTWH(14, 23, 45, 29);
    shape(
      Path()..addRRect(rect(14, 23, 45, 29, 8)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE3F4FF), Color(0xFF96C6FF)],
        ).createShader(bodyRect),
      const Color(0xFFE4F4FF),
    );
    shape(
      Path()..addRRect(rect(45, 32, 18, 12, 5)),
      fill(const Color(0xFF70ADF3)),
      const Color(0xFFE2F2FF),
    );
    canvas.drawCircle(const Offset(51, 38), 2, fill(const Color(0xFFEAF6FF)));
    final star = fill(const Color(0xFFE0F2FF));
    canvas.drawPath(sparklePath(const Offset(67, 15), 6), star);
    canvas.drawPath(sparklePath(const Offset(8, 41), 4), star);
    canvas.drawPath(sparklePath(const Offset(70, 50), 3), star);
  }

  @override
  bool shouldRepaint(_WalletPainter oldDelegate) => false;
}
