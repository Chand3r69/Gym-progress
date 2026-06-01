import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../models/guide_tip.dart';

class TrainingPrincipleCard extends StatefulWidget {
  final GuideTip tip;

  const TrainingPrincipleCard({super.key, required this.tip});

  @override
  State<TrainingPrincipleCard> createState() => _TrainingPrincipleCardState();
}

class _TrainingPrincipleCardState extends State<TrainingPrincipleCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final tip = widget.tip;
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceGrey,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: tip.accentColor.withValues(alpha: _expanded ? 0.4 : 0.1),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: tip.accentColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(tip.icon, color: tip.accentColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    tip.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: _expanded ? 0.25 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(Icons.chevron_right, color: Colors.grey[500], size: 20),
                ),
              ],
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  tip.description,
                  style: TextStyle(color: Colors.grey[400], fontSize: 13, height: 1.5),
                ),
              ),
              crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 200),
            ),
          ],
        ),
      ),
    );
  }
}
