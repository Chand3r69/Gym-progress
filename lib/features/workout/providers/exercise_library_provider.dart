import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../shared/models/workout_session.dart';
import '../../../shared/providers/database_provider.dart';

part 'exercise_library_provider.g.dart';

String normalizeExerciseName(String name) {
  return name.trim().toLowerCase();
}

@riverpod
class ExerciseLibraryNotifier extends _$ExerciseLibraryNotifier {
  @override
  Future<List<ExerciseLibrary>> build() async {
    final db = ref.read(databaseServiceProvider.notifier);
    return db.getAllExercises();
  }

  Future<void> addExercise(String name, {String? muscleGroup}) async {
    final db = ref.read(databaseServiceProvider.notifier);
    final normalized = normalizeExerciseName(name);
    final existing = await db.findExerciseByName(normalized);

    if (existing != null) {
      existing.timesUsed++;
      existing.muscleGroup ??= muscleGroup;
      await db.saveExercise(existing);
    } else {
      await db.saveExercise(ExerciseLibrary()
        ..name = name.trim()
        ..muscleGroup = muscleGroup
        ..timesUsed = 1
        ..createdAt = DateTime.now()
        ..isCustom = true);
    }
    ref.invalidateSelf();
  }

  Future<void> incrementUsage(String name) async {
    final db = ref.read(databaseServiceProvider.notifier);
    await db.incrementExerciseUsage(name);
    ref.invalidateSelf();
  }

  Future<void> deleteExercise(int id) async {
    final db = ref.read(databaseServiceProvider.notifier);
    await db.deleteExercise(id);
    ref.invalidateSelf();
  }
}
