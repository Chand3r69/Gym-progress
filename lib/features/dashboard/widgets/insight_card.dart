import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class InsightCard extends StatelessWidget {
  final String text;
  final int index;

  const InsightCard({super.key, required this.text, required this.index});

  IconData _iconFor(String text) {
    if (text.contains('aumentó') || text.contains('disminuyó')) {
      return text.contains('aumentó') ? Icons.trending_up : Icons.trending_down;
    }
    if (text.contains('RM')) return Icons.emoji_events;
    if (text.contains('racha') || text.contains('constante') || text.contains('dedicación') || text.contains('increíble')) {
      return Icons.local_fire_department;
    }
    if (text.contains('entrenado') || text.contains('entrenaste')) return Icons.fitness_center;
    return Icons.lightbulb_outline;
  }

  Color _colorFor(String text) {
    if (text.contains('aumentó') || text.contains('RM') || text.contains('racha') || text.contains('dedicación') || text.contains('increíble')) {
      return AppTheme.neonGreen;
    }
    if (text.contains('disminuyó')) return Colors.orangeAccent;
    return AppTheme.neonBlue;
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorFor(text);
    final icon = _iconFor(text);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[200],
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
