import 'package:isar/isar.dart';

part 'workout_session.g.dart';

enum MuscleGroup {
  pecho,
  espalda,
  piernas,
  hombros,
  brazos,
  core,
  cardio;
}

@collection
class WorkoutSession {
  Id id = Isar.autoIncrement;

  late DateTime date;
  
  int durationSeconds = 0;
  
  List<Exercise> exercises = [];
  
  double totalVolume = 0;
  
  String? notes;
  
  String? templateName;
  int? templateId;

  @ignore
  int activeExerciseIndex = 0;

  @ignore
  int activeSetIndex = 0;

  WorkoutSession copyWith({
    List<Exercise>? exercises,
    double? totalVolume,
  }) {
    return WorkoutSession()
      ..id = id
      ..date = date
      ..durationSeconds = durationSeconds
      ..exercises = exercises ?? this.exercises
      ..totalVolume = totalVolume ?? this.totalVolume
      ..notes = notes
      ..templateName = templateName
      ..templateId = templateId
      ..activeExerciseIndex = activeExerciseIndex
      ..activeSetIndex = activeSetIndex;
  }
}

@embedded
class Exercise {
  String? name;
  List<WorkoutSet> sets = [];
  String? muscleGroup;
}

@embedded
class WorkoutSet {
  double weight = 0;
  int reps = 0;
  int? rir;
  double? rpe;
  int? restSeconds;
  bool isCompleted = false;
  double? estimated1RM;
}

@collection
class ExerciseTemplate {
  Id id = Isar.autoIncrement;
  
  late String name;
  List<Exercise> exercises = [];
  String? notes;
  String? phase;
  int weekNumber = 1;
  bool isDeload = false;
  bool isFavorite = false;
  String? targetProgression;
  late DateTime createdAt;
  DateTime? lastUsedAt;
  String? muscleGroups;
}

@collection
class ExerciseLibrary {
  Id id = Isar.autoIncrement;
  late String name;
  String? muscleGroup;
  int timesUsed = 0;
  late DateTime createdAt;
  bool isCustom = false;
}
