import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../dashboard/providers/analytics_provider.dart';
import '../stats/providers/stats_provider.dart';
import 'providers/guide_provider.dart';
import 'widgets/rotating_tip_banner.dart';
import 'widgets/training_principle_card.dart';
import 'widgets/progression_example_card.dart';
import 'widgets/quick_rules_card.dart';

class GuideScreen extends ConsumerWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tips = ref.watch(guideProvider);
    final analyticsAsync = ref.watch(analyticsProvider);
    final statsAsync = ref.watch(statsProvider);

    final principleTips = tips.where((t) => t.category == 'principios').toList();
    final progressionTips = tips.where((t) => t.category == 'progresion').toList();
    final consejosTips = tips.where((t) => t.category == 'consejos').toList();

    return Scaffold(
      backgroundColor: AppTheme.deepBlack,
      appBar: AppBar(
        title: const Text('GUÍA DE ENTRENAMIENTO'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          const Text(
            'Aprende a progresar de forma inteligente.',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 16),
          const RotatingTipBanner(),
          const SizedBox(height: 24),
          const _SectionLabel(label: 'PRINCIPIOS CLAVE'),
          const SizedBox(height: 10),
          ...principleTips.map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TrainingPrincipleCard(tip: tip),
          )),
          const SizedBox(height: 24),
          const _SectionLabel(label: 'GUÍA DE PROGRESIÓN'),
          const SizedBox(height: 10),
          ...progressionTips.map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TrainingPrincipleCard(tip: tip),
          )),
          const SizedBox(height: 10),
          const ProgressionExampleCard(),
          const SizedBox(height: 24),
          const _SectionLabel(label: 'CONSEJOS DURANTE EL ENTRENO'),
          const SizedBox(height: 10),
          ...consejosTips.map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TrainingPrincipleCard(tip: tip),
          )),
          const SizedBox(height: 24),
          const _SectionLabel(label: 'REGLAS RÁPIDAS'),
          const SizedBox(height: 10),
          const QuickRulesCard(),
          const SizedBox(height: 24),
          if (analyticsAsync.hasValue || statsAsync.hasValue) ...[
            const _SectionLabel(label: 'TUS DATOS'),
            const SizedBox(height: 10),
            _InsightsPanel(analytics: analyticsAsync, stats: statsAsync),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

class _InsightsPanel extends StatelessWidget {
  final AsyncValue<AnalyticsData> analytics;
  final AsyncValue<StatsData> stats;

  const _InsightsPanel({required this.analytics, required this.stats});

  @override
  Widget build(BuildContext context) {
    final insights = analytics.hasValue ? analytics.value!.insights : <String>[];
    final streak = stats.hasValue ? stats.value!.currentStreak : 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceGrey,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.neonBlue.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.insights, size: 16, color: AppTheme.neonBlue),
              const SizedBox(width: 8),
              const Text(
                'INSIGHTS INTELIGENTES',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (streak > 0)
            _InsightRow(
              icon: Icons.local_fire_department,
              text: 'Llevas $streak días consecutivos entrenando.',
              color: Colors.orangeAccent,
            ),
          if (insights.isNotEmpty)
            ...insights.take(3).map((i) => _InsightRow(
              icon: Icons.lightbulb_outline,
              text: i,
              color: AppTheme.neonGreen,
            )),
          if (streak == 0 && insights.isEmpty)
            Text(
              'Completa más entrenos para ver insights personalizados.',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
        ],
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _InsightRow({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 8),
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
