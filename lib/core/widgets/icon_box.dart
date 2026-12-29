import 'package:flutter/material.dart';

import '../theme/app_palette.dart';

/// An icon on a soft rounded square.
class IconBox extends StatelessWidget {
  const IconBox(this.icon, {super.key, this.size = 40})
    : _kind = _Kind.neutral;

  const IconBox.income(this.icon, {super.key, this.size = 40})
    : _kind = _Kind.income;

  const IconBox.expense(this.icon, {super.key, this.size = 40})
    : _kind = _Kind.expense;

  final IconData icon;
  final double size;
  final _Kind _kind;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final (color, background) = switch (_kind) {
      _Kind.neutral => (palette.primary, palette.soft),
      _Kind.income => (palette.income, palette.incomeSoft),
      _Kind.expense => (palette.expense, palette.expenseSoft),
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      child: Icon(icon, color: color, size: size * 0.52),
    );
  }
}

enum _Kind { neutral, income, expense }
