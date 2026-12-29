import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import 'app_scaffold.dart';

/// The wallet-and-sparkles illustration of the balance card.
class WalletArt extends StatelessWidget {
  const WalletArt({super.key, this.width = 92});
  final double width;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(width, width * 66 / 80),
      painter: _WalletPainter(context.palette),
    ),
  );
}

class _WalletPainter extends CustomPainter {
  const _WalletPainter(this.palette);
  final AppPalette palette;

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

    canvas.drawCircle(const Offset(38, 34), 23, fill(palette.walletHalo));
    shape(
      Path()
        ..moveTo(15, 24)
        ..lineTo(48, 15)
        ..lineTo(56, 24),
      fill(palette.walletFlap),
      palette.walletFlapEdge,
    );
    const bodyRect = Rect.fromLTWH(14, 23, 45, 29);
    shape(
      Path()..addRRect(rect(14, 23, 45, 29, 8)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.walletBody1, palette.walletBody2],
        ).createShader(bodyRect),
      palette.walletBodyEdge,
    );
    shape(
      Path()..addRRect(rect(45, 32, 18, 12, 5)),
      fill(palette.walletClasp),
      palette.walletClaspEdge,
    );
    canvas.drawCircle(const Offset(51, 38), 2, fill(palette.walletDot));
    final star = fill(palette.walletStar);
    canvas.drawPath(sparklePath(const Offset(67, 15), 6), star);
    canvas.drawPath(sparklePath(const Offset(8, 41), 4), star);
    canvas.drawPath(sparklePath(const Offset(70, 50), 3), star);
  }

  @override
  bool shouldRepaint(_WalletPainter oldDelegate) =>
      oldDelegate.palette != palette;
}
