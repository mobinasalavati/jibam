import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/currency_format.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/amount_text.dart';

Color chartColor(int index, AppPalette palette) =>
    palette.chart[index % palette.chart.length];

/// A short axis number: 2.5م for two and a half million.
String compactNumber(double stored) {
  final value = stored / moneyScale;
  String trim(double v) =>
      v.toStringAsFixed(v >= 10 || v == v.roundToDouble() ? 0 : 1);
  if (value >= 1e9) return '${trim(value / 1e9)}B';
  if (value >= 1e6) return '${trim(value / 1e6)}M';
  if (value >= 1e3) return '${trim(value / 1e3)}K';
  return value.toStringAsFixed(0);
}

class DonutChart extends StatelessWidget {
  const DonutChart({
    super.key,
    required this.amounts,
    required this.total,
    required this.totalLabel,
    required this.selected,
    required this.onSelected,
  });
  final List<int> amounts;
  final int total;
  final String totalLabel;
  final int? selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 204,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              startDegreeOffset: -90,
              sectionsSpace: 2,
              centerSpaceRadius: 62,
              pieTouchData: PieTouchData(
                touchCallback: (event, response) {
                  final index =
                      response?.touchedSection?.touchedSectionIndex ?? -1;
                  if (event is FlTapUpEvent && index >= 0) onSelected(index);
                },
              ),
              sections: [
                for (var i = 0; i < amounts.length; i++)
                  PieChartSectionData(
                    value: amounts[i].toDouble(),
                    color: chartColor(i, context.palette),
                    radius: selected == i ? 38 : 28,
                    showTitle: false,
                  ),
              ],
            ),
          ),
          IgnorePointer(
            child: SizedBox(
              width: 104,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    totalLabel,
                    style: TextStyle(
                      fontSize: 11,
                      color: context.palette.textMuted,
                    ),
                  ),
                  AmountText(
                    total,
                    fontSize: 16,
                    showUnit: false,
                    alignment: Alignment.center,
                  ),
                  Text(
                    currencyUnit.label,
                    style: TextStyle(fontSize: 10, color: context.palette.textMuted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bars or a line over [values]. The first value is drawn on the right, as
/// Persian reads.
class TrendChart extends StatelessWidget {
  const TrendChart({
    super.key,
    required this.labels,
    required this.values,
    required this.line,
    required this.selected,
    required this.onSelected,
  });
  final List<String> labels;
  final List<int> values;
  final bool line;
  final int? selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final count = values.length;
    int source(int x) => count - 1 - x;
    final top = math.max(1, values.fold<int>(0, math.max)) * 1.15;
    // A month has too many days to name each.
    final every = (count / 8).ceil().clamp(1, 7);

    Widget bottom(double value, TitleMeta meta) {
      final x = value.round();
      if (x != value || x < 0 || x >= count || source(x) % every != 0) {
        return const SizedBox.shrink();
      }
      return SideTitleWidget(
        meta: meta,
        child: Text(
          labels[source(x)],
          style: TextStyle(fontSize: 10, color: context.palette.textMuted),
        ),
      );
    }

    final titles = FlTitlesData(
      topTitles: const AxisTitles(),
      leftTitles: const AxisTitles(),
      rightTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 40,
          getTitlesWidget: (value, meta) => value == meta.max
              ? const SizedBox.shrink()
              : SideTitleWidget(
                  meta: meta,
                  child: Text(
                    compactNumber(value),
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      fontSize: 10,
                      color: context.palette.textMuted,
                    ),
                  ),
                ),
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 26,
          interval: 1,
          getTitlesWidget: bottom,
        ),
      ),
    );
    const grid = FlGridData(drawVerticalLine: false);
    final border = FlBorderData(show: false);

    return SizedBox(
      height: 210,
      child: line
          ? LineChart(
              LineChartData(
                minY: 0,
                maxY: top,
                minX: 0,
                maxX: math.max(1, count - 1).toDouble(),
                titlesData: titles,
                gridData: grid,
                borderData: border,
                lineTouchData: LineTouchData(
                  handleBuiltInTouches: false,
                  touchSpotThreshold: 24,
                  touchCallback: (event, response) {
                    final spots = response?.lineBarSpots;
                    if (event is FlTapUpEvent &&
                        spots != null &&
                        spots.isNotEmpty) {
                      onSelected(source(spots.first.x.round()));
                    }
                  },
                ),
                lineBarsData: [
                  LineChartBarData(
                    color: context.palette.primary,
                    barWidth: 2.5,
                    spots: [
                      for (var x = 0; x < count; x++)
                        FlSpot(x.toDouble(), values[source(x)].toDouble()),
                    ],
                    dotData: FlDotData(
                      getDotPainter: (spot, _, _, _) => FlDotCirclePainter(
                        radius: source(spot.x.round()) == selected ? 6 : 2.5,
                        color: context.palette.primary,
                        strokeWidth: 0,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: context.palette.primary.withValues(alpha: 0.1),
                    ),
                  ),
                ],
              ),
            )
          : LayoutBuilder(
              builder: (context, box) {
                final width = ((box.maxWidth - 40) / count * 0.6).clamp(
                  3.0,
                  28.0,
                );
                return BarChart(
                  BarChartData(
                    minY: 0,
                    maxY: top,
                    alignment: BarChartAlignment.spaceAround,
                    titlesData: titles,
                    gridData: grid,
                    borderData: border,
                    barTouchData: BarTouchData(
                      handleBuiltInTouches: false,
                      // An empty or tiny bar can still be touched.
                      allowTouchBarBackDraw: true,
                      touchCallback: (event, response) {
                        final spot = response?.spot;
                        if (event is FlTapUpEvent && spot != null) {
                          onSelected(source(spot.touchedBarGroupIndex));
                        }
                      },
                    ),
                    barGroups: [
                      for (var x = 0; x < count; x++)
                        BarChartGroupData(
                          x: x,
                          barRods: [
                            BarChartRodData(
                              toY: values[source(x)].toDouble(),
                              width: width,
                              color: source(x) == selected
                                  ? context.palette.barSelected
                                  : context.palette.bar,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(5),
                              ),
                              backDrawRodData: BackgroundBarChartRodData(
                                show: true,
                                toY: top,
                                color: context.palette.divider,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
