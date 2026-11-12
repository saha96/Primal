import 'package:flutter/material.dart';
import 'package:primal_core/primal_core.dart';
import '../../audio/haptic_service.dart';
import '../../audio/sound_service.dart';
import '../../state/game_controller.dart';
import '../../state/settings_controller.dart';
import '../../theme/primal_colors.dart';
import '../animation/animation_queue.dart';
import '../components/game_board_view.dart';
import '../components/game_over_dialog.dart';
import '../components/settings_sheet.dart';
import '../components/share_dialog.dart';
import '../components/shot_launcher_bar.dart';
import '../components/top_chrome_bar.dart';
import '../components/victory_dialog.dart';

/// Primary Game Screen hosting sensory presentation, board, and launcher.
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
    with SingleTickerProviderStateMixin {
  late final GameController _controller;
  late final SettingsController _settings;
  late final SoundService _sound;
  late final HapticService _haptics;
  late final AnimationController _pulseController;

  final Set<String> _bloomingCellKeys = {};
  String? _softThunkCellKey;
  String _statusText = '';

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

    _updateStatusForStage();
  }

  @override
  void dispose() {
    _pulseController.dispose();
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
          } else if (event is CrystalPoppedEvent) {
            _bloomingCellKeys.add('${event.x},${event.y}');
            _sound.onCrystalPopped(event.primeIndex, event.wave);
            _haptics.onCrystalPopped(event.wave);
            _statusText = 'Wave ${event.wave}: Crystal popped!';
          } else if (event is ChordWaveEvent) {
            _sound.onChordWave(event.distinctPrimeIndices, event.multiplier);
            _haptics.onChordWave(event.distinctPrimeIndices.length);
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

    if (armedPrime != null) {
      _sound.onShotFired(armedPrime);
    }
    queue.processEvents(stepResult.events);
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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_controller, _settings, _pulseController]),
      builder: (context, _) {
        final armedPrimeIdx = _controller.state.shotQueue.isNotEmpty
            ? _controller.state.currentShot
            : null;

        return Scaffold(
          backgroundColor: PrimalColors.backgroundBase,
          body: SafeArea(
            child: Column(
              children: [
                // Fixed-Height Top Chrome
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

                // Live Event / Pacing Banner
                Container(
                  width: double.infinity,
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  color: PrimalColors.surfaceElevated.withAlpha(120),
                  child: Text(
                    _statusText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _controller.overdriveActive
                          ? PrimalColors.error
                          : PrimalColors.accent,
                    ),
                  ),
                ),

                // Interactive Board Area
                Expanded(
                  child: GameBoardView(
                    board: _controller.state.board,
                    activePrimeIndex: armedPrimeIdx,
                    pulsePhase: _pulseController.value,
                    bloomingCellKeys: _bloomingCellKeys,
                    softThunkCellKey: _softThunkCellKey,
                    mathMode: _settings.mathMode,
                    colorblindMode: _settings.colorblindMode,
                    onCellTap: _handleCellTap,
                  ),
                ),

                // Bottom Shot Launcher Bar
                ShotLauncherBar(
                  shotQueue: _controller.state.shotQueue,
                  colorblindMode: _settings.colorblindMode,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
