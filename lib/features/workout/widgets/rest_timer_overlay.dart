import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/rest_timer_provider.dart';

class RestTimerOverlay extends ConsumerWidget {
  const RestTimerOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(restTimerProvider);

    if (timerState.status == RestTimerStatus.idle) {
      return const SizedBox.shrink();
    }

    final maxSec = timerState.maxSeconds;
    final progress = maxSec > 0
        ? timerState.elapsedSeconds / maxSec
        : 0.0;

    final isDone = timerState.status == RestTimerStatus.done;

    return Positioned(
      right: 12,
      bottom: 100,
      child: GestureDetector(
        onTap: isDone
            ? () => ref.read(restTimerProvider.notifier).skip()
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          width: isDone ? 140 : 100,
          height: isDone ? 80 : 100,
          decoration: BoxDecoration(
            color: isDone
                ? AppTheme.neonGreen.withValues(alpha: 0.15)
                : AppTheme.surfaceGrey.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDone
                  ? AppTheme.neonGreen
                  : timerState.status == RestTimerStatus.running
                      ? AppTheme.neonBlue.withValues(alpha: 0.3)
                      : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: (isDone ? AppTheme.neonGreen : AppTheme.neonBlue)
                    .withValues(alpha: 0.2),
                blurRadius: 16,
                spreadRadius: 2,
              ),
            ],
          ),
          child: isDone ? _buildDone(ref) : _buildTimer(progress, timerState, ref, maxSec),
        ),
      ),
    );
  }

  Widget _buildDone(WidgetRef ref) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.check_circle, color: AppTheme.neonGreen, size: 28),
        const SizedBox(height: 4),
        const Text(
          'DESCANSO LISTO',
          style: TextStyle(
            color: AppTheme.neonGreen,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        Text(
          'toca para cerrar',
          style: TextStyle(color: Colors.grey[500], fontSize: 9),
        ),
      ],
    );
  }

  Widget _buildTimer(double progress, RestTimerState state, WidgetRef ref, int maxSec) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 72,
          height: 72,
          child: CustomPaint(
            painter: _TimerCirclePainter(
              progress: progress,
              color: AppTheme.neonBlue,
              backgroundColor: Colors.grey[800]!,
            ),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${state.elapsedSeconds}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              '${maxSec ~/ 60}:${(maxSec % 60).toString().padLeft(2, '0')}',
              style: TextStyle(
                fontSize: 8,
                color: Colors.grey[500],
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        Positioned(
          top: 0,
          right: 0,
          child: GestureDetector(
            onTap: () => ref.read(restTimerProvider.notifier).skip(),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.close, size: 12, color: Colors.grey[400]),
            ),
          ),
        ),
      ],
    );
  }
}

class _TimerCirclePainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color backgroundColor;

  _TimerCirclePainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 4.0;

    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius - strokeWidth / 2, bgPaint);

    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      -math.pi / 2,
      sweepAngle,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(_TimerCirclePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
