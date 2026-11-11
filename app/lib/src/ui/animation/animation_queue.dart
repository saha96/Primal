import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:primal_core/primal_core.dart';

/// Event dispatched by the AnimationQueue during wave playback.
typedef AnimationEventCallback = void Function(GameEvent event);

/// 1/16 Quantized Rhythm Animation Queue
/// Decouples visual cascade pacing from deterministic pure engine execution.
/// Enforces standard 125ms wave interval (1/16 note at 120 BPM) with
/// 1/32 crescendo acceleration for wave depth >= 6.
class AnimationQueue {
  final bool reducedMotion;
  final AnimationEventCallback onEvent;
  final VoidCallback onComplete;

  bool _isProcessing = false;
  bool get isProcessing => _isProcessing;

  AnimationQueue({
    required this.onEvent,
    required this.onComplete,
    this.reducedMotion = false,
  });

  /// Enqueue and play events sequentially
  Future<void> processEvents(List<GameEvent> events) async {
    if (events.isEmpty) {
      onComplete();
      return;
    }

    _isProcessing = true;

    if (reducedMotion) {
      // Immediate resolution for accessibility / reduced motion mode
      for (final event in events) {
        onEvent(event);
      }
      _isProcessing = false;
      onComplete();
      return;
    }

    // 50ms initial hit-stop on first impact
    await Future.delayed(const Duration(milliseconds: 50));

    // Group events by waves
    int currentWave = 1;

    for (final event in events) {
      if (event is WaveStartedEvent) {
        currentWave = event.wave;
        // Pacing: 125ms per wave, accelerating down to 75ms for high cascades
        final waveDurationMs = currentWave >= 6 ? 75 : 125;
        await Future.delayed(Duration(milliseconds: waveDurationMs));
      }

      onEvent(event);

      // Brief pause between crystal pops within the same wave
      if (event is CrystalPoppedEvent) {
        await Future.delayed(const Duration(milliseconds: 40));
      } else if (event is ActionRejectedEvent) {
        // Soft thunk feedback duration
        await Future.delayed(const Duration(milliseconds: 100));
      }
    }

    _isProcessing = false;
    onComplete();
  }
}
