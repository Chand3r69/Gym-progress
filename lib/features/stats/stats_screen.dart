import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/providers/database_provider.dart';
import '../dashboard/providers/analytics_provider.dart';
import 'providers/stats_provider.dart';
import 'widgets/general_stats_card.dart';
import 'widgets/streak_card.dart';
import 'widgets/heatmap_widget.dart';
import 'widgets/exercise_progress_card.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(statsProvider);
    final analyticsAsync = ref.watch(analyticsProvider);

    return Scaffold(
      backgroundColor: AppTheme.deepBlack,
      appBar: AppBar(
        title: const Text('ESTADÍSTICAS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(statsProvider);
              ref.invalidate(analyticsProvider);
              ref.invalidate(databaseServiceProvider);
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(statsProvider);
          ref.invalidate(analyticsProvider);
          ref.invalidate(databaseServiceProvider);
        },
        child: statsAsync.when(
          data: (stats) {
            return analyticsAsync.when(
              data: (analytics) {
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  children: [
                    const _SectionLabel(label: 'RESUMEN GENERAL'),
                    const SizedBox(height: 10),
                    GeneralStatsCard(data: stats),
                    const SizedBox(height: 20),
                    const _SectionLabel(label: 'RACHA DE ENTRENO'),
                    const SizedBox(height: 10),
                    StreakCard(
                      currentStreak: stats.currentStreak,
                      bestStreak: stats.bestStreak,
                    ),
                    const SizedBox(height: 20),
                    if (stats.heatmapData.isNotEmpty) ...[
                      const _SectionLabel(label: 'CALENDARIO DE ENTRENOS'),
                      const SizedBox(height: 10),
                      _GlassCard(
                        child: HeatmapWidget(data: stats.heatmapData),
                      ),
                      const SizedBox(height: 20),
                    ],
                    if (analytics.weeklyVolumes.isNotEmpty) ...[
                      const _SectionLabel(label: 'VOLUMEN SEMANAL'),
                      const SizedBox(height: 10),
                      _WeeklyVolumeChart(weeklyVolumes: analytics.weeklyVolumes),
                      const SizedBox(height: 20),
                    ],
                    if (analytics.exerciseProgress.length >= 2) ...[
                      const _SectionLabel(label: 'PROGRESIÓN POR EJERCICIO'),
                      const SizedBox(height: 10),
                      ExerciseProgressCard(exercises: analytics.exerciseProgress),
                      const SizedBox(height: 20),
                    ],
                    if (analytics.muscleGroups.isNotEmpty) ...[
                      const _SectionLabel(label: 'GRUPOS MUSCULARES'),
                      const SizedBox(height: 10),
                      _GlassCard(
                        child: _MusclePieChart(groups: analytics.muscleGroups),
                      ),
                      const SizedBox(height: 20),
                    ],
                    if (analytics.prRecords.isNotEmpty) ...[
                      const _SectionLabel(label: 'RÉCORDS PERSONALES'),
                      const SizedBox(height: 10),
                      _PRSection(records: analytics.prRecords),
                      const SizedBox(height: 20),
                    ],
                    if (analytics.insights.isNotEmpty) ...[
                      const _SectionLabel(label: 'PERSPECTIVAS'),
                      const SizedBox(height: 10),
                      ...analytics.insights.take(6).toList().asMap().entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _InsightTile(text: entry.value, index: entry.key),
                        );
                      }),
                      const SizedBox(height: 20),
                    ],
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.neonBlue)),
              error: (err, _) => _emptyState(stats),
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppTheme.neonBlue),
          ),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                'Completa tu primer entrenamiento para ver estadísticas',
                style: TextStyle(color: Colors.grey[500], fontSize: 15),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState(StatsData stats) {
    if (stats.totalWorkouts == 0) {
      return Center(
        child: Text(
          'Completa tu primer entrenamiento para ver estadísticas',
          style: TextStyle(color: Colors.grey[500], fontSize: 15),
          textAlign: TextAlign.center,
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        const _SectionLabel(label: 'RESUMEN GENERAL'),
        const SizedBox(height: 10),
        GeneralStatsCard(data: stats),
        const SizedBox(height: 20),
        StreakCard(currentStreak: stats.currentStreak, bestStreak: stats.bestStreak),
      ],
    );
  }
}

class _WeeklyVolumeChart extends StatelessWidget {
  final List<WeeklyVolume> weeklyVolumes;

  const _WeeklyVolumeChart({required this.weeklyVolumes});

  @override
  Widget build(BuildContext context) {
    final volumes = weeklyVolumes.map((w) => w.volume).toList();
    final labels = weeklyVolumes.map((w) => '${w.weekStart.month}/${w.weekStart.day}').toList();
    final maxVal = volumes.fold<double>(0, (m, v) => v > m ? v : m);

    return _GlassCard(
      child: SizedBox(
        height: 160,
        child: BarChart(
          BarChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: _safeInterval(maxVal),
              getDrawingHorizontalLine: (value) => FlLine(
                color: Colors.grey[800]!,
                strokeWidth: 0.5,
              ),
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final idx = value.toInt();
                    if (idx < 0 || idx >= labels.length) return const SizedBox.shrink();
                    if (labels.length > 8 && idx % 2 != 0 && idx != labels.length - 1) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      child: Text(
                        labels[idx],
                        style: TextStyle(fontSize: 9, color: Colors.grey[600]),
                      ),
                    );
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 36,
                  getTitlesWidget: (value, meta) {
                    if (value <= 0) return const SizedBox.shrink();
                    return Text(
                      '${(value / 1000).toStringAsFixed(value >= 10000 ? 0 : 1)}k',
                      style: TextStyle(fontSize: 9, color: Colors.grey[600]),
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            barGroups: List.generate(volumes.length, (i) {
              return BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: volumes[i].clamp(0, double.infinity),
                    color: AppTheme.neonBlue,
                    width: labels.length > 15 ? 8 : 14,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                  ),
                ],
              );
            }),
            maxY: _safeBarMaxY(maxVal),
          ),
        ),
      ),
    );
  }

  double _safeInterval(double maxVal) {
    if (maxVal <= 0 || maxVal.isNaN || maxVal.isInfinite) return 1000;
    final interval = maxVal / 5;
    return interval < 1 ? 1 : interval;
  }

  double _safeBarMaxY(double maxVal) {
    if (maxVal <= 0 || maxVal.isNaN || maxVal.isInfinite) return 1000;
    return maxVal * 1.2;
  }
}

class _MusclePieChart extends StatelessWidget {
  final List<MuscleGroupData> groups;

  const _MusclePieChart({required this.groups});

  static const _colors = [
    AppTheme.neonBlue,
    AppTheme.neonGreen,
    Colors.amber,
    Colors.purpleAccent,
    Colors.redAccent,
    Colors.orangeAccent,
    Colors.tealAccent,
  ];

  @override
  Widget build(BuildContext context) {
    final total = groups.fold<double>(0, (s, g) => s + g.volume);
    if (total <= 0) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text('Sin datos de grupos musculares', style: TextStyle(color: Colors.grey[600])),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 140,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 30,
              sections: List.generate(groups.length, (i) {
                final pct = (groups[i].volume / total) * 100;
                return PieChartSectionData(
                  value: pct.clamp(0, 100),
                  color: _colors[i % _colors.length],
                  radius: 35,
                  title: '${pct.toStringAsFixed(0)}%',
                  titleStyle: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: List.generate(groups.length, (i) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(
                  color: _colors[i % _colors.length],
                  shape: BoxShape.circle,
                )),
                const SizedBox(width: 4),
                Text(
                  '${groups[i].name} ${groups[i].percentage.toStringAsFixed(0)}%',
                  style: TextStyle(fontSize: 10, color: Colors.grey[400]),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }
}

class _PRSection extends StatelessWidget {
  final List<PRRecord> records;

  const _PRSection({required this.records});

  @override
  Widget build(BuildContext context) {
    final weightPRs = records.where((r) => r.type == PRType.weight).take(5).toList();
    final volumePRs = records.where((r) => r.type == PRType.volume).take(3).toList();
    final oneRmPRs = records.where((r) => r.type == PRType.oneRM).take(3).toList();

    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (weightPRs.isNotEmpty) ...[
            Text('RM PESO', style: TextStyle(fontSize: 10, color: Colors.grey[500], letterSpacing: 1)),
            const SizedBox(height: 6),
            ...weightPRs.map((pr) => _PRTile(
              name: pr.exerciseName,
              detail: '${pr.weight.toStringAsFixed(1)} kg × ${pr.reps}',
              date: pr.date,
              color: AppTheme.neonBlue,
            )),
            const SizedBox(height: 12),
          ],
          if (volumePRs.isNotEmpty) ...[
            Text('RM VOLUMEN', style: TextStyle(fontSize: 10, color: Colors.grey[500], letterSpacing: 1)),
            const SizedBox(height: 6),
            ...volumePRs.map((pr) => _PRTile(
              name: pr.exerciseName,
              detail: '${(pr.weight * pr.reps).toStringAsFixed(0)} kg',
              date: pr.date,
              color: AppTheme.neonGreen,
            )),
            const SizedBox(height: 12),
          ],
          if (oneRmPRs.isNotEmpty) ...[
            Text('RM 1RM ESTIMADA', style: TextStyle(fontSize: 10, color: Colors.grey[500], letterSpacing: 1)),
            const SizedBox(height: 6),
            ...oneRmPRs.map((pr) => _PRTile(
              name: pr.exerciseName,
              detail: '${pr.estimated1RM.toStringAsFixed(1)} kg',
              date: pr.date,
              color: Colors.amber,
            )),
          ],
        ],
      ),
    );
  }
}

class _PRTile extends StatelessWidget {
  final String name;
  final String detail;
  final DateTime date;
  final Color color;

  const _PRTile({
    required this.name,
    required this.detail,
    required this.date,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(Icons.emoji_events, size: 14, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(name, style: const TextStyle(color: Colors.white, fontSize: 13)),
          ),
          Text(detail, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          Text(
            '${date.month}/${date.day}',
            style: TextStyle(color: Colors.grey[600], fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _InsightTile extends StatelessWidget {
  final String text;
  final int index;

  const _InsightTile({required this.text, required this.index});

  @override
  Widget build(BuildContext context) {
    final colors = [AppTheme.neonBlue, AppTheme.neonGreen, Colors.amber, Colors.purpleAccent];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceGrey,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors[index % colors.length].withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.lightbulb_outline, size: 16, color: colors[index % colors.length]),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: Colors.grey[300], fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ),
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
