import 'package:meta/meta.dart';
import 'board.dart';

enum GameMode { levels, endless, daily }

/// Immutable snapshot of the game state
@immutable
class GameState {
  final Board board;
  final List<int> shotQueue; // Prime indices [current, next1, next2, ...]
  final int score;
  final int shotsRemaining; // Used in Levels mode
  final int shotsUntilRow;  // Used in Endless / Daily mode
  final int rowInterval;
  final int missPenalty;
  final int maxChain;
  final GameMode mode;
  final bool isWon;
  final bool isGameOver;

  const GameState({
    required this.board,
    required this.shotQueue,
    this.score = 0,
    this.shotsRemaining = 30,
    this.shotsUntilRow = 5,
    this.rowInterval = 5,
    this.missPenalty = 1,
    this.maxChain = 0,
    this.mode = GameMode.levels,
    this.isWon = false,
    this.isGameOver = false,
  });

  int get currentShot => shotQueue.isNotEmpty ? shotQueue.first : 0;

  GameState copyWith({
    Board? board,
    List<int>? shotQueue,
    int? score,
    int? shotsRemaining,
    int? shotsUntilRow,
    int? rowInterval,
    int? missPenalty,
    int? maxChain,
    GameMode? mode,
    bool? isWon,
    bool? isGameOver,
  }) {
    return GameState(
      board: board ?? this.board,
      shotQueue: shotQueue ?? this.shotQueue,
      score: score ?? this.score,
      shotsRemaining: shotsRemaining ?? this.shotsRemaining,
      shotsUntilRow: shotsUntilRow ?? this.shotsUntilRow,
      rowInterval: rowInterval ?? this.rowInterval,
      missPenalty: missPenalty ?? this.missPenalty,
      maxChain: maxChain ?? this.maxChain,
      mode: mode ?? this.mode,
      isWon: isWon ?? this.isWon,
      isGameOver: isGameOver ?? this.isGameOver,
    );
  }
}

/// The result of evaluating a single game step
class StepResult {
  final GameState nextState;
  final List<dynamic> events; // Ordered list of GameEvents

  const StepResult(this.nextState, this.events);
}
