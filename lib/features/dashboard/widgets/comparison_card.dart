import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/analytics_provider.dart';

class ComparisonCard extends StatelessWidget {
  final WeekComparison comparison;

  const ComparisonCard({super.key, required this.comparison});

  @override
  Widget build(BuildContext context) {
    final isUp = comparison.volumeChangePercent >= 0;
    final arrow = isUp ? Icons.arrow_upward : Icons.arrow_downward;
    final arrowColor = isUp ? AppTheme.neonGreen : Colors.orangeAccent;

    return Row(
      children: [
        Expanded(
          child: _MetricTile(
            label: 'ESTA SEMANA',
            value: '${comparison.currentVolume.toStringAsFixed(0)} kg',
            subtitle: '${comparison.currentSessions} sesiones',
            color: AppTheme.neonBlue,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Icon(arrow, color: arrowColor, size: 28),
        ),
        Expanded(
          child: _MetricTile(
            label: 'SEMANA PASADA',
            value: '${comparison.previousVolume.toStringAsFixed(0)} kg',
            subtitle: '${comparison.previousSessions} sesiones',
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;
  final Color color;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceGrey,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(fontSize: 11, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}

class ComparisonChangeIndicator extends StatelessWidget {
  final double changePercent;

  const ComparisonChangeIndicator({super.key, required this.changePercent});

  @override
  Widget build(BuildContext context) {
    if (changePercent == 0) return const SizedBox.shrink();

    final isUp = changePercent > 0;
    final color = isUp ? AppTheme.neonGreen : Colors.orangeAccent;
    final icon = isUp ? Icons.trending_up : Icons.trending_down;
    final prefix = isUp ? '+' : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            '$prefix${changePercent.toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
