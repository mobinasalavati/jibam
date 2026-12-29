import 'package:flutter/material.dart';

import '../utils/currency_format.dart';
import '../theme/app_palette.dart';
import 'amount_text.dart';
import 'app_card.dart';
import 'app_scaffold.dart';
import 'icon_box.dart';

/// The month's income and expense, side by side.
class SummaryCards extends StatelessWidget {
  const SummaryCards({
    super.key,
    required this.incomeLabel,
    required this.expenseLabel,
    required this.income,
    required this.expense,
  });

  final String incomeLabel;
  final String expenseLabel;
  final int income;
  final int expense;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MetricCard(
            label: incomeLabel,
            amount: income,
            color: context.palette.income,
            icon: const IconBox.income(Icons.north_east, size: 32),
            tint: context.palette.incomeCardTint,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MetricCard(
            label: expenseLabel,
            amount: expense,
            color: context.palette.expense,
            icon: const IconBox.expense(Icons.south_east, size: 32),
            tint: context.palette.expenseCardTint,
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
    required this.tint,
  });

  final String label;
  final int amount;
  final Color color;
  final Widget icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 18,
      padding: const EdgeInsets.all(12),
      gradient: LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [Colors.white, tint],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              icon,
              CustomPaint(
                size: Size.square(12),
                painter: _SparklePainter(context.palette.cardStar),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(color: context.palette.textMuted, fontSize: 12),
          ),
          AmountText(amount, color: color, fontSize: 17, showUnit: false),
          Text(
            currencyUnit.label,
            style: TextStyle(color: context.palette.textMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    sparklePath(size.center(Offset.zero), size.width / 2),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_SparklePainter oldDelegate) =>
      oldDelegate.color != color;
}
