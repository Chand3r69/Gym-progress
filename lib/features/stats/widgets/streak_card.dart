import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class StreakCard extends StatelessWidget {
  final int currentStreak;
  final int bestStreak;

  const StreakCard({
    super.key,
    required this.currentStreak,
    required this.bestStreak,
  });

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
      child: Row(
        children: [
          Expanded(
            child: _StreakTile(
              emoji: '🔥',
              label: 'Racha Actual',
              value: '$currentStreak',
              valueColor: currentStreak >= 5
                  ? Colors.orangeAccent
                  : currentStreak > 0
                      ? Colors.amber
                      : Colors.grey,
            ),
          ),
          Container(width: 1, height: 40, color: Colors.grey[800]),
          Expanded(
            child: _StreakTile(
              emoji: '🏆',
              label: 'Mejor Racha',
              value: '$bestStreak',
              valueColor: Colors.amber,
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakTile extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;
  final Color valueColor;

  const _StreakTile({
    required this.emoji,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: valueColor,
          ),
        ),
        Text(
          '$label días',
          style: TextStyle(fontSize: 11, color: Colors.grey[500]),
        ),
      ],
    );
  }
}
