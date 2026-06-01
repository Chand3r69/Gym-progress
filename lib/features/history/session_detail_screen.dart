import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/models/workout_session.dart';
import '../../core/utils/fitness_calculators.dart';

class SessionDetailScreen extends ConsumerWidget {
  final WorkoutSession session;

  const SessionDetailScreen({super.key, required this.session});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateStr =
        '${session.date.day}/${session.date.month}/${session.date.year}';
    final timeStr = session.durationSeconds > 0
        ? '${session.durationSeconds ~/ 60} min ${session.durationSeconds % 60}s'
        : '';

    return Scaffold(
      backgroundColor: AppTheme.deepBlack,
      appBar: AppBar(
        title: Text(session.templateName ?? 'Detalle Entreno'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceGrey,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey[850]!),
            ),
            child: Row(
              children: [
                _InfoChip(label: 'Fecha', value: dateStr, icon: Icons.calendar_today),
                const SizedBox(width: 16),
                if (timeStr.isNotEmpty)
                  _InfoChip(label: 'Duración', value: timeStr, icon: Icons.timer_outlined),
                const Spacer(),
                Column(
                  children: [
                    Text(
                      session.totalVolume.toStringAsFixed(0),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.neonGreen,
                      ),
                    ),
                    Text('kg total',
                        style: TextStyle(color: Colors.grey[500], fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ...session.exercises.asMap().entries.map((entry) {
            final ex = entry.value;
            final exVolume = FitnessCalculators.calculateVolume(ex.sets);
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.surfaceGrey,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[850]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.fitness_center, color: AppTheme.neonBlue, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          ex.name ?? 'Ejercicio',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (ex.muscleGroup != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.neonBlue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            ex.muscleGroup!,
                            style: TextStyle(
                              fontSize: 10,
                              color: AppTheme.neonBlue.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                      const SizedBox(width: 8),
                      Text(
                        '${exVolume.toStringAsFixed(0)} kg',
                        style: const TextStyle(
                          color: AppTheme.neonGreen,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...ex.sets.asMap().entries.map((sEntry) {
                    final set = sEntry.value;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 24,
                            child: Text(
                              '${sEntry.key + 1}',
                              style: TextStyle(
                                fontSize: 12,
                                color: set.isCompleted ? AppTheme.neonGreen : Colors.grey[600],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${set.weight.toStringAsFixed(1)} kg × ${set.reps}',
                            style: TextStyle(
                              fontSize: 13,
                              color: set.isCompleted ? Colors.white : Colors.grey[500],
                            ),
                          ),
                          const Spacer(),
                          if (set.isCompleted)
                            const Icon(Icons.check_circle, color: AppTheme.neonGreen, size: 14),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoChip({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey[500]),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 9, color: Colors.grey[600])),
            Text(value, style: const TextStyle(fontSize: 12, color: Colors.white)),
          ],
        ),
      ],
    );
  }
}
