import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../shared/models/workout_session.dart';
import '../../../shared/providers/database_provider.dart';
import '../../../core/utils/fitness_calculators.dart';

part 'analytics_provider.g.dart';

@immutable
class WeeklyVolume {
  final DateTime weekStart;
  final double volume;
  final int sessionCount;

  const WeeklyVolume({
    required this.weekStart,
    required this.volume,
    required this.sessionCount,
  });
}

@immutable
class PRRecord {
  final String exerciseName;
  final double weight;
  final int reps;
  final double estimated1RM;
  final DateTime date;
  final PRType type;

  const PRRecord({
    required this.exerciseName,
    required this.weight,
    required this.reps,
    required this.estimated1RM,
    required this.date,
    required this.type,
  });
}

enum PRType { weight, volume, oneRM }

@immutable
class MuscleGroupData {
  final String name;
  final double volume;
  final double percentage;

  const MuscleGroupData({
    required this.name,
    required this.volume,
    required this.percentage,
  });
}

@immutable
class WeekComparison {
  final double currentVolume;
  final double previousVolume;
  final double volumeChangePercent;
  final int currentSessions;
  final int previousSessions;

  const WeekComparison({
    required this.currentVolume,
    required this.previousVolume,
    required this.volumeChangePercent,
    required this.currentSessions,
    required this.previousSessions,
  });
}

@immutable
class ExerciseProgress {
  final String name;
  final String? muscleGroup;
  final List<VolumePoint> volumeHistory;
  final List<OneRMPoint> oneRmHistory;
  final double best1RM;
  final PRRecord? latestPR;

  const ExerciseProgress({
    required this.name,
    this.muscleGroup,
    required this.volumeHistory,
    required this.oneRmHistory,
    required this.best1RM,
    this.latestPR,
  });
}

@immutable
class VolumePoint {
  final DateTime date;
  final double volume;

  const VolumePoint({required this.date, required this.volume});
}

@immutable
class OneRMPoint {
  final DateTime date;
  final double estimated1RM;

  const OneRMPoint({required this.date, required this.estimated1RM});
}

@immutable
class AnalyticsData {
  final List<WeeklyVolume> weeklyVolumes;
  final List<PRRecord> prRecords;
  final List<ExerciseProgress> exerciseProgress;
  final WeekComparison? weekComparison;
  final List<MuscleGroupData> muscleGroups;
  final List<String> insights;
  final int totalWorkouts;
  final double totalVolume;

  const AnalyticsData({
    required this.weeklyVolumes,
    required this.prRecords,
    required this.exerciseProgress,
    this.weekComparison,
    required this.muscleGroups,
    required this.insights,
    required this.totalWorkouts,
    required this.totalVolume,
  });
}

@riverpod
Future<AnalyticsData> analytics(AnalyticsRef ref) async {
  final sessions = await ref.watch(databaseServiceProvider.future);
  return _computeAnalytics(sessions);
}

AnalyticsData _computeAnalytics(List<WorkoutSession> sessions) {
  if (sessions.isEmpty) {
    return const AnalyticsData(
      weeklyVolumes: [],
      prRecords: [],
      exerciseProgress: [],
      muscleGroups: [],
      insights: [],
      totalWorkouts: 0,
      totalVolume: 0,
    );
  }

  final weeklyVolumes = _computeWeeklyVolumes(sessions);
  final prRecords = _detectPRs(sessions);
  final exerciseProgress = _computeExerciseProgress(sessions);
  final weekComparison = _computeWeekComparison(sessions);
  final muscleGroups = _computeMuscleGroups(sessions);
  final insights = _generateInsights(
    weekComparison,
    prRecords,
    exerciseProgress,
    sessions,
  );
  final totalWorkouts = sessions.length;
  final totalVolume = sessions.fold<double>(0, (sum, s) => sum + s.totalVolume);

  return AnalyticsData(
    weeklyVolumes: weeklyVolumes,
    prRecords: prRecords,
    exerciseProgress: exerciseProgress,
    weekComparison: weekComparison,
    muscleGroups: muscleGroups,
    insights: insights,
    totalWorkouts: totalWorkouts,
    totalVolume: totalVolume,
  );
}

List<WeeklyVolume> _computeWeeklyVolumes(List<WorkoutSession> sessions) {
  final Map<int, double> weeklyVolume = {};
  final Map<int, int> weeklySessions = {};

  for (final session in sessions) {
    final weekNumber = _weekNumber(session.date);
    weeklyVolume[weekNumber] =
        (weeklyVolume[weekNumber] ?? 0) + session.totalVolume;
    weeklySessions[weekNumber] = (weeklySessions[weekNumber] ?? 0) + 1;
  }

  final sortedWeeks = weeklyVolume.keys.toList()..sort();
  return sortedWeeks.map((week) {
    return WeeklyVolume(
      weekStart: _weekStartFromNumber(week, sessions),
      volume: weeklyVolume[week]!,
      sessionCount: weeklySessions[week] ?? 0,
    );
  }).toList();
}

int _weekNumber(DateTime date) {
  final epoch = DateTime(2024);
  return date.difference(epoch).inDays ~/ 7;
}

DateTime _weekStartFromNumber(int weekNumber, List<WorkoutSession> sessions) {
  for (final s in sessions) {
    if (_weekNumber(s.date) == weekNumber) {
      return s.date.subtract(Duration(days: s.date.weekday - 1));
    }
  }
  return DateTime.now();
}

List<PRRecord> _detectPRs(List<WorkoutSession> sessions) {
  final Map<String, PRRecord> bestByExercise = {};
  final List<PRRecord> prs = [];

  for (final session in sessions) {
    for (final exercise in session.exercises) {
      final name = exercise.name ?? '';
      if (name.isEmpty) continue;

      for (final set in exercise.sets) {
        if (!set.isCompleted || set.weight <= 0) continue;

        final oneRM = set.estimated1RM ??
            FitnessCalculators.calculate1RM(set.weight, set.reps);

        final existing = bestByExercise[name];
        final isNewPR = existing == null ||
            set.weight > existing.weight ||
            (set.weight == existing.weight && set.reps > existing.reps) ||
            oneRM > existing.estimated1RM;

        if (isNewPR) {
          final type = _determinePRType(existing, set, oneRM);
          final record = PRRecord(
            exerciseName: name,
            weight: set.weight,
            reps: set.reps,
            estimated1RM: oneRM,
            date: session.date,
            type: type,
          );
          bestByExercise[name] = record;
          prs.add(record);
        }
      }
    }
  }

  prs.sort((a, b) => b.date.compareTo(a.date));
  return prs;
}

PRType _determinePRType(PRRecord? existing, WorkoutSet set, double oneRM) {
  if (existing == null) return PRType.weight;
  if (set.weight > existing.weight) return PRType.weight;
  if (set.reps > existing.reps && set.weight >= existing.weight * 0.95) {
    return PRType.volume;
  }
  return PRType.oneRM;
}

List<ExerciseProgress> _computeExerciseProgress(
    List<WorkoutSession> sessions) {
  final Map<String, List<VolumePoint>> volumeHistory = {};
  final Map<String, List<OneRMPoint>> oneRmHistory = {};
  final Map<String, String?> muscleGroups = {};

  for (final session in sessions) {
    for (final exercise in session.exercises) {
      final name = exercise.name ?? '';
      if (name.isEmpty) continue;

      muscleGroups[name] = exercise.muscleGroup;

      final exVolume = FitnessCalculators.calculateVolume(exercise.sets);
      if (exVolume > 0) {
        volumeHistory.putIfAbsent(name, () => []);
        volumeHistory[name]!.add(VolumePoint(
          date: session.date,
          volume: exVolume,
        ));
      }

      for (final set in exercise.sets) {
        if (set.isCompleted && set.estimated1RM != null && set.estimated1RM! > 0) {
          oneRmHistory.putIfAbsent(name, () => []);
          oneRmHistory[name]!.add(OneRMPoint(
            date: session.date,
            estimated1RM: set.estimated1RM!,
          ));
        }
      }
    }
  }

  final allPRs = _detectPRs(sessions);

  return volumeHistory.keys.map((name) {
    final prs = allPRs.where((p) => p.exerciseName == name).toList();
    return ExerciseProgress(
      name: name,
      muscleGroup: muscleGroups[name],
      volumeHistory: volumeHistory[name] ?? [],
      oneRmHistory: oneRmHistory[name] ?? [],
      best1RM: oneRmHistory[name]?.fold<double>(
              0, (max, p) => p.estimated1RM > max ? p.estimated1RM : max) ??
          0,
      latestPR: prs.isNotEmpty ? prs.first : null,
    );
  }).toList()
    ..sort((a, b) => b.volumeHistory.fold<double>(0, (s, p) => s + p.volume)
        .compareTo(a.volumeHistory.fold<double>(0, (s, p) => s + p.volume)));
}

WeekComparison? _computeWeekComparison(List<WorkoutSession> sessions) {
  final now = DateTime.now();
  final currentStart =
      DateTime(now.year, now.month, now.day - (now.weekday - 1));
  final previousStart = currentStart.subtract(const Duration(days: 7));

  double currentVolume = 0;
  double previousVolume = 0;
  int currentSessions = 0;
  int previousSessions = 0;

  for (final session in sessions) {
    final date = session.date;
    if (date.isAfter(currentStart.subtract(const Duration(hours: 1)))) {
      currentVolume += session.totalVolume;
      currentSessions++;
    } else if (date
            .isAfter(previousStart.subtract(const Duration(hours: 1))) &&
        date.isBefore(currentStart)) {
      previousVolume += session.totalVolume;
      previousSessions++;
    }
  }

  final changePercent = previousVolume > 0
      ? ((currentVolume - previousVolume) / previousVolume) * 100
      : currentVolume > 0
          ? 100.0
          : 0.0;

  return WeekComparison(
    currentVolume: currentVolume,
    previousVolume: previousVolume,
    volumeChangePercent: changePercent,
    currentSessions: currentSessions,
    previousSessions: previousSessions,
  );
}

List<MuscleGroupData> _computeMuscleGroups(List<WorkoutSession> sessions) {
  final Map<String, double> groupVolume = {};

  for (final session in sessions) {
    for (final exercise in session.exercises) {
      final group = exercise.muscleGroup ?? 'Other';
      final volume = FitnessCalculators.calculateVolume(exercise.sets);
      groupVolume[group] = (groupVolume[group] ?? 0) + volume;
    }
  }

  final total = groupVolume.values.fold<double>(0, (a, b) => a + b);
  if (total <= 0) return [];

  final sorted = groupVolume.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  return sorted.map((e) => MuscleGroupData(
    name: e.key,
    volume: e.value,
    percentage: (e.value / total) * 100,
  )).toList();
}

List<String> _generateInsights(
  WeekComparison? comparison,
  List<PRRecord> prs,
  List<ExerciseProgress> progress,
  List<WorkoutSession> sessions,
) {
  final insights = <String>[];

  if (comparison != null && comparison.currentSessions > 0) {
    if (comparison.volumeChangePercent.abs() >= 1) {
      final direction =
          comparison.volumeChangePercent > 0 ? 'aumentó' : 'disminuyó';
      final arrow = comparison.volumeChangePercent > 0 ? '+' : '';
      insights.add(
        'Volumen $direction $arrow${comparison.volumeChangePercent.abs().toStringAsFixed(0)}% '
        'esta semana vs la anterior',
      );
    }

    if (comparison.currentSessions > comparison.previousSessions) {
      insights.add(
        'Entrenaste ${comparison.currentSessions}x esta semana — '
        'subió de ${comparison.previousSessions}x la anterior',
      );
    } else if (comparison.currentSessions >= 4) {
      insights.add(
        'Entrenamiento constante esta semana con ${comparison.currentSessions} sesiones',
      );
    }
  }

  for (final pr in prs.take(3)) {
    final typeText = pr.type == PRType.weight
        ? 'Nuevo RM de peso'
        : pr.type == PRType.oneRM
            ? 'Nueva 1RM estimada'
            : 'Nuevo RM de volumen';
    insights.add(
      '$typeText en ${pr.exerciseName}: ${pr.weight.toStringAsFixed(1)} kg × ${pr.reps}',
    );
  }

  final consecutiveDays = _computeConsecutiveDays(sessions);
  if (consecutiveDays.isNotEmpty) {
    final maxStreak = consecutiveDays.values.reduce(
        (a, b) => a > b ? a : b);
    if (maxStreak >= 5) {
      insights.add(
        '¡Constancia increíble — $maxStreak días seguidos!',
      );
    } else if (maxStreak >= 3) {
      insights.add(
        'Racha de $maxStreak días — sigue así',
      );
    }
  }

  for (final ex in progress.take(2)) {
    if (ex.volumeHistory.length >= 2) {
      final first = ex.volumeHistory.first.volume;
      final last = ex.volumeHistory.last.volume;
      if (first > 0) {
        final change = ((last - first) / first) * 100;
        if (change.abs() >= 5) {
          final direction = change > 0 ? 'aumentó' : 'disminuyó';
          insights.add(
            'Volumen de ${ex.name} $direction ${change.abs().toStringAsFixed(0)}% en tus sesiones',
          );
        }
      }
    }
  }

  if (sessionCountLast7Days(sessions) >= 5) {
    insights.add(
      'Has entrenado ${sessionCountLast7Days(sessions)} días en los últimos 7 — '
      '¡gran dedicación!',
    );
  }

  return insights;
}

int sessionCountLast7Days(List<WorkoutSession> sessions) {
  final weekAgo = DateTime.now().subtract(const Duration(days: 7));
  return sessions
      .where((s) => s.date.isAfter(weekAgo))
      .map((s) => DateTime(s.date.year, s.date.month, s.date.day))
      .toSet()
      .length;
}

Map<String, int> _computeConsecutiveDays(List<WorkoutSession> sessions) {
  if (sessions.isEmpty) return {};

  final uniqueDates = sessions
      .map((s) => DateTime(s.date.year, s.date.month, s.date.day))
      .toSet()
      .toList()
    ..sort();

  final Map<String, int> streaks = {};
  int currentStreak = 1;
  streaks[_formatDate(uniqueDates.first)] = currentStreak;

  for (int i = 1; i < uniqueDates.length; i++) {
    final diff = uniqueDates[i].difference(uniqueDates[i - 1]).inDays;
    if (diff == 1) {
      currentStreak++;
    } else {
      currentStreak = 1;
    }
    streaks[_formatDate(uniqueDates[i])] = currentStreak;
  }

  return streaks;
}

String _formatDate(DateTime date) {
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
