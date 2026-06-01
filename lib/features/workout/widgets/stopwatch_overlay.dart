import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/stopwatch_provider.dart';

class StopwatchOverlay extends ConsumerStatefulWidget {
  const StopwatchOverlay({super.key});

  @override
  ConsumerState<StopwatchOverlay> createState() => _StopwatchOverlayState();
}

class _StopwatchOverlayState extends ConsumerState<StopwatchOverlay> {
  double _dx = 12;
  double _dy = 100;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(stopwatchProvider);

    return Positioned(
      left: _dx,
      bottom: _dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _dx += details.delta.dx;
            _dy -= details.delta.dy;
          });
        },
        onTap: state.status == StopwatchStatus.idle
            ? () => ref.read(stopwatchProvider.notifier).start()
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          width: state.status == StopwatchStatus.idle ? 44 : 128,
          height: state.status == StopwatchStatus.idle ? 44 : 90,
          decoration: BoxDecoration(
            color: AppTheme.surfaceGrey.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: state.status == StopwatchStatus.running
                  ? AppTheme.neonBlue.withValues(alpha: 0.3)
                  : state.status == StopwatchStatus.paused
                      ? Colors.amber.withValues(alpha: 0.3)
                      : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: (state.status == StopwatchStatus.running
                        ? AppTheme.neonBlue
                        : state.status == StopwatchStatus.paused
                            ? Colors.amber
                            : Colors.transparent)
                    .withValues(alpha: 0.15),
                blurRadius: 12,
                spreadRadius: 1,
              ),
            ],
          ),
          child: state.status == StopwatchStatus.idle
              ? _buildTrigger(ref)
              : _buildControls(state, ref),
        ),
      ),
    );
  }

  Widget _buildTrigger(WidgetRef ref) {
    return Center(
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.timer_outlined, color: AppTheme.neonBlue, size: 20),
        onPressed: () => ref.read(stopwatchProvider.notifier).start(),
        tooltip: 'Cronómetro',
      ),
    );
  }

  Widget _buildControls(StopwatchState state, WidgetRef ref) {
    final minutes = (state.elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (state.elapsedSeconds % 60).toString().padLeft(2, '0');

    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$minutes:$seconds',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: state.status == StopwatchStatus.paused
                  ? Colors.amber
                  : Colors.white,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ControlBtn(
                icon: state.status == StopwatchStatus.paused
                    ? Icons.play_arrow
                    : Icons.pause,
                color: state.status == StopwatchStatus.paused
                    ? AppTheme.neonGreen
                    : Colors.amber,
                onTap: () {
                  final notifier = ref.read(stopwatchProvider.notifier);
                  if (state.status == StopwatchStatus.paused) {
                    notifier.resume();
                  } else {
                    notifier.pause();
                  }
                },
              ),
              const SizedBox(width: 10),
              _ControlBtn(
                icon: Icons.stop,
                color: Colors.redAccent,
                onTap: () => ref.read(stopwatchProvider.notifier).stop(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ControlBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ControlBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}
