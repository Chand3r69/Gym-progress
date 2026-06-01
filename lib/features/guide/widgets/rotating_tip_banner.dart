import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

final _bannerTips = [
  'La constancia supera la motivación.',
  'Pequeñas mejoras semanales crean grandes cambios.',
  'Recuperarse también es entrenar.',
  'Técnica limpia con poco peso > técnica mala con mucho.',
  'El progreso no es lineal — confía en el proceso.',
  'Cada serie cuenta: quality over quantity.',
];

class RotatingTipBanner extends StatefulWidget {
  const RotatingTipBanner({super.key});

  @override
  State<RotatingTipBanner> createState() => _RotatingTipBannerState();
}

class _RotatingTipBannerState extends State<RotatingTipBanner> {
  int _index = 0;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (mounted) {
        setState(() => _index = (_index + 1) % _bannerTips.length);
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      child: Container(
        key: ValueKey(_index),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.neonBlue.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.neonBlue.withValues(alpha: 0.15)),
        ),
        child: Row(
          children: [
            Icon(Icons.auto_awesome, size: 16, color: AppTheme.neonBlue),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _bannerTips[_index],
                style: TextStyle(color: Colors.grey[300], fontSize: 13, height: 1.3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
