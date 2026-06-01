import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../workout/workout_controller.dart';
import 'providers/exercise_library_provider.dart';
import 'widgets/workout_header.dart';
import 'widgets/exercise_card.dart';
import 'widgets/rest_timer_overlay.dart';
import 'widgets/stopwatch_overlay.dart';

class WorkoutScreen extends ConsumerStatefulWidget {
  const WorkoutScreen({super.key});

  @override
  ConsumerState<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends ConsumerState<WorkoutScreen> {
  final _scrollController = ScrollController();
  final Map<int, String?> _lastWorkoutCache = {};

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToExercise(int index) {
    if (!_scrollController.hasClients) return;

    final offset = index * 200.0;

    _scrollController.animateTo(
      offset.clamp(
        0.0,
        _scrollController.position.maxScrollExtent,
      ),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  static const List<String> _hardcodedExercises = [
    'Press Banca', 'Sentadilla', 'Peso Muerto', 'Press Militar',
    'Remo Barra', 'Dominadas', 'Jalón al Pecho', 'Prensa',
    'Curl Mancuernas', 'Extensión Tríceps', 'Extensión Cuádriceps',
    'Curl Femoral', 'Elevación Lateral', 'Face Pull', 'Cruce Poleas',
  ];

  static const Map<String, String> _defaultMuscleGroups = {
    'Press Banca': 'Pecho',
    'Sentadilla': 'Piernas',
    'Peso Muerto': 'Espalda',
    'Press Militar': 'Hombros',
    'Remo Barra': 'Espalda',
    'Dominadas': 'Espalda',
    'Jalón al Pecho': 'Espalda',
    'Prensa': 'Piernas',
    'Curl Mancuernas': 'Brazos',
    'Extensión Tríceps': 'Brazos',
    'Extensión Cuádriceps': 'Piernas',
    'Curl Femoral': 'Piernas',
    'Elevación Lateral': 'Hombros',
    'Face Pull': 'Hombros',
    'Cruce Poleas': 'Pecho',
  };

  void _showAddExerciseSheet(BuildContext context) {
    final controller = TextEditingController();
    final focusNode = FocusNode();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceGrey,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: _AddExerciseSheetContent(
            controller: controller,
            focusNode: focusNode,
            onSelect: (name) {
              final notifier = ref.read(workoutControllerProvider.notifier);
              notifier.addExercise(name, muscleGroup: _defaultMuscleGroups[name]);
              ref.read(exerciseLibraryNotifierProvider.notifier).addExercise(
                name,
                muscleGroup: _defaultMuscleGroups[name],
              );
              final exerciseIndex = ref.read(workoutControllerProvider)!.exercises.length - 1;
              notifier.getLastWorkoutForExercise(name).then((v) {
                if (!mounted) return;
                setState(() {
                  _lastWorkoutCache[exerciseIndex] = v;
                });
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) _scrollToExercise(exerciseIndex);
                });
              });
              Navigator.pop(ctx);
            },
          ),
        );
      },
    ).whenComplete(() {
      controller.dispose();
      focusNode.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(workoutControllerProvider);

    if (session == null) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.fitness_center, color: AppTheme.neonBlue, size: 48),
              SizedBox(height: 16),
              Text(
                'Sin entreno activo',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
      if (didPop || !mounted) return;

      await Future.delayed(Duration.zero);

      if (!mounted) return;

      final confirmed = await showDialog<bool>(
        context: context,
        useRootNavigator: true,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppTheme.surfaceGrey,
          title: const Text('¿Cancelar Entreno?'),
          content: const Text(
            'Todo el progreso no guardado se perderá.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('QUEDARSE'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'DESCARTAR',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        ),
      );

      if (confirmed == true && mounted) {
        ref.read(workoutControllerProvider.notifier).cancelWorkout();

        if (mounted && Navigator.canPop(context)) {
          Navigator.of(context).pop();
        }
      }
    },
      child: Scaffold(
        backgroundColor: AppTheme.deepBlack,
        body: SafeArea(
          child: Column(
            children: [
              const WorkoutHeader(),
              Expanded(
                child: Stack(
                  children: [
                    NotificationListener<ScrollNotification>(
                      onNotification: (_) {
                        SystemChrome.setEnabledSystemUIMode(
                          SystemUiMode.edgeToEdge,
                        );
                        return false;
                      },
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
                        itemCount: session.exercises.length + 1,
                        itemBuilder: (context, index) {
                          if (index == session.exercises.length) {
                            return _AddExerciseButton(
                              onTap: () => _showAddExerciseSheet(context),
                            );
                          }
                          return ExerciseCard(
                            key: ValueKey('ex-${session.exercises[index].name}-$index'),
                            exerciseIndex: index,
                            lastWorkoutValue: _lastWorkoutCache[index],
                          );
                        },
                      ),
                    ),
                    const RestTimerOverlay(),
                    const StopwatchOverlay(),
                  ],
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppTheme.neonBlue,
          foregroundColor: AppTheme.deepBlack,
          icon: const Icon(Icons.add, size: 20),
          label: const Text('EJERCICIO', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1)),
          onPressed: () => _showAddExerciseSheet(context),
        ),
      ),
    );
  }
}

class _AddExerciseSheetContent extends ConsumerStatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onSelect;

  const _AddExerciseSheetContent({
    required this.controller,
    required this.focusNode,
    required this.onSelect,
  });

  @override
  ConsumerState<_AddExerciseSheetContent> createState() => _AddExerciseSheetContentState();
}

class _AddExerciseSheetContentState extends ConsumerState<_AddExerciseSheetContent> {
  final _muscleGroupOptions = const [
    'Pecho', 'Espalda', 'Piernas', 'Hombros', 'Brazos', 'Core', 'Cardio',
  ];

  @override
  Widget build(BuildContext context) {
    final libraryAsync = ref.watch(exerciseLibraryNotifierProvider);
    final query = widget.controller.text.toLowerCase().trim();
    final isNew = query.isNotEmpty && !_WorkoutScreenState._hardcodedExercises.any(
      (e) => e.toLowerCase().contains(query),
    );

    List<String> allExercises;
    if (libraryAsync.hasValue) {
      final custom = libraryAsync.value!
          .map((e) => e.name)
          .where((n) => n.isNotEmpty)
          .toList();
      allExercises = [
        ..._WorkoutScreenState._hardcodedExercises,
        ...custom.where((n) => !_WorkoutScreenState._hardcodedExercises.contains(n)),
      ];
    } else {
      allExercises = _WorkoutScreenState._hardcodedExercises.toList();
    }
    allExercises = allExercises.toSet().toList();

    final filtered = query.isEmpty
        ? allExercises
        : allExercises.where((e) => e.toLowerCase().contains(query)).toList();

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[600],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: widget.controller,
              focusNode: widget.focusNode,
              autofocus: true,
              style: const TextStyle(color: Colors.white, fontSize: 18),
              decoration: InputDecoration(
                hintText: 'Buscar ejercicio...',
                hintStyle: TextStyle(color: Colors.grey[600]),
                filled: true,
                fillColor: AppTheme.charcoal,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: Icon(Icons.search, color: Colors.grey[500]),
                suffixIcon: widget.controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          widget.controller.clear();
                          setState(() {});
                          widget.focusNode.requestFocus();
                        },
                      )
                    : null,
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (value) {
                if (value.trim().isNotEmpty) {
                  widget.onSelect(value.trim());
                }
              },
            ),
          ),
          if (isNew)
            _NewExerciseTile(
              name: widget.controller.text.trim(),
              muscleGroups: _muscleGroupOptions,
              onSelect: widget.onSelect,
            ),
          if (filtered.isNotEmpty)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: math.min(filtered.length, 30),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemBuilder: (_, i) => ListTile(
                dense: true,
                title: Text(filtered[i], style: const TextStyle(color: Colors.white)),
                trailing: Icon(Icons.add_circle_outline, color: AppTheme.neonBlue, size: 20),
                onTap: () => widget.onSelect(filtered[i]),
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _NewExerciseTile extends ConsumerWidget {
  final String name;
  final List<String> muscleGroups;
  final ValueChanged<String> onSelect;

  const _NewExerciseTile({
    required this.name,
    required this.muscleGroups,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ejercicio nuevo — se guardará automáticamente',
            style: TextStyle(color: AppTheme.neonGreen, fontSize: 11, letterSpacing: 0.5),
          ),
          const SizedBox(height: 4),
          ListTile(
            dense: true,
            leading: const Icon(Icons.add_circle, color: AppTheme.neonGreen, size: 20),
            title: Text('"$name"', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            subtitle: const Text('Agregar a la librería', style: TextStyle(color: Colors.grey, fontSize: 11)),
            onTap: () => onSelect(name),
          ),
        ],
      ),
    );
  }
}

class _AddExerciseButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddExerciseButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.add_circle_outline, size: 18),
        label: const Text('AÑADIR EJERCICIO'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.neonBlue,
          side: BorderSide(color: AppTheme.neonBlue.withValues(alpha: 0.3)),
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
