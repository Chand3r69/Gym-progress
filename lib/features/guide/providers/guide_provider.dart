import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/guide_tip.dart';

part 'guide_provider.g.dart';

@Riverpod(keepAlive: true)
class Guide extends _$Guide {
  @override
  List<GuideTip> build() => _allTips;
}

final _allTips = [
  // ── Principios Clave ──
  GuideTip(
    title: 'Sobrecarga Progresiva',
    description: 'Aumenta peso, reps o series gradualmente. Tu cuerpo se adapta solo si le exiges un poco más cada semana.',
    icon: Icons.trending_up,
    accentColor: const Color(0xFF00E5FF),
    category: 'principios',
  ),
  GuideTip(
    title: 'Técnica > Ego',
    description: 'Un movimiento controlado con peso moderado construye más músculo que uno explosivo con demasiado peso.',
    icon: Icons.fitness_center,
    accentColor: const Color(0xFF00FF88),
    category: 'principios',
  ),
  GuideTip(
    title: 'Recuperación',
    description: 'El músculo crece fuera del gimnasio. Dormir 7-9h y descansar 48h entre grupos musculares es clave.',
    icon: Icons.bedtime,
    accentColor: Colors.amber,
    category: 'principios',
  ),
  GuideTip(
    title: 'Nutrición',
    description: 'Proteína suficiente (1.6-2.2g/kg), hidratación constante y adherencia al plan. La consistencia gana.',
    icon: Icons.restaurant,
    accentColor: Colors.orangeAccent,
    category: 'principios',
  ),

  // ── Progresión ──
  GuideTip(
    title: 'Doble Progresión',
    description: 'Primero alcanza el rango de reps objetivo, luego sube el peso. Ej: 80kg × 8 → 80kg × 10 → 82.5kg × 8.',
    icon: Icons.auto_graph,
    accentColor: const Color(0xFF00E5FF),
    category: 'progresion',
  ),
  GuideTip(
    title: 'RIR (Reps in Reserve)',
    description: 'Entrena dejando 1-3 reps en reserva. No necesitas llegar al fallo para crecer y reduces fatiga.',
    icon: Icons.speed,
    accentColor: const Color(0xFF00FF88),
    category: 'progresion',
  ),
  GuideTip(
    title: 'Deload',
    description: 'Cada 4-6 semanas reduce volumen o intensidad al 50-60%. Permite recuperación completa y evitar estancamientos.',
    icon: Icons.arrow_downward,
    accentColor: Colors.amber,
    category: 'progresion',
  ),
  GuideTip(
    title: 'Cuándo Subir Peso',
    description: 'Cuando completes el rango superior de reps en todas las series con buena técnica, es hora de subir.',
    icon: Icons.arrow_upward,
    accentColor: Colors.redAccent,
    category: 'progresion',
  ),

  // ── Consejos de Entreno ──
  GuideTip(
    title: 'Descansos',
    description: 'Compuestos: 2-3 min. Hipertrofia: 60-90s. Aislados: 45-60s. Usa el cronómetro integrado.',
    icon: Icons.timer,
    accentColor: const Color(0xFF00E5FF),
    category: 'consejos',
  ),
  GuideTip(
    title: 'Volumen Óptimo',
    description: '10-20 series por grupo muscular a la semana. Más no siempre es mejor — prioriza calidad sobre cantidad.',
    icon: Icons.bar_chart,
    accentColor: const Color(0xFF00FF88),
    category: 'consejos',
  ),
  GuideTip(
    title: 'No Falles Siempre',
    description: 'Llegar al fallo cada serie acumula fatiga innecesaria. Reserva el fallo para la última serie del último ejercicio.',
    icon: Icons.warning_amber,
    accentColor: Colors.orangeAccent,
    category: 'consejos',
  ),

  // ── Reglas Rápidas ──
  GuideTip(
    title: 'La Constancia Gana',
    description: 'Un plan mediocre seguido consistentemente supera al plan perfecto que abandonas.',
    icon: Icons.repeat,
    accentColor: const Color(0xFF00E5FF),
    category: 'reglas',
  ),
  GuideTip(
    title: 'Más No Es Mejor',
    description: 'Volumen extra sin recuperación suficiente = fatiga acumulada sin ganancias adicionales.',
    icon: Icons.exposure_zero,
    accentColor: const Color(0xFF00FF88),
    category: 'reglas',
  ),
  GuideTip(
    title: 'Duerme Para Crecer',
    description: 'El sueño profundo es cuando el cuerpo repara y construye músculo. Prioritario.',
    icon: Icons.nightlight_round,
    accentColor: Colors.amber,
    category: 'reglas',
  ),
  GuideTip(
    title: 'Progresión Pequeña',
    description: 'Subir 2.5kg en press banca es mejor que estancarte 3 meses intentando subir 10kg.',
    icon: Icons.straighten,
    accentColor: Colors.purpleAccent,
    category: 'reglas',
  ),
];
