import '../../shared/models/workout_session.dart';

class FitnessCalculators {
  /// Brzycki Formula for estimated 1RM
  static double calculate1RM(double weight, int reps) {
    if (reps <= 0) return 0;
    if (reps == 1) return weight;
    return weight / (1.0278 - (0.0278 * reps));
  }

  static double calculateVolume(List<WorkoutSet> sets) {
    return sets
        .where((s) => s.isCompleted)
        .fold(0.0, (sum, s) => sum + (s.weight * s.reps));
  }

  static double calculateSessionVolume(WorkoutSession session) {
    double total = 0;
    for (var exercise in session.exercises) {
      total += calculateVolume(exercise.sets);
    }
    return total;
  }
}
