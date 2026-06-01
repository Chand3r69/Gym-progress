import 'package:flutter/material.dart';
import '../providers/stats_provider.dart';

class HeatmapWidget extends StatelessWidget {
  final List<DailyVolume> data;

  const HeatmapWidget({super.key, required this.data});

  Color _colorForVolume(double volume, double maxVolume) {
    if (volume <= 0) return Colors.grey[900]!;
    final ratio = volume / maxVolume;
    if (ratio > 0.75) return const Color(0xFF00E676);
    if (ratio > 0.5) return const Color(0xFF00C853);
    if (ratio > 0.25) return const Color(0xFF69F0AE);
    return const Color(0xFFB9F6CA);
  }

  @override
  Widget build(BuildContext context) {
    final maxVolume = data.fold<double>(0, (m, d) => d.volume > m ? d.volume : m);

    final today = DateTime.now();
    final startDate = today.subtract(const Duration(days: 364));

    final dataMap = <String, double>{};
    for (final d in data) {
      final key = '${d.date.year}-${d.date.month}-${d.date.day}';
      dataMap[key] = d.volume;
    }

    final weeks = <List<DateTime>>[];
    var cursor = startDate;
    while (cursor.isBefore(today) || cursor == today) {
      final weekStart = cursor;
      final week = <DateTime>[];
      for (int i = 0; i < 7; i++) {
        final day = weekStart.add(Duration(days: i));
        if (day.isAfter(today)) break;
        week.add(day);
      }
      weeks.add(week);
      cursor = cursor.add(const Duration(days: 7));
    }

    return SizedBox(
      height: 130,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: weeks.length,
        itemBuilder: (_, wi) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              for (final day in weeks[wi])
                Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.all(1.5),
                  decoration: BoxDecoration(
                    color: _colorForVolume(
                      dataMap['${day.year}-${day.month}-${day.day}'] ?? 0,
                      maxVolume,
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
