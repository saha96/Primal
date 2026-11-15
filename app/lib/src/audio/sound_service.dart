import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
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
  void onUiClick();
  void dispose();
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

  @override
  void onUiClick() {
    if (!enabled) return;
    SystemSound.play(SystemSoundType.click);
  }

  @override
  void dispose() {}
}

/// Rich local audio asset player using low-latency AudioPlayer pool.
/// Plays CC0 open-source lossless audio assets bundled locally in assets/audio/.
class AudioPlayerSoundService implements SoundService {
  final bool Function()? isEnabled;
  final bool _enabled;
  final SoundService fallback;

  final List<AudioPlayer> _players = [];
  int _playerIndex = 0;
  bool _initialized = false;

  AudioPlayerSoundService({
    bool enabled = true,
    this.isEnabled,
    this.fallback = const SystemSoundService(),
    int poolSize = 6,
  }) : _enabled = enabled {
    _initPool(poolSize);
  }

  void _initPool(int poolSize) {
    try {
      for (int i = 0; i < poolSize; i++) {
        final p = AudioPlayer();
        p.setPlayerMode(PlayerMode.lowLatency);
        _players.add(p);
      }
      _initialized = true;
    } catch (e) {
      debugPrint('AudioPlayerSoundService init note: $e');
    }
  }

  bool get active => isEnabled?.call() ?? _enabled;

  void _playSound(String assetName) {
    if (!active) return;
    if (!_initialized || _players.isEmpty) {
      fallback.onUiClick();
      return;
    }
    try {
      final player = _players[_playerIndex];
      _playerIndex = (_playerIndex + 1) % _players.length;
      player
          .play(AssetSource('audio/$assetName'), mode: PlayerMode.lowLatency)
          .catchError((_) {
        // Graceful fallback for test or audio-disabled headless runtimes
      });
    } catch (_) {
      // In test mode or environments without hardware audio, gracefully fallback
      fallback.onUiClick();
    }
  }

  @override
  void onShotFired(int primeIndex) {
    _playSound('shot_fire.wav');
  }

  @override
  void onSoftThunk() {
    _playSound('soft_thunk.wav');
  }

  @override
  void onTileDivided(int primeIndex) {
    _playSound('tile_divide.wav');
  }

  @override
  void onCrystalPopped(int primeIndex, int waveIndex) {
    switch (primeIndex) {
      case 0:
        _playSound('crystal_pop_2.wav');
        break;
      case 1:
        _playSound('crystal_pop_3.wav');
        break;
      case 2:
        _playSound('crystal_pop_5.wav');
        break;
      case 3:
        _playSound('crystal_pop_7.wav');
        break;
      default:
        _playSound('crystal_pop_11.wav');
        break;
    }
  }

  @override
  void onChordWave(List<int> primeIndices, double multiplier) {
    _playSound('chord_wave.wav');
  }

  @override
  void onVictory() {
    _playSound('victory.wav');
  }

  @override
  void onGameOver() {
    _playSound('game_over.wav');
  }

  @override
  void onPityAssistGranted() {
    _playSound('pity_assist.wav');
  }

  @override
  void onFeverOverdriveStarted() {
    _playSound('fever_overdrive.wav');
  }

  @override
  void onMascotCheer() {
    _playSound('ui_click.wav');
  }

  @override
  void onWeeklyChallengeComplete() {
    _playSound('star_reward.wav');
  }

  @override
  void onUiClick() {
    _playSound('ui_click.wav');
  }

  @override
  void dispose() {
    for (final p in _players) {
      try {
        p.dispose();
      } catch (_) {}
    }
    _players.clear();
  }
}
