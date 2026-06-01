import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/workout_session.dart';
import '../workout_controller.dart';
import '../providers/rest_timer_provider.dart';

class SetRow extends ConsumerStatefulWidget {
  final int exerciseIndex;
  final int setIndex;
  final String? lastWorkoutValue;

  const SetRow({
    super.key,
    required this.exerciseIndex,
    required this.setIndex,
    this.lastWorkoutValue,
  });

  @override
  ConsumerState<SetRow> createState() => _SetRowState();
}

class _SetRowState extends ConsumerState<SetRow> {
  late TextEditingController _weightController;
  late TextEditingController _repsController;
  late FocusNode _weightFocus;
  late FocusNode _repsFocus;
  bool _showGlow = false;
  bool _isCompleting = false;

  @override
  void initState() {
    super.initState();
    final set = _currentSet;
    _weightController = TextEditingController(text: set.weight > 0 ? set.weight.toStringAsFixed(1) : '');
    _repsController = TextEditingController(text: set.reps > 0 ? set.reps.toString() : '');
    _weightFocus = FocusNode();
    _repsFocus = FocusNode();
    if (widget.setIndex == 0 && widget.exerciseIndex == 0) {
      _weightFocus.requestFocus();
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    _weightFocus.dispose();
    _repsFocus.dispose();
    super.dispose();
  }

  WorkoutSet get _currentSet {
    final session = ref.read(workoutControllerProvider);
    return session!.exercises[widget.exerciseIndex].sets[widget.setIndex];
  }

  void _onWeightSubmitted(String value) {
    final weight = double.tryParse(value) ?? 0;
    ref.read(workoutControllerProvider.notifier).updateWeight(
      widget.exerciseIndex,
      widget.setIndex,
      weight,
    );
    _repsFocus.requestFocus();
  }

  void _onRepsSubmitted(String value) {
    final reps = int.tryParse(value) ?? 0;
    ref.read(workoutControllerProvider.notifier).updateReps(
      widget.exerciseIndex,
      widget.setIndex,
      reps,
    );
    final controller = ref.read(workoutControllerProvider.notifier);
    if (widget.setIndex + 1 <
        ref.read(workoutControllerProvider)!.exercises[widget.exerciseIndex].sets.length) {
      controller.focusSet(widget.exerciseIndex, widget.setIndex + 1);
    }
  }

  void _quickAddWeight(double delta) {
    final current = double.tryParse(_weightController.text) ?? 0;
    final newWeight = (current + delta).clamp(0.0, 999.0);
    _weightController.text = newWeight.toStringAsFixed(1);
    ref.read(workoutControllerProvider.notifier).updateWeight(
      widget.exerciseIndex,
      widget.setIndex,
      newWeight,
    );
  }

  void _completeSet() {
    if (_isCompleting) return;
    _isCompleting = true;
    HapticFeedback.mediumImpact();
    final controller = ref.read(workoutControllerProvider.notifier);
    controller.toggleSetComplete(widget.exerciseIndex, widget.setIndex);
    setState(() => _showGlow = true);
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _showGlow = false);
    });
    ref.read(restTimerProvider.notifier).start();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        final session = ref.read(workoutControllerProvider);
        final exercise = session!.exercises[widget.exerciseIndex];
        if (widget.setIndex + 1 < exercise.sets.length) {
          controller.focusSet(widget.exerciseIndex, widget.setIndex + 1);
        } else {
          controller.addSet(widget.exerciseIndex);
        }
      }
      _isCompleting = false;
    });
  }

  void _deleteSet() {
    HapticFeedback.heavyImpact();
    ref.read(workoutControllerProvider.notifier).removeSet(
      widget.exerciseIndex,
      widget.setIndex,
    );
  }

  void _duplicateSet() {
    HapticFeedback.lightImpact();
    ref.read(workoutControllerProvider.notifier).duplicatePreviousSet(
      widget.exerciseIndex,
      widget.setIndex,
    );
  }

  Future<bool> _onConfirmDismiss(DismissDirection direction) async {
    if (direction == DismissDirection.startToEnd) {
      if (mounted) _completeSet();
      return false;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceGrey,
        title: const Text('¿Eliminar serie?'),
        content: const Text('Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCELAR'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('ELIMINAR', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      _deleteSet();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(workoutControllerProvider)!;
    final set = session.exercises[widget.exerciseIndex].sets[widget.setIndex];
    final isActive = session.activeExerciseIndex == widget.exerciseIndex &&
        session.activeSetIndex == widget.setIndex;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: set.isCompleted
              ? AppTheme.neonGreen.withValues(alpha: 0.5)
              : isActive && _showGlow
                  ? AppTheme.neonBlue.withValues(alpha: 0.8)
                  : isActive
                      ? AppTheme.neonBlue.withValues(alpha: 0.3)
                      : Colors.transparent,
          width: 1.5,
        ),
        color: set.isCompleted
            ? AppTheme.neonGreen.withValues(alpha: 0.05)
            : isActive && _showGlow
                ? AppTheme.neonBlue.withValues(alpha: 0.1)
                : isActive
                    ? AppTheme.neonBlue.withValues(alpha: 0.05)
                    : Colors.transparent,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Dismissible(
          key: ObjectKey(set),
          confirmDismiss: _onConfirmDismiss,
          direction: set.isCompleted
              ? DismissDirection.none
              : DismissDirection.horizontal,
          background: Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.only(left: 20),
            color: Colors.redAccent.withValues(alpha: 0.2),
            child: const Icon(Icons.delete, color: Colors.redAccent, size: 32),
          ),
          secondaryBackground: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            color: AppTheme.neonGreen.withValues(alpha: 0.2),
            child: const Icon(Icons.check_circle, color: AppTheme.neonGreen, size: 32),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 28,
                  child: Text(
                    '${widget.setIndex + 1}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: set.isCompleted ? AppTheme.neonGreen : Colors.grey[400],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                _WeightField(
                  controller: _weightController,
                  focusNode: _weightFocus,
                  onSubmitted: _onWeightSubmitted,
                  onQuickAdd: _quickAddWeight,
                  enabled: !set.isCompleted,
                ),
                const SizedBox(width: 4),
                _RepsField(
                  controller: _repsController,
                  focusNode: _repsFocus,
                  onSubmitted: _onRepsSubmitted,
                  enabled: !set.isCompleted,
                ),
                const SizedBox(width: 4),
                _CompleteButton(
                  isCompleted: set.isCompleted,
                  onPressed: _completeSet,
                ),
                const SizedBox(width: 2),
                _DuplicateButton(onPressed: _duplicateSet),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WeightField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onSubmitted;
  final ValueChanged<double> onQuickAdd;
  final bool enabled;

  const _WeightField({
    required this.controller,
    required this.focusNode,
    required this.onSubmitted,
    required this.onQuickAdd,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: 3,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 38,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              enabled: enabled,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: enabled ? Colors.white : Colors.grey[500],
              ),
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                border: InputBorder.none,
                hintText: 'kg',
                hintStyle: TextStyle(color: Colors.grey[700], fontSize: 13),
              ),
              onSubmitted: onSubmitted,
            ),
          ),
          if (enabled)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _QuickBtn(label: '-2.5', onTap: () => onQuickAdd(-2.5), color: Colors.orange[300]!),
                const SizedBox(width: 4),
                _QuickBtn(label: '+2.5', onTap: () => onQuickAdd(2.5), color: AppTheme.neonGreen),
                const SizedBox(width: 4),
                _QuickBtn(label: '+5', onTap: () => onQuickAdd(5.0), color: AppTheme.neonBlue),
              ],
            ),
        ],
      ),
    );
  }
}

class _QuickBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _QuickBtn({
    required this.label,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 0.5),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _RepsField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onSubmitted;
  final bool enabled;

  const _RepsField({
    required this.controller,
    required this.focusNode,
    required this.onSubmitted,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: 2,
      child: SizedBox(
        height: 38,
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: enabled ? Colors.white : Colors.grey[500],
          ),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            border: InputBorder.none,
            hintText: 'reps',
            hintStyle: TextStyle(color: Colors.grey[700], fontSize: 13),
          ),
          onSubmitted: onSubmitted,
        ),
      ),
    );
  }
}

class _CompleteButton extends StatelessWidget {
  final bool isCompleted;
  final VoidCallback onPressed;

  const _CompleteButton({required this.isCompleted, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 36,
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Icon(
            isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
            key: ValueKey(isCompleted),
            color: isCompleted ? AppTheme.neonGreen : Colors.grey[500],
            size: 24,
          ),
        ),
        onPressed: isCompleted ? null : onPressed,
      ),
    );
  }
}

class _DuplicateButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _DuplicateButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 36,
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(Icons.replay, color: Colors.grey[500], size: 16),
        onPressed: onPressed,
        tooltip: 'Repetir último set',
      ),
    );
  }
}
