import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/analytics_provider.dart';

class PRBadge extends StatelessWidget {
  final PRRecord record;

  const PRBadge({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final typeColor = switch (record.type) {
      PRType.weight => Colors.amber,
      PRType.oneRM => AppTheme.neonBlue,
      PRType.volume => AppTheme.neonGreen,
    };

    final typeLabel = switch (record.type) {
      PRType.weight => 'RM PESO',
      PRType.oneRM => 'RM 1RM',
      PRType.volume => 'RM VOLUMEN',
    };

    final icon = switch (record.type) {
      PRType.weight => Icons.monitor_weight,
      PRType.oneRM => Icons.trending_up,
      PRType.volume => Icons.auto_graph,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: typeColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: typeColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: typeColor),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  typeLabel,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: typeColor,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  '${record.weight.toStringAsFixed(0)} kg × ${record.reps}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
