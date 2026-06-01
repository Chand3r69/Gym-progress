import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/stats_provider.dart';

class GeneralStatsCard extends StatelessWidget {
  final StatsData data;

  const GeneralStatsCard({super.key, required this.data});

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceGrey,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey[850]!),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _StatTile(
                icon: Icons.fitness_center,
                label: 'Entrenos',
                value: '${data.totalWorkouts}',
                color: AppTheme.neonBlue,
              )),
              const SizedBox(width: 12),
              Expanded(child: _StatTile(
                icon: Icons.monitor_weight_outlined,
                label: 'Volumen Total',
                value: '${data.totalVolume.toStringAsFixed(0)} kg',
                color: AppTheme.neonGreen,
              )),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _StatTile(
                icon: Icons.timer_outlined,
                label: 'Tiempo Total',
                value: _formatDuration(data.totalDurationSeconds),
                color: Colors.amber,
              )),
              const SizedBox(width: 12),
              Expanded(child: _StatTile(
                icon: Icons.fitness_center_outlined,
                label: 'Ejercicios',
                value: '${data.uniqueExerciseCount}',
                color: Colors.purpleAccent,
              )),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[500], letterSpacing: 1)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
