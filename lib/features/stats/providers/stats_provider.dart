import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../shared/models/workout_session.dart';
import '../../../shared/providers/database_provider.dart';

part 'stats_provider.g.dart';

@immutable
class DailyVolume {
  final DateTime date;
  final double volume;

  const DailyVolume({required this.date, required this.volume});
}

@immutable
class StatsData {
  final int totalWorkouts;
  final double totalVolume;
  final int totalDurationSeconds;
  final int uniqueExerciseCount;
  final int currentStreak;
  final int bestStreak;
  final List<DailyVolume> heatmapData;

  const StatsData({
    required this.totalWorkouts,
    required this.totalVolume,
    required this.totalDurationSeconds,
    required this.uniqueExerciseCount,
    required this.currentStreak,
    required this.bestStreak,
    required this.heatmapData,
  });
}

@riverpod
Future<StatsData> stats(StatsRef ref) async {
  final sessions = await ref.watch(databaseServiceProvider.future);
  return _computeStats(sessions);
}

StatsData _computeStats(List<WorkoutSession> sessions) {
  if (sessions.isEmpty) {
    return const StatsData(
      totalWorkouts: 0,
      totalVolume: 0,
      totalDurationSeconds: 0,
      uniqueExerciseCount: 0,
      currentStreak: 0,
      bestStreak: 0,
      heatmapData: [],
    );
  }

  final totalWorkouts = sessions.length;
  final totalVolume = sessions.fold<double>(0, (s, session) => s + session.totalVolume);
  final totalDurationSeconds = sessions.fold<int>(0, (s, session) => s + session.durationSeconds);

  final exerciseNames = <String>{};
  for (final session in sessions) {
    for (final ex in session.exercises) {
      if (ex.name != null && ex.name!.isNotEmpty) {
        exerciseNames.add(ex.name!);
      }
    }
  }
  final uniqueExerciseCount = exerciseNames.length;

  final uniqueDates = sessions
      .map((s) => DateTime(s.date.year, s.date.month, s.date.day))
      .toSet()
      .toList()
    ..sort();

  int currentStreak = 0;
  int bestStreak = 0;
  int tempStreak = 0;

  if (uniqueDates.isNotEmpty) {
    tempStreak = 1;
    bestStreak = 1;

    final today = DateTime.now();
    final lastDate = uniqueDates.last;
    final diffFromToday = today.difference(lastDate).inDays;
    if (diffFromToday > 1) {
      currentStreak = 0;
    } else {
      currentStreak = 1;
    }

    for (int i = 1; i < uniqueDates.length; i++) {
      final diff = uniqueDates[i].difference(uniqueDates[i - 1]).inDays;
      if (diff == 1) {
        tempStreak++;
      } else {
        tempStreak = 1;
      }
      if (tempStreak > bestStreak) {
        bestStreak = tempStreak;
      }
    }

    if (diffFromToday <= 1) {
      currentStreak = tempStreak;
    }
  }

  final Map<String, double> dailyVolumeMap = {};
  final yearAgo = DateTime.now().subtract(const Duration(days: 365));
  for (final session in sessions) {
    if (session.date.isBefore(yearAgo)) continue;
    final day = DateTime(session.date.year, session.date.month, session.date.day);
    final key = '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    dailyVolumeMap[key] = (dailyVolumeMap[key] ?? 0) + session.totalVolume;
  }

  final heatmapData = dailyVolumeMap.entries.map((e) {
    final parts = e.key.split('-');
    final date = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
    return DailyVolume(date: date, volume: e.value);
  }).toList()
    ..sort((a, b) => a.date.compareTo(b.date));

  return StatsData(
    totalWorkouts: totalWorkouts,
    totalVolume: totalVolume,
    totalDurationSeconds: totalDurationSeconds,
    uniqueExerciseCount: uniqueExerciseCount,
    currentStreak: currentStreak,
    bestStreak: bestStreak,
    heatmapData: heatmapData,
  );
}
