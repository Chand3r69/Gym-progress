import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../dashboard/providers/analytics_provider.dart';

class ExerciseProgressCard extends StatefulWidget {
  final List<ExerciseProgress> exercises;

  const ExerciseProgressCard({super.key, required this.exercises});

  @override
  State<ExerciseProgressCard> createState() => _ExerciseProgressCardState();
}

class _ExerciseProgressCardState extends State<ExerciseProgressCard> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.exercises.isEmpty) return const SizedBox.shrink();

    _selected = _selected.clamp(0, widget.exercises.length - 1);
    final exercise = widget.exercises[_selected];
    final oneRmPoints = exercise.oneRmHistory;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceGrey,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey[850]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('PROGRESIÓN', style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.5,
              )),
              const Spacer(),
              SizedBox(
                width: 160,
                child: DropdownButton<int>(
                  value: _selected,
                  dropdownColor: AppTheme.surfaceGrey,
                  isDense: true,
                  underline: const SizedBox(),
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  items: List.generate(
                    math.min(widget.exercises.length, 20),
                    (i) => DropdownMenuItem(
                      value: i,
                      child: Text(
                        widget.exercises[i].name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  onChanged: (v) {
                    if (v != null) setState(() => _selected = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (oneRmPoints.length < 2)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'Completa más sesiones para ver progresión',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ),
            )
          else
            SizedBox(
              height: 140,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: _safeInterval(
                      oneRmPoints.map((p) => p.estimated1RM).toList(),
                    ),
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: Colors.grey[800]!,
                      strokeWidth: 0.5,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 20,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= oneRmPoints.length) {
                            return const SizedBox.shrink();
                          }
                          final date = oneRmPoints[idx].date;
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          child: Text(
                              '${date.month}/${date.day}',
                              style: TextStyle(fontSize: 9, color: Colors.grey[600]),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        getTitlesWidget: (value, meta) => Text(
                          '${value.toInt()}',
                          style: TextStyle(fontSize: 9, color: Colors.grey[600]),
                        ),
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: List.generate(oneRmPoints.length, (i) {
                        return FlSpot(i.toDouble(), oneRmPoints[i].estimated1RM);
                      }),
                      color: AppTheme.neonGreen,
                      barWidth: 2,
                      dotData: FlDotData(
                        show: oneRmPoints.length < 20,
                        getDotPainter: (spot, percent, bar, index) {
                          final isMax = oneRmPoints[index].estimated1RM >=
                              oneRmPoints.fold<double>(0, (m, p) => p.estimated1RM > m ? p.estimated1RM : m);
                          return FlDotCirclePainter(
                            radius: isMax ? 3 : 2,
                            color: isMax ? AppTheme.neonGreen : Colors.grey[400]!,
                            strokeWidth: 0,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppTheme.neonGreen.withValues(alpha: 0.08),
                      ),
                      isCurved: true,
                      curveSmoothness: 0.25,
                    ),
                  ],
                  minX: 0,
                  maxX: (oneRmPoints.length - 1).toDouble().clamp(0, double.infinity),
                  minY: 0,
                  maxY: _safeMaxY(oneRmPoints.map((p) => p.estimated1RM).toList()),
                ),
              ),
            ),
        ],
      ),
    );
  }

  double _safeMaxY(List<double> values) {
    if (values.isEmpty) return 100;
    final max = values.reduce((a, b) => a > b ? a : b);
    if (max <= 0 || max.isNaN || max.isInfinite) return 100;
    return max * 1.2;
  }

  double _safeInterval(List<double> values) {
    if (values.isEmpty) return 50;
    final max = values.reduce((a, b) => a > b ? a : b);
    if (max <= 0 || max.isNaN || max.isInfinite) return 50;
    final interval = max / 5;
    return interval < 1 ? 1 : interval;
  }
}
