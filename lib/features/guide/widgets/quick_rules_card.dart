import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class QuickRulesCard extends StatelessWidget {
  const QuickRulesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final rules = [
      _Rule(icon: Icons.fitness_center, text: 'Técnica > Ego', color: AppTheme.neonBlue),
      _Rule(icon: Icons.repeat, text: 'La constancia gana', color: AppTheme.neonGreen),
      _Rule(icon: Icons.bedtime, text: 'Dormir importa', color: Colors.amber),
      _Rule(icon: Icons.exposure_zero, text: 'Más no es mejor', color: Colors.orangeAccent),
      _Rule(icon: Icons.trending_up, text: 'Progresión pequeña > saltos enormes', color: Colors.purpleAccent),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: rules.map((r) => _QuickRuleChip(rule: r)).toList(),
    );
  }
}

class _Rule {
  final IconData icon;
  final String text;
  final Color color;
  const _Rule({required this.icon, required this.text, required this.color});
}

class _QuickRuleChip extends StatelessWidget {
  final _Rule rule;
  const _QuickRuleChip({required this.rule});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: rule.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: rule.color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(rule.icon, size: 14, color: rule.color),
          const SizedBox(width: 6),
          Text(
            rule.text,
            style: TextStyle(color: rule.color, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
