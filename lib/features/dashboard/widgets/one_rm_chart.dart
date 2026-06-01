import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/analytics_provider.dart';

class OneRMChart extends StatelessWidget {
  final ExerciseProgress exercise;

  const OneRMChart({super.key, required this.exercise});

  @override
  Widget build(BuildContext context) {
    final points = exercise.oneRmHistory;

    if (points.length < 2) {
      return SizedBox(
        height: 140,
        child: Center(
          child: Text(
            points.length == 1
                ? 'Se necesitan más sesiones para ver tendencia'
                : 'Completa series con peso para ver progresión 1RM',
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final max1RM = points.fold<double>(0, (m, p) => p.estimated1RM > m ? p.estimated1RM : m);
    final min1RM = points.fold<double>(double.infinity, (m, p) => p.estimated1RM < m ? p.estimated1RM : m);
    final range = (max1RM - min1RM).clamp(1, double.infinity);

    return SizedBox(
      height: 140,
      child: LineChart(
        LineChartData(
          minY: (min1RM - range * 0.1).clamp(0, double.infinity),
          maxY: max1RM + range * 0.15,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Colors.grey[800]!,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 20,
                interval: (points.length / 3).ceilToDouble().clamp(1, double.infinity),
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= points.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${points[idx].date.month}/${points[idx].date.day}',
                      style: TextStyle(fontSize: 9, color: Colors.grey[500]),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${value.toInt()}',
                    style: TextStyle(fontSize: 9, color: Colors.grey[600]),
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
          lineBarsData: [
            LineChartBarData(
              spots: points.asMap().entries.map((e) {
                return FlSpot(e.key.toDouble(), e.value.estimated1RM);
              }).toList(),
              isCurved: true,
              curveSmoothness: 0.3,
              color: AppTheme.neonGreen,
              barWidth: 2.5,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  final isMax = spot.y >= max1RM;
                  return FlDotCirclePainter(
                    radius: isMax ? 4 : 2.5,
                    color: isMax ? Colors.amber : AppTheme.neonGreen,
                    strokeWidth: isMax ? 2 : 0,
                    strokeColor: Colors.amber,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                color: AppTheme.neonGreen.withValues(alpha: 0.08),
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  return LineTooltipItem(
                    '${spot.y.toStringAsFixed(0)} kg',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  );
                }).toList();
              },
            ),
          ),
        ),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      ),
    );
  }
}
