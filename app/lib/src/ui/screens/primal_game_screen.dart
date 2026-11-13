import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:primal_core/primal_core.dart';
import '../../audio/haptic_service.dart';
import '../../audio/sound_service.dart';
import '../../state/game_controller.dart';
import '../../state/settings_controller.dart';
import '../../theme/primal_colors.dart';
import '../animation/animation_queue.dart';
import '../animation/board_vfx_manager.dart';
import '../components/bottom_action_bar.dart';
import '../components/cascade_score_card.dart';
import '../components/game_board_view.dart';
import '../components/game_over_dialog.dart';
import '../components/mode_selector_dialog.dart';
import '../components/next_shots_panel.dart';
import '../components/settings_sheet.dart';
import '../components/share_dialog.dart';
import '../components/top_chrome_bar.dart';
import '../components/victory_dialog.dart';
import '../rendering/fantasy_landscape_painter.dart';

/// Primary Game Screen: Hosts the 3D fantasy casual puzzle world,
/// adaptive 3-column desktop/landscape layout and mobile portrait layout,
/// sensory audio/haptic feedback, and live cascade score celebration.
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

    _updateStatusForStage();
  }

  @override
  void dispose() {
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

  void _handleCellTap(int x, int y) {
    if (_controller.state.isWon || _controller.state.isGameOver) return;

    final armedPrime = _controller.state.shotQueue.isNotEmpty
        ? _controller.state.currentShot
        : null;

    final stepResult = _controller.fire(x, y);

    // Reset current cascade breakdown for the new shot
    _activeWaveCount = 0;
    _activeWaveHistory.clear();
    _activeChordMultiplier = 1.0;
    _activeChainScore = 0;

    int? lastPoppedX;
    int? lastPoppedY;

    // Firing spark animation: fly from launcher to target tile
    if (armedPrime != null &&
        !stepResult.events.any((e) => e is ActionRejectedEvent)) {
      _sound.onShotFired(armedPrime);
      _vfxManager.spawnShotProjectile(
        targetX: x,
        targetY: y,
        primeIndex: armedPrime,
      );
    }

    final queue = AnimationQueue(
      reducedMotion: _settings.reducedMotion,
      onEvent: (event) {
        if (!mounted) return;
        setState(() {
          if (event is ActionRejectedEvent) {
            _softThunkCellKey = '$x,$y';
            _statusText =
                'Soft Thunk: Tile lacks armed factor (0 shots wasted).';
            _sound.onSoftThunk();
            _haptics.onSoftThunk();
          } else if (event is TileDividedEvent) {
            _sound.onTileDivided(event.removedPrimeIndex);
            _haptics.onTileDivided();
            _statusText =
                'Divided factor ${PrimePool.getPrime(event.removedPrimeIndex)}';

            // Contagion beam animation: energy spreads from exploded crystal to neighbor
            if (event.wave > 0 && lastPoppedX != null && lastPoppedY != null) {
              _vfxManager.spawnContagionBeam(
                sourceX: lastPoppedX!,
                sourceY: lastPoppedY!,
                targetX: event.x,
                targetY: event.y,
                primeIndex: event.removedPrimeIndex,
              );
            }
          } else if (event is CrystalPoppedEvent) {
            _bloomingCellKeys.add('${event.x},${event.y}');
            _sound.onCrystalPopped(event.primeIndex, event.wave);
            _haptics.onCrystalPopped(event.wave);

            // Explosion VFX animation: shockwave, starburst, flying diamond shards
            _vfxManager.spawnExplosion(
              x: event.x,
              y: event.y,
              primeIndex: event.primeIndex,
            );
            lastPoppedX = event.x;
            lastPoppedY = event.y;

            _activeWaveCount = event.wave;
            final wavePoints = 10 * event.wave;
            _activeChainScore += wavePoints;
            _activeWaveHistory.add((
              wave: event.wave,
              primeIndex: event.primeIndex,
              points: wavePoints,
            ));
            _statusText = 'Wave ${event.wave}: Crystal popped!';
          } else if (event is ChordWaveEvent) {
            _sound.onChordWave(event.distinctPrimeIndices, event.multiplier);
            _haptics.onChordWave(event.distinctPrimeIndices.length);
            _activeChordMultiplier = event.multiplier;
            _statusText = '🎵 Chord Wave! ${event.multiplier}x Multiplier!';
          } else if (event is OverdriveTriggeredEvent) {
            _statusText = '⚡ OVERDRIVE! Countdown timer frozen!';
            _haptics.onChordWave(3);
          } else if (event is RowSpawnedEvent) {
            _statusText = '⚠️ Pressure Shift: New row entered the board!';
            _haptics.onSoftThunk();
          }
        });
      },
      onComplete: () {
        if (!mounted) return;
        setState(() {
          _bloomingCellKeys.clear();
          _softThunkCellKey = null;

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
      },
    );

    queue.processEvents(stepResult.events);
  }

  void _triggerHint() {
    if (_hintCount <= 0) return;
    setState(() {
      _hintCount--;
      // Find a tile containing the armed shot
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
          _updateStatusForStage();
          setState(() {});
        },
        onNextStage: () {
          Navigator.of(context).pop();
          _controller.nextStage();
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
          _updateStatusForStage();
          setState(() {});
        },
        onSelectStage: (stage) {
          _controller.loadStage(stage);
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

        return Scaffold(
          backgroundColor: PrimalColors.backgroundBase,
          body: Stack(
            children: [
              // ─────────────────────────────────────────────────────────
              // 1. FANTASY PARADISE ARTWORK & VECTOR BACKGROUND
              // ─────────────────────────────────────────────────────────
              Positioned.fill(
                child: Image.asset(
                  'assets/images/fantasy_bg.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => CustomPaint(
                    painter: FantasyLandscapePainter(
                      animationPhase: _landscapeController.value,
                    ),
                  ),
                ),
              ),
              // Soft dark center vignette ensuring crisp contrast for the board
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 0.9,
                      colors: [
                        Color(0xD90A1028),
                        Color(0x990C1433),
                        Color(0x33000000),
                        Colors.transparent,
                      ],
                      stops: [0.0, 0.55, 0.85, 1.0],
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
                        _updateStatusForStage();
                      },
                      onOpenModeSelector: _openModeSelector,
                      onUndo: () {
                        _controller.undo();
                        _updateStatusForStage();
                      },
                      onSettings: _openSettings,
                      onRestart: () {
                        _controller.restart();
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
                        color: const Color(0x66080E24),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0x338CB4FF)),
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
                            // 3-COLUMN DESKTOP / TABLET / LANDSCAPE LAYOUT (Matching Mockup)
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
                                        board: _controller.state.board,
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
                                    board: _controller.state.board,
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

                    // BOTTOM ACTION BAR (Score, Circular Badged Buttons, Continue CTA)
                    BottomActionBar(
                      score: _controller.state.score,
                      undoCount: _controller.mode == GameMode.daily
                          ? (3 - _controller.state.undoCount).clamp(0, 3)
                          : 1,
                      canUndo: _controller.canUndo,
                      hintCount: _hintCount,
                      onUndo: () {
                        _controller.undo();
                        _updateStatusForStage();
                      },
                      onHint: _triggerHint,
                      onSettings: _openSettings,
                      onContinue: () {
                        if (_controller.state.isWon) {
                          _controller.nextStage();
                        } else {
                          // Trigger strategic auto-aim or continue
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
