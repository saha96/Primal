import '../engine/reducer.dart';
import '../model/action.dart';
import '../model/board.dart';
import '../model/game_state.dart';
import '../prng/pcg32.dart';
import '../prng/splitmix64.dart';
import 'difficulty.dart';
import 'level_generator.dart';
import 'onboarding_curricula.dart';

/// Full level definition including initial board, shot queue, budget, and verified witness moves.
class LevelData {
  final int stage;
  final int seed;
  final Board board;
  final List<int> shotQueue;
  final int shotBudget;
  final List<FireAction> witnessMoves;
  final DifficultyParams params;

  const LevelData({
    required this.stage,
    required this.seed,
    required this.board,
    required this.shotQueue,
    required this.shotBudget,
    required this.witnessMoves,
    required this.params,
  });

  /// Construct initial GameState ready for play
  GameState get initialState => GameState(
        board: board,
        shotQueue: shotQueue,
        shotsRemaining: shotBudget,
      );

  /// Constructs the initial playable GameState for this level
  GameState toGameState() {
    return GameState(
      board: board,
      shotQueue: shotQueue,
      shotsRemaining: shotBudget,
      mode: GameMode.levels,
    );
  }
}

/// Solvability search result from the automated Witness Solver
class WitnessResult {
  final bool isSolvable;
  final List<int> shotQueue;
  final List<FireAction> witnessMoves;
  final int shotBudget;

  const WitnessResult({
    required this.isSolvable,
    this.shotQueue = const [],
    this.witnessMoves = const [],
    this.shotBudget = 0,
  });
}

/// Automated Monte Carlo Witness Solver.
///
/// Runs K seeded playouts targeting tiles containing the active prime.
/// Prioritizes moves that trigger crystal blooms and cascades.
/// Keeps the shortest winning playout to establish the level's shot queue and budget.
class WitnessSolver {
  /// Solves a board by running K randomized heuristic playouts
  static WitnessResult solve({
    required Board initialBoard,
    required DifficultyParams params,
    required int seed,
    int maxPlayouts = 80,
    int maxDepth = 30,
  }) {
    final sm = SplitMix64(seed);
    List<int>? bestShotQueue;
    List<FireAction>? bestMoves;
    final depthLimit = (initialBoard.activeTileCount * 3).clamp(35, 100);

    for (int p = 0; p < maxPlayouts; p++) {
      final playoutRng = Pcg32(sm.nextUint64());
      var currentBoard = initialBoard;
      final playoutShots = <int>[];
      final playoutMoves = <FireAction>[];

      for (int stepIdx = 0; stepIdx < depthLimit; stepIdx++) {
        if (currentBoard.isEmpty) break;

        // Collect all valid (prime, x, y, causesBloom, segmentCount) moves
        final allMoves =
            <(int prime, int x, int y, bool causesBloom, int segCount)>[];

        for (int y = 0; y < currentBoard.height; y++) {
          for (int x = 0; x < currentBoard.width; x++) {
            final tile = currentBoard.get(x, y);
            if (tile != null) {
              for (final p in tile.distinctPrimes) {
                allMoves
                    .add((p, x, y, tile.segmentCount == 2, tile.segmentCount));
              }
            }
          }
        }

        if (allMoves.isEmpty) break;

        // Heuristic: 80% preference for moves causing an immediate crystal bloom
        final bloomMoves = allMoves.where((m) => m.$4).toList();
        final (
          int chosenPrime,
          int targetX,
          int targetY,
          bool isBloom,
          int segCount
        ) pick;

        if (bloomMoves.isNotEmpty && playoutRng.nextDouble() < 0.80) {
          pick = bloomMoves[playoutRng.nextInt(bloomMoves.length)];
        } else {
          // Sort or bias toward tiles with fewer segments to prime them for blooms
          allMoves.sort((a, b) => a.$5.compareTo(b.$5));
          final topSliceCount =
              (allMoves.length / 2).ceil().clamp(1, allMoves.length);
          pick = allMoves[playoutRng.nextInt(topSliceCount)];
        }

        playoutShots.add(pick.$1);
        final act = FireAction(pick.$2, pick.$3);
        playoutMoves.add(act);

        // Execute step in reducer
        final simState = GameState(
          board: currentBoard,
          shotQueue: [pick.$1],
          shotsRemaining: 999,
          mode: GameMode.levels,
        );

        final result = step(simState, act);
        currentBoard = result.nextState.board;
      }

      if (currentBoard.isEmpty) {
        if (bestMoves == null || playoutMoves.length < bestMoves.length) {
          bestMoves = List.unmodifiable(playoutMoves);
          bestShotQueue = List.unmodifiable(playoutShots);
        }
      }
    }

    if (bestMoves != null && bestShotQueue != null) {
      final budget = bestMoves.length + params.shotSlack;
      // Ensure the shot queue has at least as many entries as the budget so
      // the player never runs out of shots while moves remain.
      final extendedQueue = List<int>.from(bestShotQueue);
      while (extendedQueue.length < budget) {
        // Reuse the last shot as filler so the queue never empties early.
        extendedQueue.add(extendedQueue.isNotEmpty ? extendedQueue.last : 0);
      }
      return WitnessResult(
        isSolvable: true,
        shotQueue: extendedQueue,
        witnessMoves: bestMoves,
        shotBudget: budget,
      );
    }

    return const WitnessResult(isSolvable: false);
  }
}

/// High-level builder creating guaranteed solvable levels
class LevelBuilder {
  /// Builds a verified solvable level for stage [stage] using seed [seed]
  static LevelData buildLevel({
    required int stage,
    required int seed,
    int maxAttempts = 20,
  }) {
    // 1. Check for pre-designed zero-text onboarding stages 1..5
    if (stage <= 5) {
      final onboardingState = OnboardingCurricula.getStage(stage);
      if (onboardingState != null) {
        final params = DifficultyParams.forStage(stage);
        return LevelData(
          stage: stage,
          seed: seed,
          board: onboardingState.board,
          shotQueue: onboardingState.shotQueue,
          shotBudget: onboardingState.shotsRemaining,
          witnessMoves: const [],
          params: params,
        );
      }
    }

    // 2. Procedural generation with witness solvability verification
    final params = DifficultyParams.forStage(stage);
    var currentSeed = seed;

    for (int attempt = 0; attempt < maxAttempts; attempt++) {
      final board = LevelGenerator.generateBoard(
        seed: currentSeed,
        params: params,
      );

      final witness = WitnessSolver.solve(
        initialBoard: board,
        params: params,
        seed: currentSeed + 1000,
      );

      if (witness.isSolvable) {
        return LevelData(
          stage: stage,
          seed: currentSeed,
          board: board,
          shotQueue: witness.shotQueue,
          shotBudget: witness.shotBudget,
          witnessMoves: witness.witnessMoves,
          params: params,
        );
      }

      currentSeed++;
    }

    throw StateError(
        'Failed to generate solvable level for stage $stage after $maxAttempts attempts');
  }
}
