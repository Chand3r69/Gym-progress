import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/workout_session.dart';
import '../providers/templates_provider.dart';

class TemplateCard extends ConsumerWidget {
  final ExerciseTemplate template;
  final VoidCallback onStart;
  final VoidCallback onEdit;

  const TemplateCard({
    super.key,
    required this.template,
    required this.onStart,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceGrey,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: template.isFavorite
              ? AppTheme.neonGreen.withValues(alpha: 0.2)
              : Colors.grey[850]!,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onStart,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _PhaseBadge(template: template),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        template.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    _FavButton(template: template),
                    const SizedBox(width: 4),
                    _EditButton(onTap: onEdit),
                  ],
                ),
                const SizedBox(height: 8),
                _TemplateMeta(template: template),
                const SizedBox(height: 10),
                _ExerciseChips(exercises: template.exercises),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhaseBadge extends StatelessWidget {
  final ExerciseTemplate template;

  const _PhaseBadge({required this.template});

  @override
  Widget build(BuildContext context) {
    if (template.phase == null && !template.isDeload) {
      return const SizedBox.shrink();
    }

    final label = template.isDeload
        ? 'DESCARGA'
        : 'S${template.weekNumber}';
    final color = template.isDeload
        ? Colors.orangeAccent
        : AppTheme.neonBlue;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _FavButton extends ConsumerWidget {
  final ExerciseTemplate template;

  const _FavButton({required this.template});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        ref.read(templateListProvider.notifier).toggleFavorite(template);
      },
      child: Icon(
        template.isFavorite ? Icons.star : Icons.star_border,
        size: 20,
        color: template.isFavorite ? Colors.amber : Colors.grey[600],
      ),
    );
  }
}

class _EditButton extends StatelessWidget {
  final VoidCallback onTap;

  const _EditButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.grey[800],
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(Icons.edit_outlined, size: 14, color: Colors.grey[400]),
      ),
    );
  }
}

class _TemplateMeta extends StatelessWidget {
  final ExerciseTemplate template;

  const _TemplateMeta({required this.template});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _MiniStat(
          icon: Icons.fitness_center,
          label: '${template.exercises.length} ej',
        ),
        const SizedBox(width: 16),
        if (template.targetProgression != null)
          _MiniStat(
            icon: Icons.trending_up,
            label: template.targetProgression!,
          ),
        const SizedBox(width: 16),
        if (template.muscleGroups != null && template.muscleGroups!.isNotEmpty)
          Expanded(
            child: Text(
              template.muscleGroups!,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MiniStat({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: Colors.grey[500]),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
      ],
    );
  }
}

class _ExerciseChips extends StatelessWidget {
  final List<Exercise> exercises;

  const _ExerciseChips({required this.exercises});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: exercises.take(6).map((ex) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.grey[850],
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            ex.name ?? '',
            style: TextStyle(fontSize: 11, color: Colors.grey[400]),
          ),
        );
      }).toList(),
    );
  }
}
