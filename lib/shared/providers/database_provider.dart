import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/workout_session.dart';

part 'database_provider.g.dart';

@Riverpod(keepAlive: true)
Future<Isar> isarInstance(IsarInstanceRef ref) async {
  final dir = await getApplicationDocumentsDirectory();
  return Isar.open(
    [WorkoutSessionSchema, ExerciseTemplateSchema, ExerciseLibrarySchema],
    directory: dir.path,
  );
}

@Riverpod(keepAlive: true)
class DatabaseService extends _$DatabaseService {
  @override
  FutureOr<List<WorkoutSession>> build() async {
    return _getAllSessions();
  }

  Future<List<WorkoutSession>> _getAllSessions() async {
    final isar = await ref.read(isarInstanceProvider.future);
    return isar.workoutSessions.where().sortByDateDesc().findAll();
  }

  Future<void> saveSession(WorkoutSession session) async {
    final isar = await ref.read(isarInstanceProvider.future);
    await isar.writeTxn(() async {
      await isar.workoutSessions.put(session);
    });
    ref.invalidateSelf();
  }

  Future<WorkoutSession?> getLastSessionForExercise(String exerciseName) async {
    final isar = await ref.read(isarInstanceProvider.future);
    final sessions = await isar.workoutSessions.where().sortByDateDesc().findAll();
    for (final session in sessions) {
      for (final ex in session.exercises) {
        if (ex.name == exerciseName) {
          return session;
        }
      }
    }
    return null;
  }

  Future<List<WorkoutSession>> getSessionsBetweenDates(
      DateTime start, DateTime end) async {
    final isar = await ref.read(isarInstanceProvider.future);
    return isar.workoutSessions
        .where()
        .filter()
        .dateBetween(start, end)
        .sortByDateDesc()
        .findAll();
  }

  Future<void> deleteSession(Id id) async {
    final isar = await ref.read(isarInstanceProvider.future);
    await isar.writeTxn(() async {
      await isar.workoutSessions.delete(id);
    });
    ref.invalidateSelf();
  }

  // ── Template methods ──

  Future<List<ExerciseTemplate>> getAllTemplates() async {
    final isar = await ref.read(isarInstanceProvider.future);
    return isar.exerciseTemplates.where().sortByName().findAll();
  }

  Future<void> saveTemplate(ExerciseTemplate template) async {
    final isar = await ref.read(isarInstanceProvider.future);
    await isar.writeTxn(() async {
      await isar.exerciseTemplates.put(template);
    });
    ref.invalidateSelf();
  }

  Future<void> deleteTemplate(int id) async {
    final isar = await ref.read(isarInstanceProvider.future);
    await isar.writeTxn(() async {
      await isar.exerciseTemplates.delete(id);
    });
    ref.invalidateSelf();
  }

  Future<WorkoutSession?> getLastSession() async {
    final isar = await ref.read(isarInstanceProvider.future);
    return isar.workoutSessions.where().sortByDateDesc().findFirst();
  }

  // ── ExerciseLibrary methods ──

  Future<List<ExerciseLibrary>> getAllExercises() async {
    final isar = await ref.read(isarInstanceProvider.future);
    return isar.exerciseLibrarys.where().sortByName().findAll();
  }

  Future<void> saveExercise(ExerciseLibrary exercise) async {
    final isar = await ref.read(isarInstanceProvider.future);
    await isar.writeTxn(() async {
      await isar.exerciseLibrarys.put(exercise);
    });
  }

  Future<void> incrementExerciseUsage(String name) async {
    final isar = await ref.read(isarInstanceProvider.future);
    final existing = await isar.exerciseLibrarys
        .where()
        .filter()
        .nameEqualTo(name)
        .findFirst();
    if (existing != null) {
      existing.timesUsed++;
      await isar.writeTxn(() async {
        await isar.exerciseLibrarys.put(existing);
      });
    }
  }

  Future<ExerciseLibrary?> findExerciseByName(String name) async {
    final isar = await ref.read(isarInstanceProvider.future);
    return isar.exerciseLibrarys
        .where()
        .filter()
        .nameEqualTo(name)
        .findFirst();
  }

  Future<void> deleteExercise(int id) async {
    final isar = await ref.read(isarInstanceProvider.future);
    await isar.writeTxn(() async {
      await isar.exerciseLibrarys.delete(id);
    });
  }
}
