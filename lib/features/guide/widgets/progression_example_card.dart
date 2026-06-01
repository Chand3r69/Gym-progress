import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class ProgressionExampleCard extends StatelessWidget {
  const ProgressionExampleCard({super.key});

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ejemplo: Press Banca',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 12),
          _StepRow(step: 'Sem 1-2', detail: '80 kg × 8 reps', color: Colors.grey[600]!),
          _StepRow(step: 'Sem 3-4', detail: '80 kg × 9 reps', color: Colors.grey[500]!),
          _StepRow(step: 'Sem 5-6', detail: '80 kg × 10 reps', color: AppTheme.neonBlue),
          _StepRow(step: 'Sem 7-8', detail: '82.5 kg × 8 reps', color: AppTheme.neonGreen),
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Logras el rango de reps → subes peso → repites.',
              style: TextStyle(color: Colors.grey, fontSize: 11, fontStyle: FontStyle.italic),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final String step;
  final String detail;
  final Color color;

  const _StepRow({required this.step, required this.detail, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 64,
            child: Text(step, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
          ),
          Text(detail, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
