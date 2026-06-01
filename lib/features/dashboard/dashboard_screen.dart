import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/providers/database_provider.dart';
import '../workout/workout_controller.dart';
import 'providers/analytics_provider.dart';
import 'widgets/volume_chart.dart';
import 'widgets/pr_badge.dart';
import 'widgets/one_rm_chart.dart';
import 'widgets/comparison_card.dart';
import 'widgets/muscle_group_chart.dart';
import 'widgets/insight_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(analyticsProvider);

    return Scaffold(
      backgroundColor: AppTheme.deepBlack,
      appBar: AppBar(
        title: const Text('PROGRESO ENTRENO'),
        actions: [
          IconButton(
            icon: const Icon(Icons.fitness_center_outlined),
            onPressed: () => context.push('/templates'),
            tooltip: 'Plantillas',
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart_outlined),
            onPressed: () => context.push('/stats'),
            tooltip: 'Estadísticas',
          ),
          IconButton(
            icon: const Icon(Icons.menu_book_rounded),
            onPressed: () => context.push('/guide'),
            tooltip: 'Guía',
          ),
        ],
      ),
      body: analyticsAsync.when(
        data: (data) {
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(analyticsProvider);
              ref.invalidate(databaseServiceProvider);
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              children: [
                _BuildHeader(data: data),
                const SizedBox(height: 20),
                if (data.insights.isNotEmpty) ...[
                  _SectionLabel(label: 'PERSPECTIVAS'),
                  const SizedBox(height: 10),
                  ...data.insights.take(4).toList().asMap().entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InsightCard(text: entry.value, index: entry.key),
                    );
                  }),
                  const SizedBox(height: 20),
                ],
                if (data.weeklyVolumes.isNotEmpty) ...[
                  _SectionLabel(label: 'VOLUMEN SEMANAL'),
                  const SizedBox(height: 10),
                  _GlassCard(
                    child: VolumeChart(
                      volumes: data.weeklyVolumes.map((w) => w.volume).toList(),
                      labels: data.weeklyVolumes.map((w) {
                        return '${w.weekStart.month}/${w.weekStart.day}';
                      }).toList(),
                      maxVolume: data.weeklyVolumes.fold<double>(
                        0, (m, w) => w.volume > m ? w.volume : m),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                if (data.weekComparison != null &&
                    data.weekComparison!.currentSessions > 0) ...[
                  _SectionLabel(label: 'COMPARATIVA SEMANAL'),
                  const SizedBox(height: 10),
                  _GlassCard(
                    child: Column(
                      children: [
                        ComparisonCard(comparison: data.weekComparison!),
                        const SizedBox(height: 10),
                        Center(
                          child: Text(
                            _comparisonText(data.weekComparison!),
                            style: TextStyle(
                              fontSize: 12,
                              color: data.weekComparison!.volumeChangePercent >= 0
                                  ? AppTheme.neonGreen
                                  : Colors.orangeAccent,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                if (data.prRecords.length >= 3 &&
                    data.prRecords.take(3).any((pr) =>
                        _daysSince(pr.date) < 30)) ...[
                  _SectionLabel(label: 'RMs RECIENTES'),
                  const SizedBox(height: 10),
                  _GlassCard(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: data.prRecords
                          .take(5)
                          .where((pr) => _daysSince(pr.date) < 60)
                          .map((pr) => PRBadge(record: pr))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                if (data.muscleGroups.isNotEmpty) ...[
                  _SectionLabel(label: 'GRUPOS MUSCULARES'),
                  const SizedBox(height: 10),
                  _GlassCard(
                    child: MuscleGroupChart(groups: data.muscleGroups),
                  ),
                  const SizedBox(height: 20),
                ],
                if (data.totalWorkouts > 0 &&
                    data.exerciseProgress.isNotEmpty) ...[
                  _SectionLabel(label: 'PROGRESIÓN 1RM'),
                  const SizedBox(height: 10),
                  ...data.exerciseProgress.take(2).map((ex) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  ex.name,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  'Mejor: ${ex.best1RM.toStringAsFixed(0)} kg',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.neonGreen,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            OneRMChart(exercise: ex),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 20),
                ],
                _quickActions(context, ref),
                const SizedBox(height: 12),
                _startWorkoutButton(context, ref),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.neonBlue),
        ),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              '¡Completa tu primer entrenamiento para ver estadísticas!',
              style: TextStyle(color: Colors.grey[500], fontSize: 15),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.neonBlue,
        foregroundColor: AppTheme.deepBlack,
        icon: const Icon(Icons.add_circle_outline, size: 20),
        label: const Text('ENTRENO',
            style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
        onPressed: () {
          ref.read(workoutControllerProvider.notifier).startWorkout();
          context.push('/workout');
        },
      ),
    );
  }

  String _comparisonText(WeekComparison c) {
    final abs = c.volumeChangePercent.abs();
    if (c.volumeChangePercent >= 10) {
      return 'Volumen +$abs% esta semana — ¡sigue así!';
    } else if (c.volumeChangePercent >= 0) {
      return 'Volumen mantenido — la constancia gana';
    } else if (abs < 10) {
      return 'Leve bajada — recupérate y vuelve fuerte';
    } else {
      return 'Volumen -$abs% — semana de descarga o reinicio';
    }
  }

  int _daysSince(DateTime date) {
    return DateTime.now().difference(date).inDays;
  }
}

class _BuildHeader extends StatelessWidget {
  final AnalyticsData data;

  const _BuildHeader({required this.data});

  @override
  Widget build(BuildContext context) {
    final totalVolume = data.totalVolume;
    final totalWorkouts = data.totalWorkouts;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Progreso Total',
                style: TextStyle(fontSize: 13, color: Colors.grey[500]),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    totalVolume.toStringAsFixed(0),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'kg',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        _HeaderStat(label: 'Entrenos', value: '$totalWorkouts'),
        const SizedBox(width: 24),
        _HeaderStat(label: 'Ejercicios', value: '${data.exerciseProgress.length}'),
      ],
    );
  }
}

class _HeaderStat extends StatelessWidget {
  final String label;
  final String value;

  const _HeaderStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey[500]),
        ),
      ],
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

class _GlassCard extends StatelessWidget {
  final Widget child;

  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceGrey,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey[850]!),
      ),
      child: child,
    );
  }
}

Widget _quickActions(BuildContext context, WidgetRef ref) {
  return Row(
    children: [
      Expanded(
        child: GestureDetector(
          onTap: () => context.push('/guide'),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: AppTheme.surfaceGrey,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[850]!),
            ),
            child: const Column(
              children: [
                Icon(Icons.menu_book_rounded, size: 22, color: AppTheme.neonBlue),
                SizedBox(height: 6),
                Text('GUÍA', style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w700,
                  color: Colors.white, letterSpacing: 1,
                )),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: GestureDetector(
          onTap: () => context.push('/templates'),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: AppTheme.surfaceGrey,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[850]!),
            ),
            child: const Column(
              children: [
                Icon(Icons.fitness_center_outlined, size: 22, color: AppTheme.neonBlue),
                SizedBox(height: 6),
                Text('PLANTILLAS', style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w700,
                  color: Colors.white, letterSpacing: 1,
                )),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

Widget _startWorkoutButton(BuildContext context, WidgetRef ref) {
  return GestureDetector(
    onTap: () {
      ref.read(workoutControllerProvider.notifier).startWorkout();
      context.push('/workout');
    },
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.neonBlue, Color(0xFF0088CC)],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_circle_outline, size: 20),
          SizedBox(width: 10),
          Text(
            'EMPEZAR ENTRENO',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: Colors.black,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    ),
  );
}
