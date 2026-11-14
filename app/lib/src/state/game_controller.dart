import 'package:flutter/foundation.dart';
import 'package:primal_core/primal_core.dart';

/// Game session controller managing game state, game modes, and move execution.
class GameController extends ChangeNotifier {
  GameMode _mode = GameMode.levels;
  int _currentStage = 1;
  int _dailySeed = 0;
  WeeklyChallenge? _weeklyChallenge;
  final PityEngine _pityEngine = PityEngine();
  late GameState _state;
  late GameState _initialStageState;
  final List<GameState> _history = [];
  final List<int> _waveDepths = [];
  StepResult? _lastStepResult;
  bool _overdriveActive = false;
  bool _isHammerArmed = false;

  GameMode get mode => _mode;
  int get currentStage => _currentStage;
  int get dailySeed => _dailySeed;
  WeeklyChallenge? get weeklyChallenge => _weeklyChallenge;
  PityEngine get pityEngine => _pityEngine;
  GameState get state => _state;
  StepResult? get lastStepResult => _lastStepResult;
  bool get canUndo => _state.canUndo;
  bool get overdriveActive => _overdriveActive;
  bool get isHammerArmed => _isHammerArmed;
  int? get heldShot => _state.heldShot;
  int get hammerCount => _state.hammerCount;
  int get coins => _state.coins;
  int get lives => _state.lives;
  List<int> get waveDepths => List.unmodifiable(_waveDepths);

  GameController(
      {int initialStage = 1, GameMode initialMode = GameMode.levels}) {
    _mode = initialMode;
    if (_mode == GameMode.levels) {
      loadStage(initialStage);
    } else if (_mode == GameMode.daily) {
      loadDailyPuzzle();
    } else {
      loadEndlessMode();
    }
  }

  /// Switch between Levels, Daily Challenge, and Endless Survival modes
  void switchMode(GameMode newMode) {
    if (_mode == newMode) return;
    _mode = newMode;
    if (_mode == GameMode.levels) {
      loadStage(_currentStage);
    } else if (_mode == GameMode.daily) {
      loadDailyPuzzle();
    } else {
      loadEndlessMode();
    }
  }

  /// Load a specific level mode stage
  void loadStage(int stage, {int winStreak = 0}) {
    _mode = GameMode.levels;
    _currentStage = stage;
    _history.clear();
    _waveDepths.clear();
    _lastStepResult = null;
    _overdriveActive = false;
    _isHammerArmed = false;

    if (stage <= 5) {
      _initialStageState = OnboardingCurricula.getStage(stage) ??
          OnboardingCurricula.getStage(1)!;
    } else {
      final levelData = LevelBuilder.buildLevel(
        stage: stage,
        seed: 42000 + stage * 7919,
      );
      _initialStageState = levelData.initialState;
    }

    // Apply Win-Streak Fire Bonuses
    var startingQueue = List<int>.from(_initialStageState.shotQueue);
    var startingMoves = _initialStageState.shotsRemaining;

    if (winStreak >= 3) {
      // Free Prism Wildcard Orb preloaded in shot queue!
      startingQueue.insert(0, PrimePool.prismWildcardIndex);
    } else if (winStreak == 2) {
      // +2 Extra moves starting bonus
      startingMoves += 2;
    }

    // Apply Sawtooth Pity Assist Engine
    (int, int)? pityHint;
    final pityTier = _pityEngine.getPityTier(stage);
    if (pityTier == PityTier.bonusAmmo) {
      startingMoves += 2; // +2 Pity Assist Ammo
    } else if (pityTier == PityTier.hint && startingQueue.isNotEmpty) {
      pityHint = _pityEngine.findBestOpeningMove(
          _initialStageState.board, startingQueue.first);
    }

    _state = _initialStageState.copyWith(
      shotQueue: startingQueue,
      shotsRemaining: startingMoves,
      consecutiveWins: winStreak,
      pityHint: pityHint,
    );
    notifyListeners();
  }

  /// Load Weekly Mutation Challenge
  void loadWeeklyChallenge([WeeklyChallenge? challenge]) {
    final weekly = challenge ?? WeeklyChallenge.forDate(DateTime.now());
    _mode = GameMode.weekly;
    _weeklyChallenge = weekly;
    _history.clear();
    _waveDepths.clear();
    _lastStepResult = null;
    _overdriveActive = false;
    _isHammerArmed = false;

    final params = DifficultyParams.forStage(6);
    final board = LevelGenerator.generateBoard(
      seed: weekly.seed,
      params: params,
      width: 6,
      height: 8,
    );

    final sm = SplitMix64(weekly.seed);
    final shotRng = Pcg32(sm.nextUint64());
    final queue = List.generate(
      15,
      (_) => FairShotGenerator.nextShot(
        board: board,
        activeKey: params.activeKey,
        rng: shotRng,
      ),
    );

    _initialStageState = GameState(
      board: board,
      shotQueue: queue,
      mode: GameMode.weekly,
      activeMutation: weekly.mutation,
      shotsUntilRow: 5,
      rowInterval: 5,
    );

    _state = _initialStageState;
    notifyListeners();
  }

  /// Load today's UTC deterministic daily puzzle
  void loadDailyPuzzle([DateTime? utcDate]) {
    _mode = GameMode.daily;
    final now = (utcDate ?? DateTime.now()).toUtc();
    _dailySeed = now.year * 10000 + now.month * 100 + now.day;
    _history.clear();
    _waveDepths.clear();
    _lastStepResult = null;
    _overdriveActive = false;
    _isHammerArmed = false;

    final stageOffset = 10 + (now.day % 12);
    final levelData = LevelBuilder.buildLevel(
      stage: stageOffset,
      seed: _dailySeed,
    );

    _initialStageState = levelData.initialState.copyWith(
      mode: GameMode.daily,
      shotsRemaining: levelData.shotBudget + 1,
    );

    _state = _initialStageState;
    notifyListeners();
  }

  /// Initialize Endless pressure survival mode
  void loadEndlessMode([int? seed]) {
    _mode = GameMode.endless;
    final endlessSeed =
        seed ?? (DateTime.now().millisecondsSinceEpoch & 0x7FFFFFFF);
    _history.clear();
    _waveDepths.clear();
    _lastStepResult = null;
    _overdriveActive = false;
    _isHammerArmed = false;

    final params = DifficultyParams.forStage(5);
    final board = LevelGenerator.generateBoard(
      seed: endlessSeed,
      params: params,
      width: 6,
      height: 8,
    );

    final sm = SplitMix64(endlessSeed);
    final shotRng = Pcg32(sm.nextUint64());
    final queue = List.generate(
      15,
      (_) => FairShotGenerator.nextShot(
        board: board,
        activeKey: params.activeKey,
        rng: shotRng,
      ),
    );

    _initialStageState = GameState(
      board: board,
      shotQueue: queue,
      mode: GameMode.endless,
      shotsUntilRow: 5,
      rowInterval: 5,
    );

    _state = _initialStageState;
    notifyListeners();
  }

  /// Restart current stage or challenge from beginning
  void restart() {
    _history.clear();
    _waveDepths.clear();
    _lastStepResult = null;
    _overdriveActive = false;
    _isHammerArmed = false;
    _state = _initialStageState;
    notifyListeners();
  }

  /// Advance to the next level (Levels mode only)
  void nextStage() {
    if (_mode == GameMode.levels) {
      final wasWon = _state.isWon;
      if (wasWon) {
        _pityEngine.recordWin(_currentStage);
      }
      final streak = wasWon ? _state.consecutiveWins + 1 : 0;
      loadStage(_currentStage + 1, winStreak: streak);
    } else {
      restart();
    }
  }

  /// Toggle Sledgehammer targeting mode
  void toggleHammer() {
    if (_state.hammerCount <= 0 && !_isHammerArmed) return;
    _isHammerArmed = !_isHammerArmed;
    notifyListeners();
  }

  /// Hold or swap the active shot into the Hold pocket
  StepResult hold() {
    if (_state.isWon || _state.isGameOver) return StepResult(_state, const []);
    final result = step(_state, const HoldAction());
    _state = result.nextState;
    _lastStepResult = result;
    notifyListeners();
    return result;
  }

  /// Execute a hammer smash at cell (x, y)
  StepResult hammer(int x, int y) {
    _isHammerArmed = false;
    final result = step(_state, HammerAction(x, y));
    if (!result.events.any((e) => e is ActionRejectedEvent)) {
      _history.add(_state);
      _state = result.nextState;
      _lastStepResult = result;
      notifyListeners();
    }
    return result;
  }

  /// Trigger Neon Fever Overdrive (for power-ups and testing)
  void triggerFever({int durationMoves = 5}) {
    _state = _state.copyWith(
      isFeverActive: true,
      feverRemainingMoves: durationMoves,
      feverMeter: 1.0,
    );
    notifyListeners();
  }

  /// Grant extra shots (for Second Chance video/coins offer)
  void addExtraMoves(int count) {
    _state = _state.copyWith(
      shotsRemaining: _state.shotsRemaining + count,
      isGameOver: false,
    );
    notifyListeners();
  }

  /// Add coins to player balance
  void addCoins(int amount) {
    _state = _state.copyWith(coins: _state.coins + amount);
    notifyListeners();
  }

  /// Deduct 1 life if beyond stage 20
  void consumeLife() {
    if (_currentStage > 20) {
      _state = _state.copyWith(lives: (_state.lives - 1).clamp(0, 5));
      notifyListeners();
    }
  }

  /// Execute a fire action at target cell (x, y)
  StepResult fire(int x, int y) {
    if (_isHammerArmed) {
      return hammer(x, y);
    }

    if (_state.isWon || _state.isGameOver) {
      return StepResult(_state, const []);
    }

    final result = step(_state, FireAction(x, y));
    final wasRejected = result.events.any((e) => e is ActionRejectedEvent);

    if (!wasRejected) {
      _history.add(_state);
      _state = result.nextState;

      if (_state.isWon) {
        _pityEngine.recordWin(_currentStage);
      } else if (_state.isGameOver) {
        _pityEngine.recordLoss(_currentStage);
      }

      // Track max wave depth for this shot (for skyline bar generation)
      final pops = result.events.whereType<CrystalPoppedEvent>().toList();
      final maxWaveThisShot = pops.isEmpty
          ? 0
          : pops.map((e) => e.wave).reduce((a, b) => a > b ? a : b);
      _waveDepths.add(maxWaveThisShot);

      _overdriveActive = result.events.any((e) => e is OverdriveTriggeredEvent);
    }
    _lastStepResult = result;

    notifyListeners();
    return result;
  }

  /// Undo the last move
  bool undo() {
    if (!_state.canUndo) return false;
    final result = step(_state, const UndoAction());
    _state = result.nextState;
    if (_waveDepths.isNotEmpty) {
      _waveDepths.removeLast();
    }
    _lastStepResult = null;
    notifyListeners();
    return true;
  }

  /// Generates the official Daily Puzzle spoiler-free share text
  String getDailyShareText() {
    final now = DateTime.now().toUtc();
    final dailyNum = now.year * 1000 + now.day;
    return SkylineFormatter.format(
      dailyNumber: dailyNum,
      shotsUsed: _initialStageState.shotsRemaining - _state.shotsRemaining,
      shotBudget: _initialStageState.shotsRemaining,
      peakChain: _state.maxChain,
      waveDepths: _waveDepths,
      cleared: _state.isWon,
      undosUsed: _state.undoCount,
    );
  }

  /// Generates compact Base32 replay string for offline verification
  String getReplayCode() {
    return ReplayCodec.encode(
      GameReplay(seed: _dailySeed, moves: _state.moveHistory),
    );
  }
}
