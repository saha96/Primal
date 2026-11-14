import 'package:flutter/services.dart';

/// Abstract sound service interface for triggering overtone audio effects.
/// Allows full mockability in automated widget and unit tests.
abstract class SoundService {
  void onShotFired(int primeIndex);
  void onSoftThunk();
  void onTileDivided(int primeIndex);
  void onCrystalPopped(int primeIndex, int waveIndex);
  void onChordWave(List<int> primeIndices, double multiplier);
  void onVictory();
  void onGameOver();

  // Phase 3 additions: Adaptive Audio & Mascot
  void onPityAssistGranted();
  void onFeverOverdriveStarted();
  void onMascotCheer();
  void onWeeklyChallengeComplete();
}

/// Offline sound service implementation leveraging system sound cues.
/// Completely offline: zero external network dependencies and zero extra permissions.
class SystemSoundService implements SoundService {
  final bool enabled;

  const SystemSoundService({this.enabled = true});

  @override
  void onShotFired(int primeIndex) {
    if (!enabled) return;
    SystemSound.play(SystemSoundType.click);
  }

  @override
  void onSoftThunk() {
    if (!enabled) return;
    SystemSound.play(SystemSoundType.click);
  }

  @override
  void onTileDivided(int primeIndex) {
    if (!enabled) return;
    SystemSound.play(SystemSoundType.click);
  }

  @override
  void onCrystalPopped(int primeIndex, int waveIndex) {
    if (!enabled) return;
    SystemSound.play(SystemSoundType.click);
  }

  @override
  void onChordWave(List<int> primeIndices, double multiplier) {
    if (!enabled) return;
    SystemSound.play(SystemSoundType.click);
  }

  @override
  void onVictory() {
    if (!enabled) return;
    SystemSound.play(SystemSoundType.click);
  }

  @override
  void onGameOver() {
    if (!enabled) return;
    SystemSound.play(SystemSoundType.click);
  }

  @override
  void onPityAssistGranted() {
    if (!enabled) return;
    SystemSound.play(SystemSoundType.click);
  }

  @override
  void onFeverOverdriveStarted() {
    if (!enabled) return;
    SystemSound.play(SystemSoundType.click);
  }

  @override
  void onMascotCheer() {
    if (!enabled) return;
    SystemSound.play(SystemSoundType.click);
  }

  @override
  void onWeeklyChallengeComplete() {
    if (!enabled) return;
    SystemSound.play(SystemSoundType.click);
  }
}
