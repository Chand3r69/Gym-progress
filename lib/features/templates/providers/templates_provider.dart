import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../shared/models/workout_session.dart';
import '../../../shared/providers/database_provider.dart';

part 'templates_provider.g.dart';

@riverpod
class TemplateList extends _$TemplateList {
  @override
  Future<List<ExerciseTemplate>> build() async {
    final db = ref.read(databaseServiceProvider.notifier);
    return db.getAllTemplates();
  }

  Future<void> createTemplate(String name, List<Exercise> exercises,
      {String? phase, int weekNumber = 1, String? targetProgression}) async {
    final db = ref.read(databaseServiceProvider.notifier);
    final template = ExerciseTemplate()
      ..name = name
      ..exercises = _stripCompletion(exercises)
      ..phase = phase
      ..weekNumber = weekNumber
      ..targetProgression = targetProgression
      ..createdAt = DateTime.now()
      ..lastUsedAt = DateTime.now()
      ..muscleGroups = _extractMuscleGroups(exercises);
    await db.saveTemplate(template);
    ref.invalidateSelf();
  }

  Future<void> duplicateFromSession(
    String name,
    WorkoutSession session, {
    String? phase,
    int weekNumber = 1,
  }) async {
    final db = ref.read(databaseServiceProvider.notifier);
    final template = ExerciseTemplate()
      ..name = name
      ..exercises = _stripCompletion(session.exercises)
      ..phase = phase
      ..weekNumber = weekNumber
      ..createdAt = DateTime.now()
      ..lastUsedAt = DateTime.now()
      ..muscleGroups = _extractMuscleGroups(session.exercises);
    await db.saveTemplate(template);
    ref.invalidateSelf();
  }

  Future<void> toggleFavorite(ExerciseTemplate template) async {
    final db = ref.read(databaseServiceProvider.notifier);
    template.isFavorite = !template.isFavorite;
    template.lastUsedAt = DateTime.now();
    await db.saveTemplate(template);
    final current = state.valueOrNull ?? [];
    state = AsyncData(current);
  }

  Future<void> deleteTemplate(int id) async {
    final db = ref.read(databaseServiceProvider.notifier);
    await db.deleteTemplate(id);
    ref.invalidateSelf();
  }

  Future<void> updateTemplate(ExerciseTemplate template) async {
    final db = ref.read(databaseServiceProvider.notifier);
    template.muscleGroups = _extractMuscleGroups(template.exercises);
    await db.saveTemplate(template);
    ref.invalidateSelf();
  }

  List<Exercise> _stripCompletion(List<Exercise> exercises) {
    return exercises.map((ex) {
      final clean = Exercise()
        ..name = ex.name
        ..muscleGroup = ex.muscleGroup;
      for (final set in ex.sets) {
        clean.sets.add(WorkoutSet()
          ..weight = set.weight
          ..reps = set.reps
          ..rir = set.rir
          ..rpe = set.rpe
          ..restSeconds = set.restSeconds);
      }
      return clean;
    }).toList();
  }

  String? _extractMuscleGroups(List<Exercise> exercises) {
    final groups = exercises
        .map((e) => e.muscleGroup)
        .where((g) => g != null && g.isNotEmpty)
        .toSet()
        .toList();
    return groups.isNotEmpty ? groups.join(', ') : null;
  }
}

@riverpod
Future<ExerciseTemplate?> templateById(TemplateByIdRef ref, int id) async {
  final templates = await ref.watch(templateListProvider.future);
  try {
    return templates.firstWhere((t) => t.id == id);
  } catch (_) {
    return null;
  }
}
