import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/analytics_provider.dart';

class MuscleGroupChart extends StatelessWidget {
  final List<MuscleGroupData> groups;

  const MuscleGroupChart({super.key, required this.groups});

  static const _colors = [
    AppTheme.neonBlue,
    AppTheme.neonGreen,
    Colors.amber,
    Colors.orangeAccent,
    Colors.purpleAccent,
    Colors.cyanAccent,
    Colors.pinkAccent,
  ];

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) {
      return const SizedBox(
        height: 120,
        child: Center(
          child: Text(
            'Completa entrenos para ver distribución muscular',
            style: TextStyle(color: Colors.grey, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final visibleGroups = groups.length > 6 ? groups.sublist(0, 6) : groups;
    final othersVolume = groups.length > 6
        ? groups.skip(6).fold<double>(0, (s, g) => s + g.volume)
        : 0.0;

    return Column(
      children: [
        SizedBox(
          height: 120,
          child: Row(
            children: [
              Expanded(
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 28,
                    sections: _buildSections(visibleGroups, othersVolume),
                    pieTouchData: PieTouchData(
                      touchCallback: (event, response) {},
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: visibleGroups.asMap().entries.map((entry) {
                    final i = entry.key;
                    final g = entry.value;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _colors[i % _colors.length],
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              g.name,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[300],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '${g.percentage.toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        if (othersVolume > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Otros: ${othersVolume.toStringAsFixed(0)} kg',
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
          ),
      ],
    );
  }

  List<PieChartSectionData> _buildSections(
      List<MuscleGroupData> groups, double othersVolume) {
    final sections = groups.asMap().entries.map((entry) {
      final i = entry.key;
      final g = entry.value;
      return PieChartSectionData(
        color: _colors[i % _colors.length],
        value: g.percentage,
        title: '${g.percentage.toStringAsFixed(0)}%',
        titleStyle: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Colors.black,
        ),
        radius: 40,
      );
    }).toList();

    if (othersVolume > 0) {
      sections.add(PieChartSectionData(
        color: Colors.grey[600]!,
        value: groups.skip(6).fold<double>(0, (s, g) => s + g.percentage),
        title: '',
        radius: 40,
      ));
    }

    return sections;
  }
}
