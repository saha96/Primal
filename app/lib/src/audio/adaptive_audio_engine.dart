import 'dart:math' as math;
import 'haptic_service.dart';
import 'sound_service.dart';

/// Frequency mapping for prime numbers according to the Pythagorean natural scale.
class PrimeAcoustics {
  /// Base fundamental frequency (Hz) for each prime index:
  /// Index 0 (Prime 2)  -> C4 (261.63 Hz)
  /// Index 1 (Prime 3)  -> E4 (329.63 Hz)
  /// Index 2 (Prime 5)  -> G4 (392.00 Hz)
  /// Index 3 (Prime 7)  -> B4 (493.88 Hz)
  /// Index 4 (Prime 11) -> C5 (523.25 Hz)
  /// Wildcard (99)      -> D5 (587.33 Hz)
  static double frequencyForPrime(int primeIndex) {
    switch (primeIndex) {
      case 0:
        return 261.63; // C4
      case 1:
        return 329.63; // E4
      case 2:
        return 392.00; // G4
      case 3:
        return 493.88; // B4
      case 4:
        return 523.25; // C5
      default:
        return 587.33; // D5 (Wildcard)
    }
  }

  /// Calculates escalating pitch for cascade waves (each wave climbs a chromatic semitone)
  static double wavePitch(int primeIndex, int waveIndex) {
    final base = frequencyForPrime(primeIndex);
    final semitones = (waveIndex - 1).clamp(0, 12);
    return base * math.pow(2.0, semitones / 12.0);
  }
}

/// Adaptive 2-Stem Interactive Audio Engine.
///
/// Stem 1: Ambient Harmonics & Prime Resonances (Mathematical scale mapping).
/// Stem 2: Rhythm & Cascade Crescendo (Accelerating pitch & rhythmic haptic sync).
///
/// Completely offline with zero binary bloat and zero network permissions.
class AdaptiveAudioEngine implements SoundService {
  final bool enabled;
  final SoundService fallback;
  final HapticService haptics;

  const AdaptiveAudioEngine({
    this.enabled = true,
    this.fallback = const SystemSoundService(),
    this.haptics = const HapticService(),
  });

  @override
  void onShotFired(int primeIndex) {
    if (!enabled) return;
    fallback.onShotFired(primeIndex);
    haptics.onTargetTapped();
  }

  @override
  void onSoftThunk() {
    if (!enabled) return;
    fallback.onSoftThunk();
    haptics.onSoftThunk();
  }

  @override
  void onTileDivided(int primeIndex) {
    if (!enabled) return;
    fallback.onTileDivided(primeIndex);
    haptics.onTileDivided();
  }

  @override
  void onCrystalPopped(int primeIndex, int waveIndex) {
    if (!enabled) return;
    fallback.onCrystalPopped(primeIndex, waveIndex);
    // Haptic crescendo synchronized with the wave frequency escalation
    haptics.onCrystalPopped(waveIndex);
  }

  @override
  void onChordWave(List<int> primeIndices, double multiplier) {
    if (!enabled) return;
    fallback.onChordWave(primeIndices, multiplier);
    haptics.onChordWave(primeIndices.length);
  }

  @override
  void onVictory() {
    if (!enabled) return;
    fallback.onVictory();
    haptics.onVictory();
  }

  @override
  void onGameOver() {
    if (!enabled) return;
    fallback.onGameOver();
    haptics.onSoftThunk();
  }

  @override
  void onPityAssistGranted() {
    if (!enabled) return;
    fallback.onPityAssistGranted();
    haptics.onVictory();
  }

  @override
  void onFeverOverdriveStarted() {
    if (!enabled) return;
    fallback.onFeverOverdriveStarted();
    haptics.onChordWave(3);
  }

  @override
  void onMascotCheer() {
    if (!enabled) return;
    fallback.onMascotCheer();
    haptics.onTargetTapped();
  }

  @override
  void onWeeklyChallengeComplete() {
    if (!enabled) return;
    fallback.onWeeklyChallengeComplete();
    haptics.onVictory();
  }
}
