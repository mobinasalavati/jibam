import 'package:flutter/material.dart';

/// The palette of `docs/ui-concept.html`.
abstract final class AppColors {
  static const background = Color(0xFFF5F9FF);
  static const primary = Color(0xFF2369CE);
  static const softBlue = Color(0xFFDCECFF);
  static const text = Color(0xFF193552);
  static const textMuted = Color(0xFF607A95);
  static const income = Color(0xFF087C70);
  static const incomeSoft = Color(0xFFDCF5ED);
  static const expense = Color(0xFFB34D58);
  static const expenseSoft = Color(0xFFFFEBED);

  static const outline = Color(0xFFDEEBF8);
  static const divider = Color(0xFFEDF3FB);
  static const shadow = Color(0x144278B2);

  static const heroGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFF579CF2), Color(0xFF327BE1), Color(0xFF205AB9)],
    stops: [0, 0.43, 1],
  );

  static const buttonGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFF4389E9), Color(0xFF2364C6)],
  );

  /// Slices of the report donut, largest first.
  static const chart = [
    Color(0xFF286BD0),
    Color(0xFF70A9F2),
    Color(0xFFA9D1FF),
    Color(0xFFB8E8E5),
    Color(0xFF4DBDB6),
    Color(0xFF1C4F99),
    Color(0xFF8FD6E8),
    Color(0xFFB9C6F5),
  ];
}
