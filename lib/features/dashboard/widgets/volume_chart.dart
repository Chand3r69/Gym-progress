import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class VolumeChart extends StatelessWidget {
  final List<double> volumes;
  final List<String> labels;
  final double maxVolume;

  const VolumeChart({
    super.key,
    required this.volumes,
    required this.labels,
    required this.maxVolume,
  });

  @override
  Widget build(BuildContext context) {
    if (volumes.isEmpty) {
      return const SizedBox(
        height: 180,
        child: Center(
          child: Text('Sin datos de volumen aún', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    final safeMaxY = maxVolume <= 0 ? 10.0 : maxVolume * 1.15;
    final safeInterval = safeMaxY / 5;

    return SizedBox(
      height: 180,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: safeMaxY,
          minY: 0,
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => AppTheme.surfaceGrey,
              tooltipMargin: 8,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  '${volumes[group.x].toStringAsFixed(0)} kg',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= labels.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      labels[idx],
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[500],
                      ),
                    ),
                  );
                },
                reservedSize: 24,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${value.toInt()}',
                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: safeInterval,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Colors.grey[800]!,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: volumes.asMap().entries.map((entry) {
            final idx = entry.key;
            final volume = entry.value;
            final isLatest = idx == volumes.length - 1;
            return BarChartGroupData(
              x: idx,
              barRods: [
                BarChartRodData(
                  toY: volume,
                  color: isLatest ? AppTheme.neonBlue : AppTheme.neonBlue.withValues(alpha: 0.4),
                  width: 16,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: maxVolume * 1.15,
                    color: Colors.grey[900],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
