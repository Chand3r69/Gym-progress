import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../shared/models/workout_session.dart';
import '../../core/utils/fitness_calculators.dart';
import '../../shared/providers/database_provider.dart';

part 'workout_controller.g.dart';

@Riverpod(keepAlive: true)
class WorkoutController extends _$WorkoutController {
  @override
  WorkoutSession? build() {
    return null;
  }

  void startWorkout({String? templateName}) {
    WakelockPlus.enable();
    state = WorkoutSession()
      ..date = DateTime.now()
      ..templateName = templateName
      ..exercises = []
      ..activeExerciseIndex = 0
      ..activeSetIndex = 0;
  }

  void addExercise(String name, {String? muscleGroup}) {
    if (state == null) return;

    final newExercise = Exercise()
      ..name = name
      ..muscleGroup = muscleGroup
      ..sets = [WorkoutSet()];

    state = WorkoutSession()
      ..id = state!.id
      ..date = state!.date
      ..templateName = state!.templateName
      ..exercises = [...state!.exercises, newExercise]
      ..notes = state!.notes
      ..totalVolume = state!.totalVolume
      ..activeExerciseIndex = state!.exercises.length
      ..activeSetIndex = 0;
  }

  void addExercisesFromTemplate(List<Exercise> exercises) {
    if (state == null) return;

    final newExercises = exercises.map((e) {
      final ex = Exercise()
        ..name = e.name
        ..muscleGroup = e.muscleGroup;
      for (final s in e.sets) {
        ex.sets.add(WorkoutSet()
          ..weight = s.weight
          ..reps = s.reps
          ..rir = s.rir
          ..rpe = s.rpe
          ..restSeconds = s.restSeconds);
      }
      return ex;
    }).toList();

    state = WorkoutSession()
      ..id = state!.id
      ..date = state!.date
      ..templateName = state!.templateName
      ..exercises = newExercises
      ..notes = state!.notes
      ..totalVolume = state!.totalVolume
      ..activeExerciseIndex = 0
      ..activeSetIndex = 0;
  }

  void addSet(int exerciseIndex) {
    if (state == null) return;
    if (exerciseIndex >= state!.exercises.length) return;

    final exercises = List<Exercise>.from(state!.exercises);
    final exercise = exercises[exerciseIndex];
    final sets = List<WorkoutSet>.from(exercise.sets);
    sets.add(WorkoutSet());

    exercise.sets = sets;
    state = state!.copyWith(exercises: exercises)
      ..activeExerciseIndex = exerciseIndex
      ..activeSetIndex = sets.length - 1;
  }

  void removeSet(int exerciseIndex, int setIndex) {
    if (state == null) return;
    if (exerciseIndex >= state!.exercises.length) return;

    final exercises = List<Exercise>.from(state!.exercises);
    final exercise = exercises[exerciseIndex];
    final sets = List<WorkoutSet>.from(exercise.sets);
    if (setIndex >= sets.length) return;

    sets.removeAt(setIndex);
    exercise.sets = sets;
    exercises[exerciseIndex] = exercise;

    state = state!.copyWith(exercises: exercises);
  }

  void duplicatePreviousSet(int exerciseIndex, int currentSetIndex) {
    if (state == null) return;
    if (currentSetIndex <= 0) return;

    final exercises = List<Exercise>.from(state!.exercises);
    final exercise = exercises[exerciseIndex];
    final sets = List<WorkoutSet>.from(exercise.sets);
    final prev = sets[currentSetIndex - 1];

    final newSet = WorkoutSet()
      ..weight = prev.weight
      ..reps = prev.reps;

    sets.insert(currentSetIndex + 1, newSet);
    exercise.sets = sets;
    state = state!.copyWith(exercises: exercises)
      ..activeExerciseIndex = exerciseIndex
      ..activeSetIndex = currentSetIndex + 1;
  }

  void updateWeight(int exerciseIndex, int setIndex, double weight) {
    if (state == null) return;

    final exercises = List<Exercise>.from(state!.exercises);
    final exercise = exercises[exerciseIndex];
    final sets = List<WorkoutSet>.from(exercise.sets);
    sets[setIndex].weight = weight;
    exercise.sets = sets;

    state = state!.copyWith(exercises: exercises);
  }

  void updateReps(int exerciseIndex, int setIndex, int reps) {
    if (state == null) return;

    final exercises = List<Exercise>.from(state!.exercises);
    final exercise = exercises[exerciseIndex];
    final sets = List<WorkoutSet>.from(exercise.sets);
    sets[setIndex].reps = reps;
    exercise.sets = sets;

    state = state!.copyWith(exercises: exercises);
  }

  void toggleSetComplete(int exerciseIndex, int setIndex) {
    if (state == null) return;

    final exercises = List<Exercise>.from(state!.exercises);
    final exercise = exercises[exerciseIndex];
    final sets = List<WorkoutSet>.from(exercise.sets);
    final set = sets[setIndex];

    set.isCompleted = !set.isCompleted;

    if (set.isCompleted) {
      set.estimated1RM = FitnessCalculators.calculate1RM(set.weight, set.reps);
    }

    exercise.sets = sets;
    state = state!.copyWith(exercises: exercises)
      ..totalVolume = FitnessCalculators.calculateSessionVolume(state!);
  }

  void focusSet(int exerciseIndex, int setIndex) {
    if (state == null) return;
    state = state!.copyWith()
      ..activeExerciseIndex = exerciseIndex
      ..activeSetIndex = setIndex;
  }

  Future<String?> getLastWorkoutForExercise(String exerciseName) async {
    final session = await ref.read(databaseServiceProvider.notifier)
        .getLastSessionForExercise(exerciseName);
    if (session == null) return null;

    for (final ex in session.exercises) {
      if (ex.name == exerciseName && ex.sets.isNotEmpty) {
        final lastSet = ex.sets.lastWhere(
          (s) => s.isCompleted && s.weight > 0,
          orElse: () => ex.sets.last,
        );
        if (lastSet.weight > 0) {
          return '${lastSet.weight.toStringAsFixed(1)} kg \u00d7 ${lastSet.reps}';
        }
      }
    }
    return null;
  }

  Future<void> finishWorkout() async {
    if (state == null) return;

    state!.durationSeconds = DateTime.now().difference(state!.date).inSeconds;
    state!.totalVolume = FitnessCalculators.calculateSessionVolume(state!);

    await ref.read(databaseServiceProvider.notifier).saveSession(state!);
    WakelockPlus.disable();
    state = null;
  }

  void cancelWorkout() {
    WakelockPlus.disable();
    state = null;
  }
}
