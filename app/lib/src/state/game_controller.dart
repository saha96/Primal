import 'package:flutter/foundation.dart';
import 'package:primal_core/primal_core.dart';
import '../storage/player_profile.dart';

/// Game session controller managing game state, game modes, and move execution.
///
/// The [profile] is the single source of truth for durable inventory
/// (coins, lives, hammers, streak). The controller reads from it at session
/// start and writes results back at session end, preventing the split-profile
/// ownership that caused progression loss.
class GameController extends ChangeNotifier {
  GameMode _mode = GameMode.levels;
  int _currentStage = 1;
  int _dailySeed = 0;
  DateTime _dailyDate = DateTime.now().toUtc();
  WeeklyChallenge? _weeklyChallenge;
  final PityEngine _pityEngine = PityEngine();
  late GameState _state;
  late GameState _initialStageState;
  final List<GameState> _history = [];
  final List<int> _waveDepths = [];
  StepResult? _lastStepResult;
  bool _overdriveActive = false;
  bool _isHammerArmed = false;
  final PlayerProfile _profile;

  // Cascade Live Breakdown state
  int _activeWaveCount = 0;
  final List<({int wave, int primeIndex, int points})> _activeWaveHistory = [];
  double _activeChordMultiplier = 1.0;
  int _activeChainScore = 0;

  GameMode get mode => _mode;
  int get currentStage => _currentStage;
  int get dailySeed => _dailySeed;
  WeeklyChallenge? get weeklyChallenge => _weeklyChallenge;
  PityEngine get pityEngine => _pityEngine;
  GameState get state => _state;
  StepResult? get lastStepResult => _lastStepResult;
  bool get canUndo => _state.shotsRemaining > 0 && _state.canUndo;
  bool get overdriveActive => _overdriveActive;
  bool get isHammerArmed => _isHammerArmed;
  int? get heldShot => _state.heldShot;
  int get hammerCount => _profile.hammers;

  /// Cascade breakdown state getters
  int get activeWaveCount => _activeWaveCount;
  List<({int wave, int primeIndex, int points})> get activeWaveHistory =>
      List.unmodifiable(_activeWaveHistory);
  double get activeChordMultiplier => _activeChordMultiplier;
  int get activeChainScore => _activeChainScore;

  void resetCascade() {
    _activeWaveCount = 0;
    _activeWaveHistory.clear();
    _activeChordMultiplier = 1.0;
    _activeChainScore = 0;
    notifyListeners();
  }

  void recordCascadeWave({
    required int wave,
    required int primeIndex,
    required int points,
  }) {
    _activeWaveCount = wave;
    _activeChainScore += points;
    _activeWaveHistory.add((
      wave: wave,
      primeIndex: primeIndex,
      points: points,
    ));
    notifyListeners();
  }

  void setChordMultiplier(double multiplier) {
    _activeChordMultiplier = multiplier;
    notifyListeners();
  }

  /// Durable coin balance from the player profile (single source of truth).
  int get coins => _profile.coins;

  /// Durable lives from the player profile (single source of truth).
  int get lives => _profile.lives;
  int get startingShots => _initialStageState.shotsRemaining;
  List<int> get waveDepths => List.unmodifiable(_waveDepths);

  GameController({
    int initialStage = 1,
    GameMode initialMode = GameMode.levels,
    PlayerProfile? profile,
  }) : _profile = profile ?? PlayerProfile.current {
    _mode = initialMode;
    if (_mode == GameMode.levels) {
      loadStage(initialStage);
    } else if (_mode == GameMode.endless) {
      loadEndlessMode();
    } else if (_mode == GameMode.daily) {
      loadDailyChallenge();
    } else if (_mode == GameMode.weekly) {
      loadWeeklyChallenge();
    }
  }

  /// Switch between Levels, Daily Challenge, Endless Survival, and Weekly modes
  void switchMode(GameMode newMode) {
    if (_mode == newMode) return;
    _mode = newMode;
    if (_mode == GameMode.levels) {
      loadStage(_currentStage);
    } else if (_mode == GameMode.daily) {
      loadDailyChallenge();
    } else if (_mode == GameMode.weekly) {
      loadWeeklyChallenge();
    } else {
      loadEndlessMode();
    }
  }

  void loadDailyPuzzle([DateTime? date]) => loadDailyChallenge(date);

  /// Load a specific stage in Levels Mode (1..30)
  void loadStage(int stage, {int? winStreak}) {
    _mode = GameMode.levels;
    _currentStage = stage;
    _history.clear();
    _waveDepths.clear();
    _lastStepResult = null;
    _overdriveActive = false;
    _isHammerArmed = false;

    // Use the profile's win streak or passed override
    final streak = winStreak ?? _profile.winStreak;

    if (stage <= 5) {
      _initialStageState = OnboardingCurricula.getStage(stage) ??
          GameState(
            board: Board(width: 4, height: 4),
            shotQueue: const [0, 1],
          );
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

    if (streak >= 3) {
      // Free Prism Wildcard Orb preloaded in shot queue!
      startingQueue.insert(0, PrimePool.prismWildcardIndex);
    } else if (streak == 2) {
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

    // Initialize game state from profile for durable economy
    _state = _initialStageState.copyWith(
      shotsRemaining: startingMoves,
      shotQueue: startingQueue,
      coins: _profile.coins,
      lives: _profile.lives,
      consecutiveWins: streak,
      hammerCount: _profile.hammers,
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
      20,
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
      coins: _profile.coins,
      lives: _profile.lives,
      consecutiveWins: _profile.winStreak,
      hammerCount: _profile.hammers,
    );

    _state = _initialStageState;
    notifyListeners();
  }

  /// Initialize deterministic Daily Puzzle
  void loadDailyChallenge([DateTime? date]) {
    _mode = GameMode.daily;
    _dailyDate = (date ?? DateTime.now()).toUtc();
    final now = _dailyDate;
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
      coins: _profile.coins,
      lives: _profile.lives,
      consecutiveWins: _profile.winStreak,
      hammerCount: _profile.hammers,
    );

    _state = _initialStageState;
    notifyListeners();
  }

  /// Initialize Continuum (Endless) Mode with a 100% full synergistic board
  void loadEndlessMode([int? seed]) {
    _mode = GameMode.endless;
    final endlessSeed =
        seed ?? (DateTime.now().millisecondsSinceEpoch & 0x7FFFFFFF);
    _history.clear();
    _waveDepths.clear();
    _lastStepResult = null;
    _overdriveActive = false;
    _isHammerArmed = false;

    // 6x8 board for Continuum Mode: top 4 rows populated, lower 4 rows open buffer
    final board = EndlessEngine.generateFullBoard(
      seed: endlessSeed,
      width: 6,
      height: 8,
      wave: 1,
      startingRows: 4,
    );

    final sm = SplitMix64(endlessSeed);
    final shotRng = Pcg32(sm.nextUint64());
    final queue = List.generate(
      15,
      (_) => EndlessEngine.nextDemandWeightedShot(
        board: board,
        activeKey: const [0, 1, 2],
        rng: shotRng,
      ),
    );

    _initialStageState = GameState(
      board: board,
      shotQueue: queue,
      mode: GameMode.endless,
      shotsRemaining: 99,
      shotsUntilRow: 5,
      rowInterval: 5,
      coins: _profile.coins,
      lives: _profile.lives,
      consecutiveWins: _profile.winStreak,
      hammerCount: _profile.hammers,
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
    if (_mode == GameMode.levels) {
      loadStage(_currentStage);
    } else {
      _state = _initialStageState;
    }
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
    if (_profile.hammers <= 0 && !_isHammerArmed) return;
    if (_state.shotsRemaining <= 0 || _state.isGameOver || _state.isWon) return;
    _isHammerArmed = !_isHammerArmed;
    notifyListeners();
  }

  /// Disarm Sledgehammer targeting mode
  void disarmHammer() {
    if (_isHammerArmed) {
      _isHammerArmed = false;
      notifyListeners();
    }
  }

  /// Buy extra hammers using profile coins
  bool buyHammer({int cost = 100}) {
    if (_profile.spendCoins(cost)) {
      _profile.addHammer(1);
      _state = _state.copyWith(
        coins: _profile.coins,
        hammerCount: _profile.hammers,
      );
      notifyListeners();
      return true;
    }
    return false;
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
    if (_state.shotsRemaining <= 0 || _state.isGameOver || _state.isWon) {
      notifyListeners();
      return StepResult(_state, const []);
    }
    final result = step(_state, HammerAction(x, y));
    if (!result.events.any((e) => e is ActionRejectedEvent)) {
      _history.add(_state);
      _state = result.nextState;
      _lastStepResult = result;
      if (_profile.hammers > 0) {
        _profile.addHammer(-1);
      }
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
    var newQueue = List<int>.from(_state.shotQueue);
    if (newQueue.length < count && !_state.board.isEmpty) {
      final neededPrimes = <int>{};
      for (final tile in _state.board.activeTiles) {
        neededPrimes.addAll(tile.primeIndices);
      }
      final primeList = neededPrimes.isNotEmpty ? neededPrimes.toList() : [0];
      int idx = 0;
      while (newQueue.length < count) {
        newQueue.add(primeList[idx % primeList.length]);
        idx++;
      }
    }
    _state = _state.copyWith(
      shotsRemaining: _state.shotsRemaining + count,
      shotQueue: newQueue,
      isGameOver: false,
    );
    notifyListeners();
  }

  /// Add coins to player balance
  void addCoins(int amount) {
    _profile.addCoins(amount);
    _state = _state.copyWith(coins: _profile.coins);
    notifyListeners();
  }

  /// Deduct 1 life if beyond stage 20
  void consumeLife() {
    if (_profile.lives > 0) {
      _profile.lives -= 1;
      _profile.save();
      _state = _state.copyWith(lives: _profile.lives);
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

      // Check if board still has tiles but queue is exhausted
      if (!_state.isWon &&
          !_state.isGameOver &&
          _state.shotQueue.isEmpty &&
          !_state.board.isEmpty) {
        if (_state.shotsRemaining > 0) {
          final neededPrimes = <int>{};
          for (final tile in _state.board.activeTiles) {
            neededPrimes.addAll(tile.primeIndices);
          }
          final primeList =
              neededPrimes.isNotEmpty ? neededPrimes.toList() : [0];
          final refilled = List<int>.generate(
            _state.shotsRemaining.clamp(1, 5),
            (i) => primeList[i % primeList.length],
          );
          _state = _state.copyWith(shotQueue: refilled);
        } else {
          _state = _state.copyWith(isGameOver: true);
        }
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
    final dailyNum = _dailyDate.year * 1000 + _dailyDate.day;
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
      GameReplay(
        seed: _dailySeed,
        actions: _state.moveHistory,
        modeIndex: _mode.index,
      ),
    );
  }
}
