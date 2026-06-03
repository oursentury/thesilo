import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class StepLineCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<LineChartBarData> bars;
  final List<String> labels;
  final NumberFormat formatter;

  const StepLineCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.labels, // Add this line
    required this.bars,
    required this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    final theme = FTheme.of(context);

    return FCard(
      title: Text(title),
      subtitle: Text(subtitle),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        child: Column(
          children: [
            //SizedBox(height: 20),
            FDivider(),
            SizedBox(
              height: 300,
              child: LineChart(
                LineChartData(
                  minX: 0, // Always start the axis at January
                  maxX: labels.length - 1.toDouble(), // Always end the axis at December
                  lineTouchData: LineTouchData(
                    // 1. CONTROL THE TOOLTIP LOOK
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (touchedSpot) => context
                          .theme
                          .colors
                          .primary, // Dark slate/grey from your image
                      tooltipBorderRadius: BorderRadius.circular(4),
                      tooltipPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                        return touchedBarSpots.map((barSpot) {
                          return LineTooltipItem(
                            formatter.format(barSpot.y), // Formatting to "3.0"
                            TextStyle(
                              color: context
                                  .theme
                                  .colors
                                  .primaryForeground, // Dark purple text color
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        }).toList();
                      },
                    ),

                    // 2. CONTROL THE WIDTH OF THE TOOLTIP LINE (Indicator)
                    getTouchedSpotIndicator:
                        (LineChartBarData barData, List<int> spotIndexes) {
                          return spotIndexes.map((index) {
                            return TouchedSpotIndicatorData(
                              // The vertical line style
                              FlLine(
                                color: context
                                    .theme
                                    .colors
                                    .primary, // Same dark purple as the chart line
                                strokeWidth:
                                    3, // THIS CONTROLS THE WIDTH OF THE LINE
                              ),
                              // The dot style when touched
                              FlDotData(
                                show: true,
                                getDotPainter:
                                    (spot, percent, barData, index) =>
                                        FlDotCirclePainter(
                                          radius: 6,
                                          color: context.theme.colors.primary,
                                          strokeWidth: 0,
                                        ),
                              ),
                            );
                          }).toList();
                        },
                  ),
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    show: true,
                    // Disable other titles to keep the focus on the bottom axis
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),

                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        interval:
                            1, // Ensures every month index (0, 1, 2...) gets a label
                        getTitlesWidget: (double value, TitleMeta meta) {
                          // 'value' is the X coordinate (0.0, 1.0, etc.)
                          // 'meta' is the TitleMeta object provided by fl_chart

                          final index = value.toInt();

                          if (index >= 0 && index < labels.length) {
                            return SideTitleWidget(
                              meta: meta, // Pass the TitleMeta here
                              space: 8, // Space between the chart and the text
                              child: Text(
                                labels[index],
                                style: TextStyle(
                                  color: theme.colors.foreground.withValues(
                                    alpha: 0.5,
                                  ),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }

                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ), // Keep it clean for dashboards
                  borderData: FlBorderData(show: false),
                  lineBarsData: bars,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
