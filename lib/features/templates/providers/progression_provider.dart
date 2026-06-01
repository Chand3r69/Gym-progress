import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'progression_provider.g.dart';

@immutable
class PhasePreset {
  final String name;
  final String description;
  final int weeks;
  final String targetProgression;

  const PhasePreset({
    required this.name,
    required this.description,
    required this.weeks,
    required this.targetProgression,
  });
}

const phasePresets = [
  PhasePreset(
    name: 'Fase de Progresión 1',
    description: 'Progresión lineal, 3× semana', weeks: 4,
    targetProgression: 'Lineal',
  ),
  PhasePreset(
    name: 'Fase de Progresión 2',
    description: 'Progresión doble, 4× semana', weeks: 4,
    targetProgression: 'Progresión Doble',
  ),
  PhasePreset(
    name: 'Fase de Progresión 3',
    description: 'Enfoque intensidad, 5× semana', weeks: 4,
    targetProgression: 'Intensidad',
  ),
  PhasePreset(
    name: 'Descarga',
    description: 'Semana de recuperación, volumen reducido', weeks: 1,
    targetProgression: 'Descarga',
  ),
  PhasePreset(
    name: 'Superiores / Inferiores',
    description: 'División 4× semana', weeks: 4,
    targetProgression: 'Lineal',
  ),
  PhasePreset(
    name: 'Cuerpo Completo',
    description: 'Cuerpo completo 3× semana, principiante', weeks: 4,
    targetProgression: 'Lineal',
  ),
];

@riverpod
class ProgressionState extends _$ProgressionState {
  @override
  Map<String, int> build() {
    return {};
  }

  void setPhase(String templateName, String phase, int week) {
    state = {...state, '${templateName}_phase': state['${templateName}_phase'] ?? 0,
      '${templateName}_week': week};
  }

  void advanceWeek(String templateName) {
    final key = '${templateName}_week';
    state = {...state, key: (state[key] ?? 1) + 1};
  }

  int currentWeek(String templateName) {
    return state['${templateName}_week'] ?? 1;
  }
}
