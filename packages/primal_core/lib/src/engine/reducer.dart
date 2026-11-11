import '../model/action.dart';
import '../model/board.dart';
import '../model/event.dart';
import '../model/game_state.dart';

/// Pure state machine reducer implementing normative game resolution
StepResult step(GameState state, GameAction action) {
  if (state.isGameOver || state.isWon) {
    return StepResult(state, const []);
  }

  return switch (action) {
    FireAction(:final x, :final y) => _resolveFire(state, x, y),
  };
}

StepResult _resolveFire(GameState state, int targetX, int targetY) {
  final targetTile = state.board.get(targetX, targetY);
  if (targetTile == null || state.shotQueue.isEmpty) {
    // Action rejected on empty cell or empty shot queue
    return StepResult(state, const []);
  }

  final events = <GameEvent>[];
  final shotQueue = List<int>.from(state.shotQueue);
  final shotPrime = shotQueue.removeAt(0);

  events.add(ShotFiredEvent(
    primeIndex: shotPrime,
    targetX: targetX,
    targetY: targetY,
  ));

  Board currentBoard = state.board;
  int currentScore = state.score;
  int maxWaveReached = 0;

  if (targetTile.containsPrime(shotPrime)) {
    // HIT: Divide target tile
    final dividedTile = targetTile.removePrime(shotPrime);
    events.add(TileDividedEvent(
      x: targetX,
      y: targetY,
      removedPrimeIndex: shotPrime,
      remainingSegments: dividedTile.segmentCount,
      wave: 0,
    ));

    // FIFO Wave queues
    List<(int x, int y, int primeIndex)> currentWaveCrystals = [];
    final queuedLocations = <(int, int)>{};

    if (dividedTile.isCrystal) {
      currentWaveCrystals
          .add((targetX, targetY, dividedTile.crystalPrimeIndex));
      queuedLocations.add((targetX, targetY));
      events.add(CrystalFormedEvent(
        x: targetX,
        y: targetY,
        primeIndex: dividedTile.crystalPrimeIndex,
        wave: 1,
      ));
      // Replace with crystal tile temporarily on board
      currentBoard = currentBoard.set(targetX, targetY, dividedTile);
    } else {
      currentBoard = currentBoard.set(targetX, targetY, dividedTile);
    }

    // Resolve Chain Reactions in FIFO Waves
    int waveNumber = 1;
    while (currentWaveCrystals.isNotEmpty) {
      maxWaveReached = waveNumber;
      final nextWaveCrystals = <(int x, int y, int primeIndex)>[];

      for (final (cx, cy, crystalPrime) in currentWaveCrystals) {
        // Pop the crystal and remove from board
        currentBoard = currentBoard.set(cx, cy, null);
        final scoreAwarded = 10 * (crystalPrime + 1) * waveNumber;
        currentScore += scoreAwarded;

        events.add(CrystalPoppedEvent(
          x: cx,
          y: cy,
          primeIndex: crystalPrime,
          wave: waveNumber,
          scoreAwarded: scoreAwarded,
        ));

        // Evaluate 4-connected neighbors in cardinal order (N, E, S, W)
        for (final (nx, ny) in currentBoard.neighbors(cx, cy)) {
          final neighborTile = currentBoard.get(nx, ny);
          if (neighborTile != null &&
              neighborTile.containsPrime(crystalPrime)) {
            final neighborDivided = neighborTile.removePrime(crystalPrime);
            events.add(TileDividedEvent(
              x: nx,
              y: ny,
              removedPrimeIndex: crystalPrime,
              remainingSegments: neighborDivided.segmentCount,
              wave: waveNumber,
            ));

            if (neighborDivided.isCrystal &&
                !queuedLocations.contains((nx, ny))) {
              queuedLocations.add((nx, ny));
              nextWaveCrystals.add((nx, ny, neighborDivided.crystalPrimeIndex));
              events.add(CrystalFormedEvent(
                x: nx,
                y: ny,
                primeIndex: neighborDivided.crystalPrimeIndex,
                wave: waveNumber + 1,
              ));
              currentBoard = currentBoard.set(nx, ny, neighborDivided);
            } else {
              currentBoard = currentBoard.set(nx, ny, neighborDivided);
            }
          }
        }
      }

      currentWaveCrystals = nextWaveCrystals;
      waveNumber++;
    }
  } else {
    // MISS: Shot wasted
    events.add(ShotMissedEvent(
      primeIndex: shotPrime,
      targetX: targetX,
      targetY: targetY,
    ));
  }

  // Update counters
  final nextShotsRemaining = state.shotsRemaining - 1;
  final nextMaxChain =
      state.maxChain > maxWaveReached ? state.maxChain : maxWaveReached;

  bool isWon = false;
  bool isGameOver = false;

  if (currentBoard.isEmpty) {
    isWon = true;
    events.add(WinEvent(currentScore));
  } else if (state.mode == GameMode.levels && nextShotsRemaining <= 0) {
    isGameOver = true;
    events.add(const GameOverEvent('Shot budget exhausted'));
  }

  final nextState = state.copyWith(
    board: currentBoard,
    shotQueue: shotQueue,
    score: currentScore,
    shotsRemaining: nextShotsRemaining,
    maxChain: nextMaxChain,
    isWon: isWon,
    isGameOver: isGameOver,
  );

  return StepResult(nextState, events);
}
