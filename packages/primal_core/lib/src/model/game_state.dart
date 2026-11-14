import 'package:meta/meta.dart';
import 'action.dart';
import 'board.dart';
import 'event.dart';
import 'weekly_challenge.dart';

enum GameMode { levels, endless, daily, weekly }

/// Immutable snapshot of the entire game simulation state.
@immutable
class GameState {
  final Board board;
  final List<int> shotQueue; // Prime indices [active, next1, next2, ...]
  final int? heldShot; // Prime index currently in the Hold pocket
  final int hammerCount; // Number of Divine Sledgehammer boosters available
  final int coins; // Soft currency earned through clears & cascading
  final int lives; // Lives system (5 max)
  final int consecutiveWins; // Win-streak counter
  final int score;
  final int shotsRemaining; // Used in Levels and Daily mode
  final int shotsUntilRow; // Used in Endless mode
  final int rowInterval;
  final int missPenalty;
  final int maxChain; // Peak cascade wave length reached
  final double feverMeter; // Neon Fever Overdrive charge (0.0 to 1.0)
  final bool isFeverActive; // Whether 2x scoring Fever is active
  final int feverRemainingMoves; // Number of fever moves remaining
  final WeeklyMutation? activeMutation; // Modifier for Weekly Challenge
  final (
    int,
    int
  )? pityHint; // Soft hint coordinate (r, c) granted by Pity Engine
  final GameMode mode;
  final bool isWon;
  final bool isGameOver;
  final List<FireAction> moveHistory;
  final int undoCount;
  final List<GameState> history; // For undo support

  const GameState({
    required this.board,
    required this.shotQueue,
    this.heldShot,
    this.hammerCount = 3,
    this.coins = 100,
    this.lives = 5,
    this.consecutiveWins = 0,
    this.score = 0,
    this.shotsRemaining = 30,
    this.shotsUntilRow = 5,
    this.rowInterval = 5,
    this.missPenalty = 1,
    this.maxChain = 0,
    this.feverMeter = 0.0,
    this.isFeverActive = false,
    this.feverRemainingMoves = 0,
    this.activeMutation,
    this.pityHint,
    this.mode = GameMode.levels,
    this.isWon = false,
    this.isGameOver = false,
    this.moveHistory = const [],
    this.undoCount = 0,
    this.history = const [],
  });

  int get currentShot => shotQueue.isNotEmpty ? shotQueue.first : 0;

  bool get canUndo =>
      history.isNotEmpty &&
      !isGameOver &&
      !isWon &&
      (mode != GameMode.daily || undoCount < 3);

  /// Computes a deterministic integer hash representing the board layout and score
  int get stateHash {
    int h = 17;
    h = 37 * h + score;
    h = 37 * h + shotsRemaining;
    h = 37 * h + maxChain;
    h = 37 * h + (heldShot ?? 99);
    h = 37 * h + (isWon ? 1 : 0);
    h = 37 * h + (isGameOver ? 1 : 0);
    h = 37 * h + board.hashCode;
    return h & 0x7FFFFFFF;
  }

  GameState copyWith({
    Board? board,
    List<int>? shotQueue,
    int? heldShot,
    bool clearHeldShot = false,
    int? hammerCount,
    int? coins,
    int? lives,
    int? consecutiveWins,
    int? score,
    int? shotsRemaining,
    int? shotsUntilRow,
    int? rowInterval,
    int? missPenalty,
    int? maxChain,
    double? feverMeter,
    bool? isFeverActive,
    int? feverRemainingMoves,
    WeeklyMutation? activeMutation,
    (int, int)? pityHint,
    bool clearPityHint = false,
    GameMode? mode,
    bool? isWon,
    bool? isGameOver,
    List<FireAction>? moveHistory,
    int? undoCount,
    List<GameState>? history,
  }) {
    return GameState(
      board: board ?? this.board,
      shotQueue: shotQueue ?? this.shotQueue,
      heldShot: clearHeldShot ? null : (heldShot ?? this.heldShot),
      hammerCount: hammerCount ?? this.hammerCount,
      coins: coins ?? this.coins,
      lives: lives ?? this.lives,
      consecutiveWins: consecutiveWins ?? this.consecutiveWins,
      score: score ?? this.score,
      shotsRemaining: shotsRemaining ?? this.shotsRemaining,
      shotsUntilRow: shotsUntilRow ?? this.shotsUntilRow,
      rowInterval: rowInterval ?? this.rowInterval,
      missPenalty: missPenalty ?? this.missPenalty,
      maxChain: maxChain ?? this.maxChain,
      feverMeter: feverMeter ?? this.feverMeter,
      isFeverActive: isFeverActive ?? this.isFeverActive,
      feverRemainingMoves: feverRemainingMoves ?? this.feverRemainingMoves,
      activeMutation: activeMutation ?? this.activeMutation,
      pityHint: clearPityHint ? null : (pityHint ?? this.pityHint),
      mode: mode ?? this.mode,
      isWon: isWon ?? this.isWon,
      isGameOver: isGameOver ?? this.isGameOver,
      moveHistory: moveHistory ?? this.moveHistory,
      undoCount: undoCount ?? this.undoCount,
      history: history ?? this.history,
    );
  }
}

/// The result of evaluating a single game action through the pure reducer
class StepResult {
  final GameState nextState;
  final List<GameEvent> events; // Ordered list of emitted events

  const StepResult(this.nextState, this.events);
}
