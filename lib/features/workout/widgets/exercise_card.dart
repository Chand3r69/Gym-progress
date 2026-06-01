import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../workout_controller.dart';
import 'set_row.dart';

class ExerciseCard extends ConsumerStatefulWidget {
  final int exerciseIndex;
  final String? lastWorkoutValue;

  const ExerciseCard({
    super.key,
    required this.exerciseIndex,
    this.lastWorkoutValue,
  });

  @override
  ConsumerState<ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends ConsumerState<ExerciseCard> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(workoutControllerProvider)!;
    final exercise = session.exercises[widget.exerciseIndex];
    final completedSets = exercise.sets.where((s) => s.isCompleted).length;
    final totalSets = exercise.sets.length;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              child: Row(
                children: [
                  const Icon(Icons.fitness_center, color: AppTheme.neonBlue, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      exercise.name ?? 'Ejercicio',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (exercise.muscleGroup != null)
                    Container(
                      margin: const EdgeInsets.only(right: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.neonBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        exercise.muscleGroup!,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.neonBlue.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                  Text(
                    '$completedSets/$totalSets',
                    style: TextStyle(
                      fontSize: 12,
                      color: completedSets == totalSets && totalSets > 0
                          ? AppTheme.neonGreen
                          : Colors.grey[500],
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _isExpanded ? 0.25 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.chevron_right, color: Colors.grey[600], size: 20),
                  ),
                ],
              ),
            ),
            if (widget.lastWorkoutValue != null)
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 4),
                child: Text(
                  'Prev: ${widget.lastWorkoutValue}',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: _isExpanded
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        const _SetHeaderRow(),
                        const SizedBox(height: 4),
                        ...List.generate(exercise.sets.length, (i) {
                          return SetRow(
                            key: ValueKey('set-${widget.exerciseIndex}-$i'),
                            exerciseIndex: widget.exerciseIndex,
                            setIndex: i,
                          );
                        }),
                        const SizedBox(height: 8),
                        _AddSetButton(exerciseIndex: widget.exerciseIndex),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetHeaderRow extends StatelessWidget {
  const _SetHeaderRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        SizedBox(width: 28),
        SizedBox(width: 4),
        Expanded(
          flex: 3,
          child: Text('PESO', textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 10, letterSpacing: 1)),
        ),
        SizedBox(width: 4),
        Expanded(
          flex: 2,
          child: Text('REPS', textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 10, letterSpacing: 1)),
        ),
        SizedBox(width: 40),
        SizedBox(width: 28),
      ],
    );
  }
}

class _AddSetButton extends ConsumerWidget {
  final int exerciseIndex;

  const _AddSetButton({required this.exerciseIndex});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        style: TextButton.styleFrom(
          foregroundColor: AppTheme.neonGreen,
          backgroundColor: AppTheme.neonGreen.withValues(alpha: 0.05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(
              color: AppTheme.neonGreen.withValues(alpha: 0.2),
              style: BorderStyle.solid,
            ),
          ),
        ),
        onPressed: () {
          ref.read(workoutControllerProvider.notifier).addSet(exerciseIndex);
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, size: 16, color: AppTheme.neonGreen),
            const SizedBox(width: 6),
            const Text('AÑADIR SERIE', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
