import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../workout_controller.dart';

class WorkoutHeader extends ConsumerStatefulWidget {
  const WorkoutHeader({super.key});

  @override
  ConsumerState<WorkoutHeader> createState() => _WorkoutHeaderState();
}

class _WorkoutHeaderState extends ConsumerState<WorkoutHeader> {
  Timer? _timer;
  int _elapsedSeconds = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    final session = ref.read(workoutControllerProvider);
    if (session != null) {
      _elapsedSeconds = DateTime.now().difference(session.date).inSeconds;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) {
          setState(() {
            _elapsedSeconds = DateTime.now().difference(session.date).inSeconds;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    if (hours > 0) {
      return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(workoutControllerProvider);
    if (session == null) return const SizedBox.shrink();

    final volume = session.totalVolume;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceGrey,
        border: Border(bottom: BorderSide(color: Colors.grey[900]!, width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.templateName ?? 'ENTRENO ACTIVO',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _InfoChip(
                      icon: Icons.timer_outlined,
                      label: _formatDuration(_elapsedSeconds),
                    ),
                    const SizedBox(width: 12),
                    _InfoChip(
                      icon: Icons.monitor_weight_outlined,
                      label: '${volume.toStringAsFixed(0)} kg',
                    ),
                    const SizedBox(width: 12),
                    _InfoChip(
                      icon: Icons.fitness_center,
                      label: '${session.exercises.length} ex',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _FinishButton(),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: Colors.grey[500]),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[400]),
        ),
      ],
    );
  }
}

class _FinishButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () async {
        final confirmed = await showDialog<bool>(
          context: context,
          useRootNavigator: true,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppTheme.surfaceGrey,
            title: const Text('¿Finalizar Entreno?'),
            content: const Text('Todas las series completadas se guardarán.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('CANCELAR'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('FINALIZAR', style: TextStyle(color: AppTheme.neonGreen)),
              ),
            ],
          ),
        );
        if (confirmed == true && context.mounted) {
          await ref.read(workoutControllerProvider.notifier).finishWorkout();
          if (context.mounted) Navigator.pop(context);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.neonGreen, Color(0xFF00CC6A)],
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Text(
          'FINALIZAR',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13,
            color: Colors.black,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}
