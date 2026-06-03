import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';

class ChartData {
  final String label;
  final double value;
  final Color? color; // Optional: if you want to override the auto-generator

  ChartData({required this.label, required this.value, this.color});
}

class PieChartCard extends StatefulWidget {
  final List<ChartData> data;
  final String title;
  final double height;
  final String valuePrefix; // e.g., '₦' or ''

  const PieChartCard({
    super.key,
    required this.data,
    required this.title,
    this.height = 300,
    this.valuePrefix = '₦',
  });

  @override
  State<PieChartCard> createState() => _PieChartCardState();
}

class _PieChartCardState extends State<PieChartCard> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency( symbol: widget.valuePrefix);
    // Calculate total for the center label or subtitle
    final total = widget.data.fold<double>(0, (sum, item) => sum + item.value);

    return FCard(
      title: Text(widget.title),
      subtitle: touchedIndex != -1
          ? Text('${widget.data[touchedIndex].label}: ${formatter.format(widget.data[touchedIndex].value)}')
          : Text('Total: ${formatter.format(total)}'),
      child: SizedBox(
        height: widget.height,
        child: PieChart(
          PieChartData(
            pieTouchData: PieTouchData(
              touchCallback: (FlTouchEvent event, pieTouchResponse) {
                setState(() {
                  if (!event.isInterestedForInteractions ||
                      pieTouchResponse == null ||
                      pieTouchResponse.touchedSection == null) {
                    touchedIndex = -1;
                    return;
                  }
                  touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                });
              },
            ),
            sectionsSpace: 1,
            centerSpaceRadius: 50,
            sections: _generateSections(),
          ),
        ),
      ),
    );
  }

  List<PieChartSectionData> _generateSections() {
    return List.generate(widget.data.length, (i) {
      final isTouched = i == touchedIndex;
      final double radius = isTouched ? 65.0 : 55.0;

      // Generate a color if one wasn't provided in the ChartData
      final color = widget.data[i].color ??
          HSLColor.fromAHSL(
            1.0,
            (i * (360 / (widget.data.isNotEmpty ? widget.data.length : 1))) % 360,
            0.65,
            isTouched ? 0.45 : 0.6,
          ).toColor();

      return PieChartSectionData(
        color: color,
        value: widget.data[i].value,
        title: '', // Clutter-free
        radius: radius,
        badgeWidget: isTouched ? _buildBadge(widget.data[i].label) : null,
        badgePositionPercentageOffset: 1.1,
      );
    });
  }

  // Optional: A small hover badge for the active section
  Widget _buildBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: context.theme.colors.primary,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(color: context.theme.colors.primaryForeground, fontSize: 10),
      ),
    );
  }
}
