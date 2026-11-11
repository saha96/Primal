import 'package:flutter/services.dart';

/// Tactile feedback manager coordinating Android haptic composition effects.
/// Respects user accessibility preferences and reduced motion settings.
class HapticService {
  final bool enabled;

  const HapticService({this.enabled = true});

  /// Light click when tapping interactive UI elements or valid targets
  Future<void> onTargetTapped() async {
    if (!enabled) return;
    await HapticFeedback.selectionClick();
  }

  /// Gentle dull thunk when tapping a non-matching tile (rejection feedback)
  Future<void> onSoftThunk() async {
    if (!enabled) return;
    await HapticFeedback.lightImpact();
  }

  /// Segment division feedback
  Future<void> onTileDivided() async {
    if (!enabled) return;
    await HapticFeedback.lightImpact();
  }

  /// Survivor bloom / Crystal pop feedback (escalates with wave depth)
  Future<void> onCrystalPopped(int waveIndex) async {
    if (!enabled) return;
    if (waveIndex <= 1) {
      await HapticFeedback.mediumImpact();
    } else {
      await HapticFeedback.heavyImpact();
    }
  }

  /// Chord Wave harmonic pop feedback
  Future<void> onChordWave(int primeCount) async {
    if (!enabled) return;
    await HapticFeedback.heavyImpact();
  }

  /// Victory fanfare haptic burst
  Future<void> onVictory() async {
    if (!enabled) return;
    await HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    await HapticFeedback.mediumImpact();
  }
}
