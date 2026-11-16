import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:primal_core/primal_core.dart';
import '../../audio/adaptive_audio_engine.dart';
import '../../audio/haptic_service.dart';
import '../../audio/sound_service.dart';
import '../../state/game_controller.dart';
import '../../state/settings_controller.dart';
import '../../storage/player_profile.dart';
import '../../telemetry/telemetry_service.dart';
import '../../theme/primal_colors.dart';
import '../animation/board_vfx_manager.dart';
import '../components/bottom_action_bar.dart';
import '../components/cascade_replay_dialog.dart';
import '../components/cascade_score_card.dart';
import '../components/codex_dialog.dart';
import '../components/game_board_view.dart';
import '../components/game_over_dialog.dart';
import '../components/next_shots_panel.dart';
import '../components/season_pass_dialog.dart';
import '../components/second_chance_dialog.dart';
import '../components/settings_sheet.dart';
import '../components/share_dialog.dart';
import '../components/top_chrome_bar.dart';
import '../components/victory_dialog.dart';
import '../components/weekly_challenge_dialog.dart';
import '../rendering/fantasy_landscape_painter.dart';
import 'stage_select_screen.dart';

/// Primary Game Screen: Hosts the 3D fantasy casual puzzle world,
/// adaptive 3-column desktop/landscape layout and mobile portrait layout,
/// sensory audio/haptic feedback, sequential domino cascades, and live cascade score celebration.
class PrimalGameScreen extends StatefulWidget {
  final GameController? controller;
  final SettingsController? settings;
  final SoundService? soundService;
  final HapticService? hapticService;
  final TelemetryService? telemetryService;
  final PlayerProfile? profile;

  const PrimalGameScreen({
    super.key,
    this.controller,
    this.settings,
    this.soundService,
    this.hapticService,
    this.telemetryService,
    this.profile,
  });

  @override
  State<PrimalGameScreen> createState() => _PrimalGameScreenState();
}

class _PrimalGameScreenState extends State<PrimalGameScreen>
    with TickerProviderStateMixin {
  late final GameController _controller;
  late final SettingsController _settings;
  late final SoundService _sound;
  late final HapticService _haptics;
  late final TelemetryService _telemetry;
  late final PlayerProfile _profile;
  late final AnimationController _pulseController;
  late final AnimationController _landscapeController;
  late final AnimationController _shakeAnimationController;
  late final BoardVfxManager _vfxManager;
  late final Ticker _vfxTicker;

  late Board _displayBoard;
  bool _isAnimating = false;
  double _shakeIntensity = 0.0;

  final Set<String> _bloomingCellKeys = {};
  final Map<String, int> _absorbingCellPrimes = {};
  String? _softThunkCellKey;
  (int, int)? _idleHintTarget;
  final List<FloatingPointText> _floatingTexts = [];
  String _statusText = '';
  Timer? _inactivityTimer;

  // Cascade Live Breakdown state delegated to GameController
  int get _activeWaveCount => _controller.activeWaveCount;
  List<({int wave, int primeIndex, int points})> get _activeWaveHistory =>
      _controller.activeWaveHistory;
  double get _activeChordMultiplier => _controller.activeChordMultiplier;
  int get _activeChainScore => _controller.activeChainScore;
  int _hintCount = 3;
  bool _firstMoveCompletedInStage = false;

  Duration _motionDelay(int ms) =>
      _settings.reducedMotion ? Duration.zero : Duration(milliseconds: ms);

  @override
  void initState() {
    super.initState();
    _profile = widget.profile ?? PlayerProfile.current;
    _settings = widget.settings ?? SettingsController();
    _controller =
        widget.controller ?? GameController(initialStage: 1, profile: _profile);
    _haptics = widget.hapticService ?? const HapticService();
    _sound = widget.soundService ??
        AdaptiveAudioEngine(
          isEnabled: () => _settings.soundEnabled,
          fallback:
              AudioPlayerSoundService(isEnabled: () => _settings.soundEnabled),
          haptics: _haptics,
        );
    _telemetry = widget.telemetryService ?? const LocalTelemetryService();

    _displayBoard = _controller.state.board;

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _landscapeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _shakeAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );

    _vfxManager = BoardVfxManager()..reducedMotion = _settings.reducedMotion;
    Duration lastElapsed = Duration.zero;
    _vfxTicker = createTicker((elapsed) {
      final dt = (elapsed - lastElapsed).inMicroseconds / 1000000.0;
      lastElapsed = elapsed;
      if (_vfxManager.hasActiveVfx) {
        _vfxManager.update(dt.clamp(0.001, 0.05));
      }
    })
      ..start();

    _controller.addListener(_onControllerStateChanged);
    _settings.addListener(_onSettingsChanged);
    _telemetry.logLevelStart(_controller.currentStage, _controller.mode);
    _updateStatusForStage();
    _resetInactivityTimer();
  }

  void _onControllerStateChanged() {
    if (!_isAnimating && mounted) {
      setState(() {
        _displayBoard = _controller.state.board;
      });
    }
  }

  void _resetInactivityTimer() {
    _inactivityTimer?.cancel();
    _idleHintTarget = null;
    _inactivityTimer = Timer(const Duration(seconds: 7), () {
      if (mounted &&
          !_isAnimating &&
          !_controller.state.isWon &&
          !_controller.state.isGameOver) {
        final armed = _controller.state.currentShot;
        for (int y = 0; y < _controller.state.board.height; y++) {
          for (int x = 0; x < _controller.state.board.width; x++) {
            final t = _controller.state.board.get(x, y);
            if (t != null && t.containsPrime(armed)) {
              setState(() {
                _idleHintTarget = (x, y);
              });
              return;
            }
          }
        }
      }
    });
  }

  void _triggerScreenShake(int wave) {
    if (_settings.reducedMotion) return;
    if (wave < 2) return;
    _shakeIntensity = (wave * 2.6).clamp(3.0, 9.0);
    _shakeAnimationController.forward(from: 0.0);
  }

  (int, int)? get _ftueTarget {
    if (_firstMoveCompletedInStage) return null;
    if (_controller.mode != GameMode.levels) return null;
    final target = switch (_controller.currentStage) {
      1 => (2, 3),
      2 => (1, 3),
      3 => (3, 2),
      _ => null,
    };
    if (target == null) return null;
    final tile = _displayBoard.get(target.$1, target.$2);
    if (tile == null) return null;
    if (_controller.state.shotQueue.isNotEmpty &&
        !tile.containsPrime(_controller.state.currentShot)) {
      return null;
    }
    return target;
  }

  @override
  void dispose() {
    _inactivityTimer?.cancel();
    _settings.removeListener(_onSettingsChanged);
    _controller.removeListener(_onControllerStateChanged);
    _vfxTicker.dispose();
    _vfxManager.dispose();
    _pulseController.dispose();
    _landscapeController.dispose();
    _shakeAnimationController.dispose();
    _sound.dispose();
    super.dispose();
  }

  void _onSettingsChanged() {
    _vfxManager.reducedMotion = _settings.reducedMotion;
    if (mounted) setState(() {});
  }

  void _updateStatusForStage() {
    if (_controller.isHammerArmed) {
      _statusText = '🔨 HAMMER ARMED: Tap any tile to obliterate it!';
      return;
    }

    if (_controller.mode == GameMode.daily) {
      final undosLeft = 3 - _controller.state.undoCount;
      _statusText = 'Daily UTC Challenge · Undos: $undosLeft/3 remaining';
      return;
    }

    if (_controller.mode == GameMode.endless) {
      if (_controller.overdriveActive) {
        _statusText = '⚡ OVERDRIVE ACTIVE: Infinite prime surge!';
      } else if (_controller.state.shotsRemaining <= 3) {
        _statusText = '⚠️ LOW AMMO: Trigger a 2+ wave cascade to recharge!';
      } else {
        _statusText =
            'Continuum Cascade: Clear combos to recharge ammo & sustain flow.';
      }
      return;
    }

    // Levels mode
    switch (_controller.currentStage) {
      case 1:
        _statusText = 'Tap the indicated tile to ignite your first cascade!';
        break;
      case 2:
        _statusText = 'Domino chain: 1 shot clears 4 waves!';
        break;
      case 3:
        _statusText = 'Pick the strategic tile for a longer chain.';
        break;
      case 4:
        _statusText = 'Plan your sequence using the queue preview.';
        break;
      case 5:
        _statusText = 'Multi-hit tiles: divide factors one by one.';
        break;
      default:
        _statusText = 'Stage ${_controller.currentStage}: Clear the board!';
        break;
    }
  }

  /// Sequential Domino Cascade with Game Juice, Floating Numbers & Screen Shake
  void _onCellHover(int? x, int? y) {
    if (_isAnimating || x == null || y == null) {
      _vfxManager.clearAim();
      return;
    }
    final armedPrime = _controller.state.shotQueue.isNotEmpty
        ? _controller.state.shotQueue.first
        : null;
    final targetTile = _displayBoard.get(x, y);

    bool isValid = false;
    if (armedPrime != null &&
        targetTile != null &&
        !targetTile.isStoneBlocker) {
      isValid = targetTile.containsPrime(armedPrime) ||
          PrimePool.isWildcard(armedPrime);
    }

    _vfxManager.updateAim(
      targetX: x,
      targetY: y,
      isValid: isValid,
      primeIndex: armedPrime,
    );
  }

  ({int x, int y, int primeIndex})? _findClosestPopped(
    List<({int x, int y, int primeIndex})> candidates,
    int targetX,
    int targetY,
  ) {
    if (candidates.isEmpty) return null;
    ({int x, int y, int primeIndex})? best;
    int bestDist = 999999;
    for (final c in candidates) {
      final dist = (c.x - targetX).abs() + (c.y - targetY).abs();
      if (dist < bestDist) {
        bestDist = dist;
        best = c;
      }
    }
    return best;
  }

  Future<void> _handleCellTap(int x, int y) async {
    _resetInactivityTimer();
    setState(() {
      _firstMoveCompletedInStage = true;
    });

    if (_isAnimating ||
        _controller.state.isWon ||
        _controller.state.isGameOver) {
      return;
    }

    // If Hammer booster is armed: smash the tile directly!
    if (_controller.isHammerArmed) {
      final hammerTile = _displayBoard.get(x, y);
      if (hammerTile == null) return;

      _sound.onCrystalPopped(0, 2);
      _haptics.onCrystalPopped(2);
      _vfxManager.spawnExplosion(x: x, y: y, primeIndex: 0);
      _triggerScreenShake(3);

      final hammerResult = _controller.hammer(x, y);
      setState(() {
        _displayBoard = _controller.state.board;
        _updateStatusForStage();
      });
      _telemetry.logBoosterUsed('Sledgehammer');

      if (hammerResult.nextState.isWon) {
        _sound.onVictory();
        _haptics.onVictory();
        _vfxManager.spawnVictoryCelebration(
          width: _controller.state.board.width,
          height: _controller.state.board.height,
        );
        await _runPrimalRushFinale();
        _showVictoryDialog();
      }
      return;
    }

    final armedPrime = _controller.state.shotQueue.isNotEmpty
        ? _controller.state.currentShot
        : null;

    final targetTile = _displayBoard.get(x, y);
    if (targetTile == null ||
        armedPrime == null ||
        !targetTile.containsPrime(armedPrime)) {
      _telemetry.logMisfire(x, y, armedPrime ?? 0);
      setState(() {
        _softThunkCellKey = '$x,$y';
        _statusText = 'Soft Thunk: Tile lacks armed factor (0 shots wasted).';
        _sound.onSoftThunk();
        _haptics.onSoftThunk();
      });
      await Future.delayed(_motionDelay(160));
      if (mounted) {
        setState(() {
          _softThunkCellKey = null;
        });
      }
      return;
    }

    final hitTile = _displayBoard.get(x, y);
    if (hitTile != null && hitTile.value > 0) {
      _profile.discoverNumber(hitTile.value);
    }

    _controller.resetCascade();
    setState(() {
      _isAnimating = true;
      _floatingTexts.clear();
    });

    // ─────────────────────────────────────────────────────────────
    // STEP 1: Launch Laser Aim Pulse & Projectile Animation
    // ─────────────────────────────────────────────────────────────
    _vfxManager.triggerLaserShot(
      targetX: x,
      targetY: y,
      primeIndex: armedPrime,
    );
    _sound.onShotFired(armedPrime);

    // Magnetic intake anticipation on target tile
    await Future.delayed(_motionDelay(110));
    if (!mounted) return;
    setState(() {
      _absorbingCellPrimes['$x,$y'] = armedPrime;
      _bloomingCellKeys.add('$x,$y');
    });
    await Future.delayed(_motionDelay(80));
    if (!mounted) return;
    setState(() {
      _absorbingCellPrimes.remove('$x,$y');
      _bloomingCellKeys.remove('$x,$y');
    });

    final stepResult = _controller.fire(x, y);

    // ─────────────────────────────────────────────────────────────
    // STEP 2: Initial Target Tile Impact & Detonation (Wave 0 / Wave 1)
    // ─────────────────────────────────────────────────────────────
    final events = stepResult.events;

    final initialEvents = events
        .where((e) =>
            (e is TileDividedEvent && e.wave == 0) ||
            (e is IceCrackedEvent) ||
            (e is CrystalPoppedEvent && e.wave == 1) ||
            (e is CrystalBloomedEvent && e.wave == 1))
        .toList();

    var lastPoppedLocations = <({int x, int y, int primeIndex})>[];

    for (final event in initialEvents) {
      if (event is IceCrackedEvent) {
        _sound.onTileDivided(0);
        _haptics.onTileDivided();
        final currentTile = _displayBoard.get(event.x, event.y);
        if (currentTile != null) {
          final updatedTile = currentTile.crackIce();
          setState(() {
            _displayBoard = _displayBoard.set(event.x, event.y, updatedTile);
            _statusText =
                '❄️ Ice cracked! (${event.remainingLayers} layers left)';
          });
          await Future.delayed(_motionDelay(70));
          if (!mounted) return;
        }
      } else if (event is TileDividedEvent) {
        _sound.onTileDivided(event.removedPrimeIndex);
        _haptics.onTileDivided();
        final currentTile = _displayBoard.get(event.x, event.y);
        if (currentTile != null) {
          final updatedTile = currentTile.removePrime(event.removedPrimeIndex);
          setState(() {
            _displayBoard = _displayBoard.set(event.x, event.y, updatedTile);
            _statusText =
                'Divided factor ${PrimePool.isWildcard(event.removedPrimeIndex) ? "Wildcard" : PrimePool.getPrime(event.removedPrimeIndex)}';
          });
          await Future.delayed(_motionDelay(70));
          if (!mounted) return;
        }
      } else if (event is CrystalPoppedEvent) {
        // Critical mass overcharge bloom before explosion
        setState(() {
          _absorbingCellPrimes['${event.x},${event.y}'] = event.primeIndex;
          _bloomingCellKeys.add('${event.x},${event.y}');
        });
        await Future.delayed(_motionDelay(70));
        if (!mounted) return;
        setState(() {
          _absorbingCellPrimes.remove('${event.x},${event.y}');
          _bloomingCellKeys.remove('${event.x},${event.y}');
        });

        _sound.onCrystalPopped(event.primeIndex, event.wave);
        _haptics.onCrystalPopped(event.wave);
        _triggerScreenShake(event.wave);
        _vfxManager.spawnExplosion(
          x: event.x,
          y: event.y,
          primeIndex: event.primeIndex,
        );
        _vfxManager.spawnBlastWave(
          x: event.x,
          y: event.y,
          primeIndex: event.primeIndex,
          wave: event.wave,
          maxRadius: 1.5,
        );
        lastPoppedLocations
            .add((x: event.x, y: event.y, primeIndex: event.primeIndex));

        setState(() {
          _displayBoard = _displayBoard.set(event.x, event.y, null);
          final wavePoints = 10 * event.wave;
          _controller.recordCascadeWave(
            wave: event.wave,
            primeIndex: event.primeIndex,
            points: wavePoints,
          );
          _floatingTexts.add(FloatingPointText(
            text: '+$wavePoints',
            color: PrimalColors.getPrimeColor(event.primeIndex),
            gridX: event.x,
            gridY: event.y,
            createdAtSeconds: 0,
          ));
          _statusText = 'Wave 1: Crystal detonated!';
        });

        // Visible propagation window for the radial shockwave to reach neighbors
        await Future.delayed(_motionDelay(140));
        if (!mounted) return;
      }
    }

    // ─────────────────────────────────────────────────────────────
    // STEP 3: Domino Cascades for Subsequent Waves (Wave 2, 3, ...)
    // ─────────────────────────────────────────────────────────────
    final remainingWaves = <int>{};
    for (final e in events) {
      if (e is TileDividedEvent && e.wave > 0) remainingWaves.add(e.wave);
      if (e is CrystalPoppedEvent && e.wave > 1) remainingWaves.add(e.wave);
    }
    final sortedWaves = remainingWaves.toList()..sort();

    for (final wave in sortedWaves) {
      final waveDivides = events
          .whereType<TileDividedEvent>()
          .where((e) => e.wave == wave)
          .toList();
      final wavePops = events
          .whereType<CrystalPoppedEvent>()
          .where((e) => e.wave == wave)
          .toList();
      final stoneDestructions = events
          .whereType<StoneBlockerDestroyedEvent>()
          .where((e) => e.wave == wave)
          .toList();

      final chordList = events
          .whereType<ChordWaveEvent>()
          .where((e) => e.wave == wave)
          .toList();
      if (chordList.isNotEmpty) {
        final chordEvent = chordList.first;
        _sound.onChordWave(
            chordEvent.distinctPrimeIndices, chordEvent.multiplier);
        _haptics.onChordWave(chordEvent.distinctPrimeIndices.length);
        setState(() {
          _controller.setChordMultiplier(chordEvent.multiplier);
          _statusText = '🎵 Chord Wave! ${chordEvent.multiplier}x Multiplier!';
        });
      }

      // 1. Kinetic energy propagation: Spawn visible shockwave beams from parent pops to affected neighbors!
      for (final divide in waveDivides) {
        final parent =
            _findClosestPopped(lastPoppedLocations, divide.x, divide.y);
        if (parent != null) {
          _vfxManager.spawnContagionBeam(
            sourceX: parent.x,
            sourceY: parent.y,
            targetX: divide.x,
            targetY: divide.y,
            primeIndex: parent.primeIndex,
          );
        }
      }
      for (final pop in wavePops) {
        final parent = _findClosestPopped(lastPoppedLocations, pop.x, pop.y);
        if (parent != null) {
          _vfxManager.spawnContagionBeam(
            sourceX: parent.x,
            sourceY: parent.y,
            targetX: pop.x,
            targetY: pop.y,
            primeIndex: parent.primeIndex,
          );
        }
      }

      // Brief travel time for shockwave beam to reach neighbor cells
      if (waveDivides.isNotEmpty || wavePops.isNotEmpty) {
        await Future.delayed(_motionDelay(120));
        if (!mounted) return;
      }

      // Stone blocker destruction
      for (final stone in stoneDestructions) {
        _sound.onCrystalPopped(0, wave);
        _vfxManager.spawnExplosion(x: stone.x, y: stone.y, primeIndex: 0);
        _vfxManager.spawnBlastWave(
            x: stone.x, y: stone.y, primeIndex: 0, wave: wave);
        setState(() {
          _displayBoard = _displayBoard.set(stone.x, stone.y, null);
          _floatingTexts.add(FloatingPointText(
            text: '+30 Stone Smashed',
            color: const Color(0xFF94A3B8),
            gridX: stone.x,
            gridY: stone.y,
            createdAtSeconds: 0,
          ));
        });
        await Future.delayed(_motionDelay(70));
        if (!mounted) return;
      }

      // 2. Physical shockwave absorption by adjacent neighbor tiles
      for (final divide in waveDivides) {
        _absorbingCellPrimes['${divide.x},${divide.y}'] =
            divide.removedPrimeIndex;
        _bloomingCellKeys.add('${divide.x},${divide.y}');
      }
      for (final pop in wavePops) {
        _absorbingCellPrimes['${pop.x},${pop.y}'] = pop.primeIndex;
        _bloomingCellKeys.add('${pop.x},${pop.y}');
      }

      if (_absorbingCellPrimes.isNotEmpty) {
        setState(() {});
        await Future.delayed(_motionDelay(110));
        if (!mounted) return;
        setState(() {
          _bloomingCellKeys.clear();
          _absorbingCellPrimes.clear();
        });
      }

      // 3. Apply factor divisions in this wave
      for (final divide in waveDivides) {
        _sound.onTileDivided(divide.removedPrimeIndex);
        _haptics.onTileDivided();
        final currentTile = _displayBoard.get(divide.x, divide.y);
        if (currentTile != null) {
          final updatedTile = currentTile.removePrime(divide.removedPrimeIndex);
          setState(() {
            _displayBoard = _displayBoard.set(divide.x, divide.y, updatedTile);
          });
        }
      }
      if (waveDivides.isNotEmpty) {
        await Future.delayed(_motionDelay(60));
        if (!mounted) return;
      }

      // 4. Staggered crystal detonations: Each exploded tile sends shockwaves to its neighbors!
      final nextPoppedLocations = <({int x, int y, int primeIndex})>[];
      for (final pop in wavePops) {
        // Critical mass overcharge anticipation!
        setState(() {
          _absorbingCellPrimes['${pop.x},${pop.y}'] = pop.primeIndex;
          _bloomingCellKeys.add('${pop.x},${pop.y}');
        });
        await Future.delayed(_motionDelay(65));
        if (!mounted) return;
        setState(() {
          _absorbingCellPrimes.remove('${pop.x},${pop.y}');
          _bloomingCellKeys.remove('${pop.x},${pop.y}');
        });

        _sound.onCrystalPopped(pop.primeIndex, pop.wave);
        _haptics.onCrystalPopped(pop.wave);
        _triggerScreenShake(pop.wave);

        _vfxManager.spawnExplosion(
          x: pop.x,
          y: pop.y,
          primeIndex: pop.primeIndex,
        );
        _vfxManager.spawnBlastWave(
          x: pop.x,
          y: pop.y,
          primeIndex: pop.primeIndex,
          wave: pop.wave,
          maxRadius: 1.5,
        );
        nextPoppedLocations
            .add((x: pop.x, y: pop.y, primeIndex: pop.primeIndex));

        setState(() {
          _displayBoard = _displayBoard.set(pop.x, pop.y, null);
          final wavePoints = 10 * pop.wave;
          _controller.recordCascadeWave(
            wave: pop.wave,
            primeIndex: pop.primeIndex,
            points: wavePoints,
          );
          _floatingTexts.add(FloatingPointText(
            text: pop.wave >= 3
                ? 'CASCADE x${pop.wave} +$wavePoints!'
                : '+$wavePoints',
            color: PrimalColors.getPrimeColor(pop.primeIndex),
            gridX: pop.x,
            gridY: pop.y,
            createdAtSeconds: 0,
          ));
          _statusText = pop.wave >= 3
              ? '⚡ WAVE ${pop.wave} CHAIN REACTION!'
              : 'Wave ${pop.wave}: Cascade reaction!';
        });

        // Micro-stagger between simultaneous pops in the same wave
        if (wavePops.length > 1) {
          await Future.delayed(_motionDelay(85));
          if (!mounted) return;
        }
      }

      if (nextPoppedLocations.isNotEmpty) {
        lastPoppedLocations = nextPoppedLocations;
      }

      // Intermission between cascade waves
      await Future.delayed(_motionDelay(120));
      if (!mounted) return;
    }

    // ─────────────────────────────────────────────────────────────
    // STEP 4: Final State Sync & Game Over / Victory Check
    // ─────────────────────────────────────────────────────────────
    await Future.delayed(_motionDelay(50));
    if (!mounted) return;

    if (events.any((e) => e is OverdriveTriggeredEvent)) {
      _sound.onChordWave(const [0, 1, 2], 2.0);
      _haptics.onChordWave(3);
    }

    setState(() {
      _displayBoard = _controller.state.board;
      _bloomingCellKeys.clear();
      _absorbingCellPrimes.clear();
      _softThunkCellKey = null;
      _isAnimating = false;
    });

    if (_controller.state.isWon) {
      _sound.onVictory();
      _haptics.onVictory();
      _vfxManager.spawnVictoryCelebration(
        width: _controller.state.board.width,
        height: _controller.state.board.height,
      );
      _telemetry.logLevelComplete(
        stage: _controller.currentStage,
        score: _controller.state.score,
        shotsUsed: 30 - _controller.state.shotsRemaining,
        maxChain: _controller.state.maxChain,
      );
      await _runPrimalRushFinale();
      if (_controller.state.maxChain >= 3) {
        _openCascadeReplayDialog(
          _controller.state.maxChain,
          _controller.state.score,
        );
      } else {
        _showVictoryDialog();
      }
    } else if (_controller.state.isGameOver ||
        (_controller.mode == GameMode.levels &&
            _controller.state.shotsRemaining <= 0)) {
      _sound.onGameOver();
      _controller.disarmHammer();
      _telemetry.logLevelFail(
        stage: _controller.currentStage,
        reason: 'Shot budget exhausted',
        movesRemaining: 0,
      );
      if (_controller.mode == GameMode.levels) {
        _showSecondChanceDialog();
      } else {
        _showGameOverDialog();
      }
    } else {
      _updateStatusForStage();
    }
  }

  /// Sugar Crush / Primal Rush Finale: remaining moves fire into empty cells showering coins
  Future<void> _runPrimalRushFinale() async {
    final remaining = _controller.state.shotsRemaining;
    if (remaining <= 0) return;

    setState(() {
      _statusText = '🌟 PRIMAL RUSH: Extra shots converting into bonus gold!';
    });

    for (int i = 0; i < remaining && i < 6; i++) {
      await Future.delayed(_motionDelay(40));
      if (!mounted) return;

      final targetX = (i * 2 + 1) % _controller.state.board.width;
      final targetY = (i * 3 + 2) % _controller.state.board.height;

      _vfxManager.spawnExplosion(
        x: targetX,
        y: targetY,
        primeIndex: i % 4,
      );
      _sound.onCrystalPopped(i % 4, 1);
      _haptics.onTileDivided();
      _controller.addCoins(10);

      setState(() {
        _floatingTexts.add(FloatingPointText(
          text: '+100 GOLD',
          color: const Color(0xFFFFD54F),
          gridX: targetX,
          gridY: targetY,
          createdAtSeconds: 0,
        ));
      });
    }

    await Future.delayed(_motionDelay(60));
  }

  void _triggerHint() {
    if (_hintCount <= 0 || _isAnimating) return;
    setState(() {
      _hintCount--;
      final armedPrime = _controller.state.shotQueue.isNotEmpty
          ? _controller.state.currentShot
          : null;
      if (armedPrime != null) {
        for (int y = 0; y < _controller.state.board.height; y++) {
          for (int x = 0; x < _controller.state.board.width; x++) {
            final tile = _controller.state.board.get(x, y);
            if (tile != null && tile.containsPrime(armedPrime)) {
              _bloomingCellKeys.add('$x,$y');
              _statusText = '💡 Hint: Matching target highlighted!';
              return;
            }
          }
        }
      }
    });
  }

  void _openStageSelect() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StageSelectScreen(
          settings: _settings,
          profile: _profile,
          onLaunchStage: (stage) {
            Navigator.of(context).pop();
            _controller.loadStage(stage);
            _firstMoveCompletedInStage = false;
            _displayBoard = _controller.state.board;
            _updateStatusForStage();
            setState(() {});
          },
        ),
      ),
    );
  }

  void _showSecondChanceDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => SecondChanceDialog(
        playerCoins: _controller.coins,
        onWatchAd: () {
          _telemetry.logSecondChanceAccepted('rewarded_ad');
          _controller.addExtraMoves(5);
          _updateStatusForStage();
          setState(() {});
        },
        onUseCoins: () {
          _telemetry.logSecondChanceAccepted('coins');
          _controller.addCoins(-100);
          _controller.addExtraMoves(5);
          _updateStatusForStage();
          setState(() {});
        },
        onGiveUp: () {
          _controller.consumeLife();
          _showGameOverDialog();
        },
      ),
    );
  }

  void _showVictoryDialog() {
    final starting = _controller.startingShots;
    final remaining = _controller.state.shotsRemaining;
    final int stars;
    if (starting <= 5) {
      stars = remaining >= 1 ? 3 : (remaining == 0 ? 2 : 1);
    } else {
      if (remaining >= (starting * 0.40).ceil()) {
        stars = 3;
      } else if (remaining >= (starting * 0.15).ceil()) {
        stars = 2;
      } else {
        stars = 1;
      }
    }
    _profile.recordWin(stage: _controller.currentStage, stars: stars);
    if (_controller.mode == GameMode.weekly) {
      final weeklyChallenge = WeeklyChallenge.forDate(DateTime.now());
      _profile.recordWeeklyScore(
          weeklyChallenge.weekId, _controller.state.score);
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => VictoryDialog(
        stage: _controller.currentStage,
        score: _controller.state.score,
        maxChain: _controller.state.maxChain,
        stars: stars,
        onShare: () => _openShareDialog(),
        onReplay: () {
          Navigator.of(context).pop();
          _controller.restart();
          _displayBoard = _controller.state.board;
          _updateStatusForStage();
          setState(() {});
        },
        onNextStage: () {
          Navigator.of(context).pop();
          _controller.nextStage();
          _displayBoard = _controller.state.board;
          _updateStatusForStage();
          setState(() {});
        },
      ),
    );
  }

  void _showGameOverDialog() {
    _profile.recordLoss();
    if (_controller.mode == GameMode.endless) {
      _profile.recordContinuumScore(_controller.state.score);
    }
    if (_controller.mode == GameMode.weekly) {
      final weeklyChallenge = WeeklyChallenge.forDate(DateTime.now());
      _profile.recordWeeklyScore(
          weeklyChallenge.weekId, _controller.state.score);
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => GameOverDialog(
        stage: _controller.currentStage,
        mode: _controller.mode,
        score: _controller.state.score,
        onRetry: () {
          Navigator.of(context).pop();
          _controller.restart();
          _displayBoard = _controller.state.board;
          _updateStatusForStage();
          setState(() {});
        },
        onExit: () {
          Navigator.of(context).pop();
          Navigator.of(context).maybePop();
        },
      ),
    );
  }

  void _openShareDialog() {
    showDialog(
      context: context,
      builder: (_) => ShareDialog(
        shareText: _controller.getDailyShareText(),
        replayCode: _controller.getReplayCode(),
        maxChain: _controller.state.maxChain,
      ),
    );
  }

  void _openSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => SettingsSheet(
        settings: _settings,
        onRestart: () {
          _controller.restart();
          _firstMoveCompletedInStage = false;
          _displayBoard = _controller.state.board;
          _updateStatusForStage();
          setState(() {});
        },
        onHome: () {
          Navigator.of(context).maybePop();
        },
        onClearData: () async {
          await _profile.clearData();
          _controller.restart();
          _firstMoveCompletedInStage = false;
          _displayBoard = _controller.state.board;
          _updateStatusForStage();
          setState(() {});
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('All game data cleared.'),
                backgroundColor: Color(0xFFFF5252),
              ),
            );
          }
        },
      ),
    );
  }

  void _openCodexDialog() {
    showDialog(
      context: context,
      builder: (_) => CodexDialog(
        profile: _profile,
        onClose: () => Navigator.of(context).pop(),
      ),
    );
  }

  void _openCascadeReplayDialog(int peakWave, int totalScore) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => CascadeReplayDialog(
        peakWave: peakWave,
        totalScore: totalScore,
        waveDepths: _controller.waveDepths,
        onContinue: () {
          Navigator.of(context).pop();
          _showVictoryDialog();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _controller,
        _settings,
        _pulseController,
        _landscapeController,
        _shakeAnimationController,
      ]),
      builder: (context, _) {
        final armedPrimeIdx = _controller.state.shotQueue.isNotEmpty
            ? _controller.state.currentShot
            : null;

        final isPortrait =
            MediaQuery.of(context).orientation == Orientation.portrait;
        final bgAsset = isPortrait
            ? 'assets/images/fantasy_bg_portrait.jpg'
            : 'assets/images/fantasy_bg.jpg';

        final shakeProgress = _shakeAnimationController.value;
        final shakeOffset = Offset(
          _shakeIntensity * math.sin(shakeProgress * math.pi * 6),
          _shakeIntensity * 0.4 * math.cos(shakeProgress * math.pi * 6),
        );

        return Scaffold(
          backgroundColor: PrimalColors.backgroundBase,
          body: Stack(
            children: [
              // 1. FANTASY PARADISE ARTWORK BACKGROUND
              Positioned.fill(
                child: Image.asset(
                  bgAsset,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  errorBuilder: (context, error, stackTrace) => CustomPaint(
                    painter: FantasyLandscapePainter(
                      animationPhase: _landscapeController.value,
                    ),
                  ),
                ),
              ),
              // Ethereal gradient framing
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 1.2,
                      colors: [
                        Color(0x14080E24),
                        Color(0x33080E24),
                        Color(0x66040714),
                      ],
                      stops: [0.0, 0.7, 1.0],
                    ),
                  ),
                ),
              ),

              // 2. MAIN GAME INTERACTION LAYER
              SafeArea(
                child: Column(
                  children: [
                    // TOP CHROME BAR
                    TopChromeBar(
                      mode: _controller.mode,
                      stage: _controller.currentStage,
                      score: _controller.state.score,
                      shotsRemaining: _controller.state.shotsRemaining,
                      shotsUntilRow: _controller.state.shotsUntilRow,
                      maxChain: _controller.state.maxChain,
                      winStreak: _controller.state.consecutiveWins,
                      overdriveActive: _controller.overdriveActive,
                      canUndo: _controller.canUndo &&
                          _controller.state.shotsRemaining > 0 &&
                          !_controller.state.isGameOver,
                      onModeChanged: (newMode) {
                        _sound.onUiClick();
                        _controller.switchMode(newMode);
                        _displayBoard = _controller.state.board;
                        _updateStatusForStage();
                      },
                      onOpenModeSelector: () {
                        _sound.onUiClick();
                        _openStageSelect();
                      },
                      onUndo: () {
                        if (_controller.state.shotsRemaining <= 0 ||
                            _controller.state.isGameOver) {
                          return;
                        }
                        _sound.onUiClick();
                        _controller.undo();
                        _displayBoard = _controller.state.board;
                        _updateStatusForStage();
                      },
                      onSettings: () {
                        _sound.onUiClick();
                        _openSettings();
                      },
                      onHome: () {
                        _sound.onUiClick();
                        Navigator.of(context).maybePop();
                      },
                      onRestart: () {
                        _sound.onUiClick();
                        _controller.restart();
                        _firstMoveCompletedInStage = false;
                        _displayBoard = _controller.state.board;
                        _updateStatusForStage();
                      },
                    ),

                    // NEON FEVER OVERDRIVE BANNER / CHARGE METER
                    if (_controller.state.isFeverActive)
                      Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 3),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 5),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              PrimalColors.neonMagenta,
                              PrimalColors.primaryCyan
                            ],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: PrimalColors.neonMagenta
                                  .withValues(alpha: 0.55),
                              blurRadius: 16,
                            ),
                          ],
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.flash_on,
                                  color: Colors.white, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                '⚡ NEON FEVER OVERDRIVE (2X PTS) ⚡  Moves: ${_controller.state.feverRemainingMoves}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (_controller.state.feverMeter > 0)
                      Container(
                        width: 160,
                        height: 5,
                        margin: const EdgeInsets.symmetric(vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black38,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor:
                              _controller.state.feverMeter.clamp(0.0, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  PrimalColors.primaryCyan,
                                  PrimalColors.neonMagenta
                                ],
                              ),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ),

                    // STATUS MESSAGE PILL
                    Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 2),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xB3080E24),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0x668CB4FF)),
                      ),
                      child: Text(
                        _statusText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _controller.isHammerArmed
                              ? const Color(0xFFFFD54F)
                              : (_controller.overdriveActive
                                  ? PrimalColors.error
                                  : PrimalColors.accent),
                        ),
                      ),
                    ),

                    // ADAPTIVE BOARD & SIDE PANELS (Wrapped in Screen Shake)
                    Expanded(
                      child: Transform.translate(
                        offset: shakeOffset,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final isWide = constraints.maxWidth >= 720;

                            if (isWide) {
                              // 3-COLUMN DESKTOP / TABLET / LANDSCAPE LAYOUT
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: PrimalSpacing.xxl,
                                    vertical: PrimalSpacing.sm),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    // LEFT: Next Shots Vertical Dock with HOLD pocket
                                    NextShotsPanel(
                                      shotQueue: _controller.state.shotQueue,
                                      heldPrime: _controller.heldShot,
                                      shotsRemaining: _controller.state.mode !=
                                              GameMode.endless
                                          ? _controller.state.shotsRemaining
                                          : null,
                                      onHoldTap: () {
                                        if (!_isAnimating) {
                                          _controller.hold();
                                          _sound.onShotFired(
                                              _controller.state.currentShot);
                                          _haptics.onTileDivided();
                                        }
                                      },
                                      colorblindMode: _settings.colorblindMode,
                                      isVertical: true,
                                    ),

                                    // CENTER: Game Board Grid
                                    Expanded(
                                      child: Center(
                                        child: GameBoardView(
                                          board: _displayBoard,
                                          activePrimeIndex: armedPrimeIdx,
                                          pulsePhase: _pulseController.value,
                                          bloomingCellKeys: _bloomingCellKeys,
                                          absorbingPrimes: _absorbingCellPrimes,
                                          softThunkCellKey: _softThunkCellKey,
                                          ftueTarget: _ftueTarget,
                                          idleHintTarget: _idleHintTarget ??
                                              _controller.state.pityHint,
                                          floatingTexts: _floatingTexts,
                                          mathMode: _settings.mathMode,
                                          colorblindMode:
                                              _settings.colorblindMode,
                                          vfxManager: _vfxManager,
                                          onCellTap: _handleCellTap,
                                          onHoverCell: _onCellHover,
                                        ),
                                      ),
                                    ),

                                    // RIGHT: Cascade Score Card
                                    CascadeScoreCard(
                                      waveCount: _activeWaveCount,
                                      waveHistory: _activeWaveHistory,
                                      chordMultiplier: _activeChordMultiplier,
                                      totalChainScore: _activeChainScore,
                                      currentScore: _controller.state.score,
                                    ),
                                  ],
                                ),
                              );
                            } else {
                              // MOBILE PORTRAIT LAYOUT
                              return Column(
                                children: [
                                  // Compact horizontal queue at top with HOLD pocket
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: PrimalSpacing.lg,
                                        vertical: PrimalSpacing.xs),
                                    child: Center(
                                      child: NextShotsPanel(
                                        shotQueue: _controller.state.shotQueue,
                                        heldPrime: _controller.heldShot,
                                        shotsRemaining: _controller
                                                    .state.mode !=
                                                GameMode.endless
                                            ? _controller.state.shotsRemaining
                                            : null,
                                        onHoldTap: () {
                                          if (!_isAnimating) {
                                            _controller.hold();
                                            _sound.onShotFired(
                                                _controller.state.currentShot);
                                            _haptics.onTileDivided();
                                          }
                                        },
                                        colorblindMode:
                                            _settings.colorblindMode,
                                        isVertical: false,
                                      ),
                                    ),
                                  ),
                                  // Board in center
                                  Expanded(
                                    child: GameBoardView(
                                      board: _displayBoard,
                                      activePrimeIndex: armedPrimeIdx,
                                      pulsePhase: _pulseController.value,
                                      bloomingCellKeys: _bloomingCellKeys,
                                      absorbingPrimes: _absorbingCellPrimes,
                                      softThunkCellKey: _softThunkCellKey,
                                      ftueTarget: _ftueTarget,
                                      idleHintTarget: _idleHintTarget ??
                                          _controller.state.pityHint,
                                      floatingTexts: _floatingTexts,
                                      mathMode: _settings.mathMode,
                                      colorblindMode: _settings.colorblindMode,
                                      vfxManager: _vfxManager,
                                      onCellTap: _handleCellTap,
                                      onHoverCell: _onCellHover,
                                    ),
                                  ),
                                ],
                              );
                            }
                          },
                        ),
                      ),
                    ),

                    // BOTTOM ACTION BAR
                    BottomActionBar(
                      score: _controller.state.score,
                      undoCount: _controller.mode == GameMode.daily
                          ? (3 - _controller.state.undoCount).clamp(0, 3)
                          : 1,
                      canUndo: _controller.canUndo &&
                          !_isAnimating &&
                          _controller.state.shotsRemaining > 0,
                      hintCount: _hintCount,
                      hammerCount: _controller.hammerCount,
                      isHammerArmed: _controller.isHammerArmed,
                      isWon: _controller.state.isWon,
                      isGameOver: _controller.state.isGameOver ||
                          (_controller.mode == GameMode.levels &&
                              _controller.state.shotsRemaining <= 0),
                      shotsRemaining: _controller.state.shotsRemaining,
                      onHome: () => Navigator.of(context).maybePop(),
                      onHammer: () {
                        if (_controller.state.shotsRemaining <= 0 ||
                            _controller.state.isGameOver) {
                          return;
                        }
                        _controller.toggleHammer();
                        _haptics.onTileDivided();
                        _updateStatusForStage();
                      },
                      onUndo: () {
                        if (!_isAnimating &&
                            _controller.state.shotsRemaining > 0 &&
                            !_controller.state.isGameOver) {
                          _controller.undo();
                          _displayBoard = _controller.state.board;
                          _updateStatusForStage();
                        }
                      },
                      onHint: _triggerHint,
                      onSettings: _openSettings,
                      onCodex: _openCodexDialog,
                      onSeasonPass: () =>
                          SeasonPassDialog.show(context, _profile),
                      onWeeklyChallenge: () => WeeklyChallengeDialog.show(
                        context,
                        profile: _profile,
                        onStartWeeklyRun: () {
                          _controller.loadWeeklyChallenge();
                          _displayBoard = _controller.state.board;
                          _sound.onWeeklyChallengeComplete();
                          _updateStatusForStage();
                        },
                      ),
                      onContinue: () {
                        if (_controller.state.isWon) {
                          _controller.nextStage();
                          _displayBoard = _controller.state.board;
                        } else {
                          _triggerHint();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
