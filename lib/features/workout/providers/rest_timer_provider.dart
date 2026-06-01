import 'dart:async';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'rest_timer_provider.g.dart';

enum RestTimerStatus { idle, running, done }

class RestTimerState {
  final RestTimerStatus status;
  final int elapsedSeconds;
  final int maxSeconds;

  const RestTimerState({
    this.status = RestTimerStatus.idle,
    this.elapsedSeconds = 0,
    this.maxSeconds = 300,
  });

  RestTimerState copyWith({
    RestTimerStatus? status,
    int? elapsedSeconds,
    int? maxSeconds,
  }) {
    return RestTimerState(
      status: status ?? this.status,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      maxSeconds: maxSeconds ?? this.maxSeconds,
    );
  }
}

@riverpod
class RestTimer extends _$RestTimer {
  Timer? _timer;

  @override
  RestTimerState build() {
    ref.onDispose(() => _timer?.cancel());
    return const RestTimerState();
  }

  void start() {
    _timer?.cancel();
    state = const RestTimerState(
      status: RestTimerStatus.running,
      elapsedSeconds: 0,
      maxSeconds: 300,
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final next = state.elapsedSeconds + 1;
      if (next >= state.maxSeconds) {
        _timer?.cancel();
        state = state.copyWith(
          status: RestTimerStatus.done,
          elapsedSeconds: state.maxSeconds,
        );
        HapticFeedback.heavyImpact();
      } else {
        state = state.copyWith(elapsedSeconds: next);
      }
    });
  }

  void skip() {
    _timer?.cancel();
    state = const RestTimerState();
    HapticFeedback.lightImpact();
  }

  void reset() {
    _timer?.cancel();
    state = const RestTimerState();
  }

  void setMaxDuration(int seconds) {
    state = state.copyWith(maxSeconds: seconds);
  }
}
