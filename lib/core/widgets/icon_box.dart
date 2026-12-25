import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// An icon on a soft rounded square.
class IconBox extends StatelessWidget {
  const IconBox(
    this.icon, {
    super.key,
    this.color = AppColors.primary,
    this.background = AppColors.softBlue,
    this.size = 40,
  });

  const IconBox.income(this.icon, {super.key, this.size = 40})
    : color = AppColors.income,
      background = AppColors.incomeSoft;

  const IconBox.expense(this.icon, {super.key, this.size = 40})
    : color = AppColors.expense,
      background = AppColors.expenseSoft;

  final IconData icon;
  final Color color;
  final Color background;
  final double size;

  @override
  Widget build(BuildContext context) {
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
