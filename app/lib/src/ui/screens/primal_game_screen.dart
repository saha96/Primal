import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:primal_core/primal_core.dart';
import '../../audio/haptic_service.dart';
import '../../audio/sound_service.dart';
import '../../state/game_controller.dart';
import '../../state/settings_controller.dart';
import '../../theme/primal_colors.dart';
import '../animation/board_vfx_manager.dart';
import '../components/bottom_action_bar.dart';
import '../components/cascade_score_card.dart';
import '../components/game_board_view.dart';
import '../components/game_over_dialog.dart';
import '../components/mode_selector_dialog.dart';
import '../components/next_shots_panel.dart';
import '../components/pause_dialog.dart';
import '../components/settings_sheet.dart';
import '../components/share_dialog.dart';
import '../components/top_chrome_bar.dart';
import '../components/victory_dialog.dart';
import '../rendering/fantasy_landscape_painter.dart';

/// Primary Game Screen: Hosts the 3D fantasy casual puzzle world,
/// adaptive 3-column desktop/landscape layout and mobile portrait layout,
/// sensory audio/haptic feedback, sequential domino cascades, and live cascade score celebration.
class PrimalGameScreen extends StatefulWidget {
  final GameController? controller;
  final SettingsController? settings;
  final SoundService? soundService;
  final HapticService? hapticService;

  const PrimalGameScreen({
    super.key,
    this.controller,
    this.settings,
    this.soundService,
    this.hapticService,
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
  late final AnimationController _pulseController;
  late final AnimationController _landscapeController;
  late final BoardVfxManager _vfxManager;
  late final Ticker _vfxTicker;

  late Board _displayBoard;
  bool _isAnimating = false;

  final Set<String> _bloomingCellKeys = {};
  String? _softThunkCellKey;
  String _statusText = '';

  // Cascade Live Breakdown state
  int _activeWaveCount = 0;
  final List<({int wave, int primeIndex, int points})> _activeWaveHistory = [];
  double _activeChordMultiplier = 1.0;
  int _activeChainScore = 0;
  int _hintCount = 3;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? GameController(initialStage: 1);
    _settings = widget.settings ?? SettingsController();
    _sound = widget.soundService ?? const SystemSoundService();
    _haptics = widget.hapticService ?? const HapticService();

    _displayBoard = _controller.state.board;

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _landscapeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _vfxManager = BoardVfxManager();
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
    _updateStatusForStage();
  }

  void _onControllerStateChanged() {
    if (!_isAnimating && mounted) {
      setState(() {
        _displayBoard = _controller.state.board;
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerStateChanged);
    _vfxTicker.dispose();
    _vfxManager.dispose();
    _pulseController.dispose();
    _landscapeController.dispose();
    super.dispose();
  }

  void _updateStatusForStage() {
    if (_controller.mode == GameMode.daily) {
      final undosLeft = 3 - _controller.state.undoCount;
      _statusText = 'Daily UTC Challenge · Undos: $undosLeft/3 remaining';
      return;
    }

    if (_controller.mode == GameMode.endless) {
      if (_controller.overdriveActive) {
        _statusText = '⚡ OVERDRIVE ACTIVE: Pressure countdown frozen!';
      } else {
        _statusText =
            'Row pressure incoming in ${_controller.state.shotsUntilRow} shots!';
      }
      return;
    }

    // Levels mode
    switch (_controller.currentStage) {
      case 1:
        _statusText = 'Tap the matching color to ignite the domino reaction!';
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

  /// Sequential Domino Cascade:
  /// 1. Projectile travels across board to target tile
  /// 2. Tile reacts upon impact (divides or explodes with diamond shards)
  /// 3. Contagion beams radiate to 4-connected neighbors wave by wave
  /// 4. Neighbors divide or explode in real-time
  Future<void> _handleCellTap(int x, int y) async {
    if (_isAnimating ||
        _controller.state.isWon ||
        _controller.state.isGameOver) {
      return;
    }

    final armedPrime = _controller.state.shotQueue.isNotEmpty
        ? _controller.state.currentShot
        : null;

    final targetTile = _displayBoard.get(x, y);
    if (targetTile == null ||
        armedPrime == null ||
        !targetTile.containsPrime(armedPrime)) {
      setState(() {
        _softThunkCellKey = '$x,$y';
        _statusText = 'Soft Thunk: Tile lacks armed factor (0 shots wasted).';
        _sound.onSoftThunk();
        _haptics.onSoftThunk();
      });
      await Future.delayed(const Duration(milliseconds: 160));
      if (mounted) {
        setState(() {
          _softThunkCellKey = null;
        });
      }
      return;
    }

    // Set _isAnimating = true BEFORE firing the engine so listeners do not overwrite _displayBoard!
    setState(() {
      _isAnimating = true;
      _activeWaveCount = 0;
      _activeWaveHistory.clear();
      _activeChordMultiplier = 1.0;
      _activeChainScore = 0;
    });

    final stepResult = _controller.fire(x, y);

    // ─────────────────────────────────────────────────────────────
    // STEP 1: Launch Projectile Animation (travels from dock to tile)
    // ─────────────────────────────────────────────────────────────
    _sound.onShotFired(armedPrime);
    _vfxManager.spawnShotProjectile(
      targetX: x,
      targetY: y,
      primeIndex: armedPrime,
    );

    // Wait for projectile to travel to target tile
    await Future.delayed(const Duration(milliseconds: 240));
    if (!mounted) return;

    // ─────────────────────────────────────────────────────────────
    // STEP 2: Initial Target Tile Impact (Wave 0 / Wave 1)
    // ─────────────────────────────────────────────────────────────
    final events = stepResult.events;

    final initialEvents = events
        .where((e) =>
            (e is TileDividedEvent && e.wave == 0) ||
            (e is CrystalPoppedEvent && e.wave == 1) ||
            (e is CrystalBloomedEvent && e.wave == 1))
        .toList();

    var lastPoppedLocations = <({int x, int y, int primeIndex})>[];

    for (final event in initialEvents) {
      if (event is TileDividedEvent) {
        _sound.onTileDivided(event.removedPrimeIndex);
        _haptics.onTileDivided();
        final currentTile = _displayBoard.get(event.x, event.y);
        if (currentTile != null) {
          final updatedTile = currentTile.removePrime(event.removedPrimeIndex);
          setState(() {
            _displayBoard = _displayBoard.set(event.x, event.y, updatedTile);
            _statusText =
                'Divided factor ${PrimePool.getPrime(event.removedPrimeIndex)}';
          });
        }
      } else if (event is CrystalPoppedEvent) {
        _sound.onCrystalPopped(event.primeIndex, event.wave);
        _haptics.onCrystalPopped(event.wave);
        _vfxManager.spawnExplosion(
          x: event.x,
          y: event.y,
          primeIndex: event.primeIndex,
        );
        lastPoppedLocations
            .add((x: event.x, y: event.y, primeIndex: event.primeIndex));

        setState(() {
          _displayBoard = _displayBoard.set(event.x, event.y, null);
          _activeWaveCount = event.wave;
          final wavePoints = 10 * event.wave;
          _activeChainScore += wavePoints;
          _activeWaveHistory.add((
            wave: event.wave,
            primeIndex: event.primeIndex,
            points: wavePoints,
          ));
          _statusText = 'Wave ${event.wave}: Crystal detonated!';
        });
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
      // Natural rhythmic pause between waves
      await Future.delayed(const Duration(milliseconds: 140));
      if (!mounted) return;

      final waveDivides = events
          .whereType<TileDividedEvent>()
          .where((e) => e.wave == wave)
          .toList();
      final wavePops = events
          .whereType<CrystalPoppedEvent>()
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
          _activeChordMultiplier = chordEvent.multiplier;
          _statusText = '🎵 Chord Wave! ${chordEvent.multiplier}x Multiplier!';
        });
      }

      // Spawn contagion energy beams from previous pop locations
      for (final divide in waveDivides) {
        final origin = lastPoppedLocations.isNotEmpty
            ? lastPoppedLocations.first
            : (x: x, y: y, primeIndex: divide.removedPrimeIndex);
        _vfxManager.spawnContagionBeam(
          sourceX: origin.x,
          sourceY: origin.y,
          targetX: divide.x,
          targetY: divide.y,
          primeIndex: divide.removedPrimeIndex,
        );
      }

      // Wait for contagion beam travel
      await Future.delayed(const Duration(milliseconds: 120));
      if (!mounted) return;

      // Apply divisions in this wave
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

      // Apply crystal pops in this wave
      final nextPoppedLocations = <({int x, int y, int primeIndex})>[];
      for (final pop in wavePops) {
        _sound.onCrystalPopped(pop.primeIndex, pop.wave);
        _haptics.onCrystalPopped(pop.wave);
        _vfxManager.spawnExplosion(
          x: pop.x,
          y: pop.y,
          primeIndex: pop.primeIndex,
        );
        nextPoppedLocations
            .add((x: pop.x, y: pop.y, primeIndex: pop.primeIndex));

        setState(() {
          _displayBoard = _displayBoard.set(pop.x, pop.y, null);
          _activeWaveCount = pop.wave;
          final wavePoints = 10 * pop.wave;
          _activeChainScore += wavePoints;
          _activeWaveHistory.add((
            wave: pop.wave,
            primeIndex: pop.primeIndex,
            points: wavePoints,
          ));
          _statusText = 'Wave ${pop.wave}: Cascade reaction!';
        });
      }

      if (nextPoppedLocations.isNotEmpty) {
        lastPoppedLocations = nextPoppedLocations;
      }
    }

    // ─────────────────────────────────────────────────────────────
    // STEP 4: Final State Sync & Game Over / Victory Check
    // ─────────────────────────────────────────────────────────────
    await Future.delayed(const Duration(milliseconds: 80));
    if (!mounted) return;

    if (events.any((e) => e is OverdriveTriggeredEvent)) {
      _sound.onChordWave(const [0, 1, 2], 2.0);
      _haptics.onChordWave(3);
    }

    setState(() {
      _displayBoard = _controller.state.board;
      _bloomingCellKeys.clear();
      _softThunkCellKey = null;
      _isAnimating = false;

      if (_controller.state.isWon) {
        _sound.onVictory();
        _haptics.onVictory();
        _showVictoryDialog();
      } else if (_controller.state.isGameOver) {
        _sound.onGameOver();
        _showGameOverDialog();
      } else {
        _updateStatusForStage();
      }
    });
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
            if (tile != null && tile.primeIndices.contains(armedPrime)) {
              _bloomingCellKeys.add('$x,$y');
              _statusText = '💡 Hint: Matching target highlighted!';
              return;
            }
          }
        }
      }
    });
  }

  void _openPauseDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => PauseDialog(
        mode: _controller.mode,
        stage: _controller.currentStage,
        score: _controller.state.score,
        settings: _settings,
        onResume: () {},
        onRestart: () {
          _controller.restart();
          _displayBoard = _controller.state.board;
          _updateStatusForStage();
          setState(() {});
        },
        onSelectMode: _openModeSelector,
      ),
    );
  }

  void _showVictoryDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => VictoryDialog(
        stage: _controller.currentStage,
        score: _controller.state.score,
        maxChain: _controller.state.maxChain,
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
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => GameOverDialog(
        stage: _controller.currentStage,
        onRetry: () {
          Navigator.of(context).pop();
          _controller.restart();
          _displayBoard = _controller.state.board;
          _updateStatusForStage();
          setState(() {});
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
      builder: (_) => SettingsSheet(settings: _settings),
    );
  }

  void _openModeSelector() {
    showDialog(
      context: context,
      builder: (_) => ModeSelectorDialog(
        currentMode: _controller.mode,
        currentStage: _controller.currentStage,
        onSelectMode: (mode) {
          _controller.switchMode(mode);
          _displayBoard = _controller.state.board;
          _updateStatusForStage();
          setState(() {});
        },
        onSelectStage: (stage) {
          _controller.loadStage(stage);
          _displayBoard = _controller.state.board;
          _updateStatusForStage();
          setState(() {});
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

        return Scaffold(
          backgroundColor: PrimalColors.backgroundBase,
          body: Stack(
            children: [
              // ─────────────────────────────────────────────────────────
              // 1. FANTASY PARADISE ARTWORK & VECTOR BACKGROUND
              // ─────────────────────────────────────────────────────────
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
              // Ultra-light ethereal gradient so the sky, floating castle and waterfalls pop vividly!
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 1.2,
                      colors: [
                        Color(
                            0x14080E24), // only 8% opacity in center - crystal clear artwork!
                        Color(0x33080E24), // 20% opacity mid
                        Color(0x66040714), // subtle border framing
                      ],
                      stops: [0.0, 0.7, 1.0],
                    ),
                  ),
                ),
              ),

              // ─────────────────────────────────────────────────────────
              // 2. MAIN GAME INTERACTION LAYER
              // ─────────────────────────────────────────────────────────
              SafeArea(
                child: Column(
                  children: [
                    // TOP CHROME BAR (Logo, Level Pill with Stars, Moves & Pause)
                    TopChromeBar(
                      mode: _controller.mode,
                      stage: _controller.currentStage,
                      score: _controller.state.score,
                      shotsRemaining: _controller.state.shotsRemaining,
                      shotsUntilRow: _controller.state.shotsUntilRow,
                      maxChain: _controller.state.maxChain,
                      overdriveActive: _controller.overdriveActive,
                      canUndo: _controller.canUndo,
                      onModeChanged: (newMode) {
                        _controller.switchMode(newMode);
                        _displayBoard = _controller.state.board;
                        _updateStatusForStage();
                      },
                      onOpenModeSelector: _openModeSelector,
                      onUndo: () {
                        _controller.undo();
                        _displayBoard = _controller.state.board;
                        _updateStatusForStage();
                      },
                      onPause: _openPauseDialog,
                      onSettings: _openSettings,
                      onRestart: () {
                        _controller.restart();
                        _displayBoard = _controller.state.board;
                        _updateStatusForStage();
                      },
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
                          color: _controller.overdriveActive
                              ? PrimalColors.error
                              : PrimalColors.accent,
                        ),
                      ),
                    ),

                    // ADAPTIVE BOARD & SIDE PANELS
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth >= 720;

                          if (isWide) {
                            // 3-COLUMN DESKTOP / TABLET / LANDSCAPE LAYOUT
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // LEFT: Next Shots Vertical Dock
                                  NextShotsPanel(
                                    shotQueue: _controller.state.shotQueue,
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
                                        softThunkCellKey: _softThunkCellKey,
                                        mathMode: _settings.mathMode,
                                        colorblindMode:
                                            _settings.colorblindMode,
                                        vfxManager: _vfxManager,
                                        onCellTap: _handleCellTap,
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
                                // Compact horizontal queue at top
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 4),
                                  child: NextShotsPanel(
                                    shotQueue: _controller.state.shotQueue,
                                    colorblindMode: _settings.colorblindMode,
                                    isVertical: false,
                                  ),
                                ),
                                // Board in center
                                Expanded(
                                  child: GameBoardView(
                                    board: _displayBoard,
                                    activePrimeIndex: armedPrimeIdx,
                                    pulsePhase: _pulseController.value,
                                    bloomingCellKeys: _bloomingCellKeys,
                                    softThunkCellKey: _softThunkCellKey,
                                    mathMode: _settings.mathMode,
                                    colorblindMode: _settings.colorblindMode,
                                    vfxManager: _vfxManager,
                                    onCellTap: _handleCellTap,
                                  ),
                                ),
                              ],
                            );
                          }
                        },
                      ),
                    ),

                    // BOTTOM ACTION BAR (Score, Prominent Badged Buttons, Continue CTA)
                    BottomActionBar(
                      score: _controller.state.score,
                      undoCount: _controller.mode == GameMode.daily
                          ? (3 - _controller.state.undoCount).clamp(0, 3)
                          : 1,
                      canUndo: _controller.canUndo && !_isAnimating,
                      hintCount: _hintCount,
                      onUndo: () {
                        if (!_isAnimating) {
                          _controller.undo();
                          _displayBoard = _controller.state.board;
                          _updateStatusForStage();
                        }
                      },
                      onHint: _triggerHint,
                      onSettings: _openSettings,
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
