import 'dart:async';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'stopwatch_provider.g.dart';

enum StopwatchStatus { idle, running, paused }

class StopwatchState {
  final StopwatchStatus status;
  final int elapsedSeconds;

  const StopwatchState({
    this.status = StopwatchStatus.idle,
    this.elapsedSeconds = 0,
  });

  StopwatchState copyWith({
    StopwatchStatus? status,
    int? elapsedSeconds,
  }) {
    return StopwatchState(
      status: status ?? this.status,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
    );
  }
}

@Riverpod(keepAlive: true)
class Stopwatch extends _$Stopwatch {
  Timer? _timer;
  int _startTimestamp = 0;
  int _pausedElapsed = 0;

  @override
  StopwatchState build() {
    ref.onDispose(() => _timer?.cancel());
    return const StopwatchState();
  }

  void start() {
    _timer?.cancel();
    _startTimestamp = DateTime.now().millisecondsSinceEpoch;
    _pausedElapsed = 0;
    state = const StopwatchState(
      status: StopwatchStatus.running,
      elapsedSeconds: 0,
    );
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final elapsed = _pausedElapsed +
        (DateTime.now().millisecondsSinceEpoch - _startTimestamp) ~/ 1000;
    state = state.copyWith(elapsedSeconds: elapsed);
  }

  void pause() {
    if (state.status != StopwatchStatus.running) return;
    _timer?.cancel();
    _pausedElapsed = state.elapsedSeconds;
    _startTimestamp = 0;
    state = state.copyWith(status: StopwatchStatus.paused);
  }

  void resume() {
    if (state.status != StopwatchStatus.paused) return;
    _startTimestamp = DateTime.now().millisecondsSinceEpoch;
    state = state.copyWith(status: StopwatchStatus.running);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void stop() {
    _timer?.cancel();
    _startTimestamp = 0;
    _pausedElapsed = 0;
    state = const StopwatchState();
    HapticFeedback.lightImpact();
  }
}
