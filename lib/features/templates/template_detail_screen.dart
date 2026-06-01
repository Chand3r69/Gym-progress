import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/models/workout_session.dart';
import 'providers/templates_provider.dart';

class TemplateDetailScreen extends ConsumerStatefulWidget {
  final ExerciseTemplate? template;

  const TemplateDetailScreen({super.key, this.template});

  @override
  ConsumerState<TemplateDetailScreen> createState() => _TemplateDetailScreenState();
}

class _TemplateDetailScreenState extends ConsumerState<TemplateDetailScreen> {
  late TextEditingController _nameController;
  late List<Exercise> _exercises;
  late TextEditingController _phaseController;
  late TextEditingController _progressionController;
  int _weekNumber = 1;
  bool _isDeload = false;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    final t = widget.template;
    _nameController = TextEditingController(text: t?.name ?? '');
    _exercises = t?.exercises.map((e) {
      final ex = Exercise()..name = e.name..muscleGroup = e.muscleGroup;
      for (final s in e.sets) {
        ex.sets.add(WorkoutSet()
          ..weight = s.weight
          ..reps = s.reps
          ..rpe = s.rpe
          ..rir = s.rir
          ..restSeconds = s.restSeconds);
      }
      return ex;
    }).toList() ?? [];
    _phaseController = TextEditingController(text: t?.phase ?? '');
    _progressionController = TextEditingController(text: t?.targetProgression ?? '');
    _weekNumber = t?.weekNumber ?? 1;
    _isDeload = t?.isDeload ?? false;
    _isFavorite = t?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phaseController.dispose();
    _progressionController.dispose();
    super.dispose();
  }

  void _addExercise(String name, {String? muscleGroup}) {
    setState(() {
      _exercises.add(Exercise()
        ..name = name
        ..muscleGroup = muscleGroup
        ..sets = [WorkoutSet()]);
    });
  }

  void _removeExercise(int index) {
    setState(() => _exercises.removeAt(index));
  }

  void _addSet(int exIndex) {
    setState(() {
      _exercises[exIndex].sets.add(WorkoutSet());
    });
  }

  void _save() async {
    if (_nameController.text.trim().isEmpty) return;

    final template = (widget.template ?? ExerciseTemplate())
      ..name = _nameController.text.trim()
      ..exercises = _exercises
      ..phase = _phaseController.text.isNotEmpty ? _phaseController.text.trim() : null
      ..weekNumber = _weekNumber
      ..isDeload = _isDeload
      ..isFavorite = _isFavorite
      ..targetProgression = _progressionController.text.isNotEmpty ? _progressionController.text.trim() : null
      ..createdAt = widget.template?.createdAt ?? DateTime.now()
      ..lastUsedAt = DateTime.now()
      ..muscleGroups = _extractMuscleGroups(_exercises);

    await ref.read(templateListProvider.notifier).updateTemplate(template);
    if (context.mounted) context.pop();
  }

  String? _extractMuscleGroups(List<Exercise> exercises) {
    final groups = exercises
        .map((e) => e.muscleGroup)
        .where((g) => g != null && g.isNotEmpty)
        .toSet()
        .toList();
    return groups.isNotEmpty ? groups.join(', ') : null;
  }

  void _showAddExerciseSheet() {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    final suggestions = [
      'Press Banca', 'Sentadilla', 'Peso Muerto', 'Press Militar',
      'Remo Barra', 'Dominadas', 'Jalón al Pecho', 'Prensa',
      'Curl Mancuernas', 'Extensión Tríceps', 'Extensión Cuádriceps',
      'Curl Femoral', 'Elevación Lateral', 'Face Pull', 'Cruce Poleas',
      'Press Inclinado', 'Fondos', 'Encogimientos', 'Peso Muerto Rumano', 'Empuje Cadera',
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceGrey,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setSheetState) {
          final query = controller.text.toLowerCase();
          final filtered = query.isEmpty
              ? suggestions
              : suggestions.where((e) => e.toLowerCase().contains(query)).toList();

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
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
                    controller: controller,
                    focusNode: focusNode,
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
                    ),
                    onChanged: (_) => setSheetState(() {}),
                    onSubmitted: (value) {
                      if (value.isNotEmpty) {
                        _addExercise(value);
                        Navigator.pop(ctx);
                      }
                    },
                  ),
                ),
                if (filtered.isNotEmpty)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(ctx).size.height * 0.35,
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemBuilder: (_, i) => ListTile(
                        dense: true,
                        title: Text(filtered[i],
                            style: const TextStyle(color: Colors.white)),
                        trailing: Icon(Icons.add_circle_outline,
                            color: AppTheme.neonBlue, size: 20),
                        onTap: () {
                          _addExercise(filtered[i]);
                          Navigator.pop(ctx);
                        },
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
              ],
            ),
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepBlack,
      appBar: AppBar(
        title: Text(widget.template != null ? 'EDITAR PLANTILLA' : 'NUEVA PLANTILLA'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('GUARDAR', style: TextStyle(
              color: AppTheme.neonGreen,
              fontWeight: FontWeight.w700,
            )),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _FieldLabel('Nombre de Plantilla'),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  decoration: _inputDecoration('ej: Día de Push'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _FieldLabel('Fase de Entreno'),
                const SizedBox(height: 8),
                TextField(
                  controller: _phaseController,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: _inputDecoration('ej: Fase de Progresión 1'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel('Semana'),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _RoundBtn(
                                icon: Icons.remove,
                                onTap: () => setState(() => _weekNumber = (_weekNumber - 1).clamp(1, 52)),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '$_weekNumber',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),
                              _RoundBtn(
                                icon: Icons.add,
                                onTap: () => setState(() => _weekNumber = (_weekNumber + 1).clamp(1, 52)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    Column(
                      children: [
                        const _FieldLabel('Descarga'),
                        const SizedBox(height: 8),
                        Switch(
                          value: _isDeload,
                          onChanged: (v) => setState(() => _isDeload = v),
                          activeTrackColor: Colors.orangeAccent,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const _FieldLabel('Progresión Objetivo'),
                const SizedBox(height: 8),
                TextField(
                  controller: _progressionController,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: _inputDecoration('Lineal / Progresión Doble'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const _FieldLabel('EJERCICIOS'),
                    const Spacer(),
                    GestureDetector(
                      onTap: _showAddExerciseSheet,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.neonBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add, size: 14, color: AppTheme.neonBlue),
                            const SizedBox(width: 4),
                            Text('AÑADIR', style: TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w700,
                              color: AppTheme.neonBlue,
                            )),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_exercises.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'Toca AÑADIR para agregar ejercicios',
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ),
                  )
                else
                  ReorderableListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _exercises.length,
                    onReorder: (oldI, newI) {
                      setState(() {
                        final ex = _exercises.removeAt(oldI);
                        _exercises.insert(newI, ex);
                      });
                    },
                    itemBuilder: (_, i) {
                      final ex = _exercises[i];
                      return Container(
                        key: ValueKey('ex_$i'),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.charcoal,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey[850]!),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.drag_handle, size: 16, color: Colors.grey[600]),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      ex.name ?? 'Exercise',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => _removeExercise(i),
                                    child: Icon(Icons.close, size: 16, color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      keyboardType: TextInputType.number,
                                      decoration: _smallInput('kg'),
                                      style: const TextStyle(color: Colors.white, fontSize: 13),
                                      onChanged: (v) {
                                        final w = double.tryParse(v) ?? 0;
                                        if (ex.sets.isNotEmpty) ex.sets[0].weight = w;
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextField(
                                      keyboardType: TextInputType.number,
                                      decoration: _smallInput('reps'),
                                      style: const TextStyle(color: Colors.white, fontSize: 13),
                                      onChanged: (v) {
                                        final r = int.tryParse(v) ?? 0;
                                        if (ex.sets.isNotEmpty) ex.sets[0].reps = r;
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () => _addSet(i),
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppTheme.neonGreen.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(Icons.add, size: 14, color: AppTheme.neonGreen),
                                    ),
                                  ),
                                ],
                              ),
                              if (ex.sets.length > 1)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    '${ex.sets.length} series',
                                    style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[600]),
      filled: true,
      fillColor: AppTheme.charcoal,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey[800]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey[800]!),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }

  InputDecoration _smallInput(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[600], fontSize: 12),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      filled: true,
      fillColor: Colors.grey[900],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide.none,
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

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
      child: child,
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: Colors.grey[500],
        letterSpacing: 1,
      ),
    );
  }
}

class _RoundBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _RoundBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey[800],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: Colors.white),
      ),
    );
  }
}
