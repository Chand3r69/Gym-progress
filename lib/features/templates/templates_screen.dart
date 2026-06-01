import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/models/workout_session.dart';
import '../../shared/providers/database_provider.dart';
import '../workout/workout_controller.dart';
import 'providers/templates_provider.dart';
import 'providers/progression_provider.dart';
import 'widgets/template_card.dart';

class TemplatesScreen extends ConsumerWidget {
  const TemplatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templatesAsync = ref.watch(templateListProvider);

    return Scaffold(
      backgroundColor: AppTheme.deepBlack,
      appBar: AppBar(
        title: const Text('PLANTILLAS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _showCreateDialog(context, ref),
          ),
        ],
      ),
      body: templatesAsync.when(
        data: (templates) {
          final favorites = templates.where((t) => t.isFavorite).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              _SectionLabel(label: 'INICIO RÁPIDO'),
              const SizedBox(height: 12),
              _repeatLastWorkout(context, ref),
              const SizedBox(height: 24),
              _SectionLabel(label: 'FASES PREDEFINIDAS'),
              const SizedBox(height: 10),
              _presetPhases(context, ref),
              const SizedBox(height: 24),
              if (favorites.isNotEmpty) ...[
                _SectionLabel(label: 'FAVORITOS'),
                const SizedBox(height: 10),
                ...favorites.map((t) => TemplateCard(
                      key: ValueKey(t.id),
                      template: t,
                      onStart: () => _startFromTemplate(context, ref, t),
                      onEdit: () => _editTemplate(context, ref, t),
                    )),
                const SizedBox(height: 24),
              ],
              if (templates.isNotEmpty) ...[
                _SectionLabel(label: 'TODAS LAS PLANTILLAS'),
                const SizedBox(height: 10),
                ...templates.where((t) => !t.isFavorite).map((t) => TemplateCard(
                      key: ValueKey(t.id),
                      template: t,
                      onStart: () => _startFromTemplate(context, ref, t),
                      onEdit: () => _editTemplate(context, ref, t),
                    )),
              ],
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.neonBlue),
        ),
        error: (_, __) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.fitness_center, color: AppTheme.neonBlue, size: 48),
              const SizedBox(height: 16),
              Text(
                'Crea tu primera plantilla',
                style: TextStyle(color: Colors.grey[500], fontSize: 15),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.neonBlue,
        foregroundColor: AppTheme.deepBlack,
        icon: const Icon(Icons.add, size: 20),
        label: const Text('NUEVA PLANTILLA',
            style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
        onPressed: () => _showCreateDialog(context, ref),
      ),
    );
  }

  void _startFromTemplate(BuildContext context, WidgetRef ref, ExerciseTemplate template) {
    ref.read(templateListProvider.notifier).updateTemplate(template);
    ref.read(workoutControllerProvider.notifier).startWorkout(templateName: template.name);
    ref.read(workoutControllerProvider.notifier).addExercisesFromTemplate(template.exercises);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) context.push('/workout');
    });
  }

  void _editTemplate(BuildContext context, WidgetRef ref, ExerciseTemplate template) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) context.push('/templates/edit', extra: template);
    });
  }

  void _showCreateDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceGrey,
        title: const Text('Nueva Plantilla'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'ej: Día de Push',
            hintStyle: TextStyle(color: Colors.grey[600]),
            filled: true,
            fillColor: AppTheme.charcoal,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
          onSubmitted: (value) {
            if (value.isNotEmpty) {
              ref.read(templateListProvider.notifier).createTemplate(value, []);
              Navigator.pop(ctx);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCELAR'),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                ref.read(templateListProvider.notifier)
                    .createTemplate(nameController.text, []);
                Navigator.pop(ctx);
              }
            },
            child: const Text('CREAR', style: TextStyle(color: AppTheme.neonGreen)),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: Colors.grey[600],
        letterSpacing: 1.5,
      ),
    );
  }
}

Widget _repeatLastWorkout(BuildContext context, WidgetRef ref) {
  return GestureDetector(
    onTap: () async {
      final db = ref.read(databaseServiceProvider.notifier);
      final last = await db.getLastSession();
      if (last != null) {
        ref.read(workoutControllerProvider.notifier).startWorkout(
          templateName: '${last.templateName ?? 'Workout'} (Repeat)',
        );
        for (final ex in last.exercises) {
          ref.read(workoutControllerProvider.notifier)
              .addExercise(ex.name ?? '', muscleGroup: ex.muscleGroup);
          final exIndex = ref.read(workoutControllerProvider)!.exercises.length - 1;
          for (final set in ex.sets) {
            if (set.weight > 0 || set.reps > 0) {
              ref.read(workoutControllerProvider.notifier)
                  .updateWeight(exIndex, 0, set.weight);
              ref.read(workoutControllerProvider.notifier)
                  .updateReps(exIndex, 0, set.reps);
            }
            if (ex.sets.length > 1) {
              ref.read(workoutControllerProvider.notifier).addSet(exIndex);
            }
          }
        }
        if (context.mounted) context.push('/workout');
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No hay entrenamiento anterior')),
          );
        }
      }
    },
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.neonGreen, Color(0xFF00CC6A)],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        children: [
          Icon(Icons.replay, size: 22, color: Colors.black),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'REPETIR ÚLTIMO ENTRENO',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: Colors.black,
                    letterSpacing: 1,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Rellena pesos y series del entrenamiento anterior',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black54),
        ],
      ),
    ),
  );
}

Widget _presetPhases(BuildContext context, WidgetRef ref) {
  return Column(
    children: phasePresets.map((preset) {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppTheme.surfaceGrey,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[850]!),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              await ref.read(templateListProvider.notifier).createTemplate(
                preset.name,
                [],
                phase: preset.name,
                weekNumber: 1,
                targetProgression: preset.targetProgression,
              );
              if (context.mounted) {
                context.push('/templates/edit', extra: null);
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.neonBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.auto_awesome,
                        size: 18, color: AppTheme.neonBlue),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          preset.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          preset.description,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.charcoal,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${preset.weeks}w',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[400],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }).toList(),
  );
}
