import '../model/action.dart';
import '../model/board.dart';
import '../model/event.dart';
import '../model/game_state.dart';
import '../prng/fair_shot_generator.dart';
import '../prng/pcg32.dart';
import '../procedural/level_generator.dart';

/// Pure state machine reducer implementing normative Prime Dominoes resolution
StepResult step(GameState state, GameAction action) {
  if (state.isGameOver || state.isWon) {
    return StepResult(state, const []);
  }

  return switch (action) {
    FireAction(:final x, :final y) => _resolveFire(state, x, y),
    UndoAction() => _resolveUndo(state),
  };
}

StepResult _resolveUndo(GameState state) {
  if (!state.canUndo) {
    return StepResult(state, const []);
  }

  final previous = state.history.last;
  final updatedHistory = state.history.sublist(0, state.history.length - 1);
  final nextState = previous.copyWith(
    undoCount: state.undoCount + 1,
    history: updatedHistory,
  );

  return StepResult(nextState, const [UndoPerformedEvent()]);
}

StepResult _resolveFire(GameState state, int targetX, int targetY) {
  final targetTile = state.board.get(targetX, targetY);

  // Rule 1: Rejection ("Soft Thunk")
  // Tapping an empty cell or a tile lacking the active prime is rejected with zero cost
  if (targetTile == null) {
    return StepResult(state, [
      ActionRejectedEvent(
        targetX: targetX,
        targetY: targetY,
        reason: 'empty_cell',
      ),
    ]);
  }

  if (state.shotQueue.isEmpty) {
    return StepResult(state, [
      ActionRejectedEvent(
        targetX: targetX,
        targetY: targetY,
        reason: 'empty_queue',
      ),
    ]);
  }

  final shotPrime = state.currentShot;
  if (!targetTile.containsPrime(shotPrime)) {
    return StepResult(state, [
      ActionRejectedEvent(
        targetX: targetX,
        targetY: targetY,
        reason: 'non_matching_factor',
      ),
    ]);
  }

  // Valid Hit: Save history for Undo
  final nextHistory = [...state.history, state];
  final nextMoves = [...state.moveHistory, FireAction(targetX, targetY)];

  final events = <GameEvent>[];
  final shotQueue = List<int>.from(state.shotQueue);
  shotQueue.removeAt(0);

  events.add(ShotFiredEvent(
    primeIndex: shotPrime,
    targetX: targetX,
    targetY: targetY,
  ));

  Board currentBoard = state.board;
  int currentScore = state.score;
  int maxWaveReached = 0;

  // Consume matching prime from target tile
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

  // Survivor Bloom: Single remaining segment transforms into Prime Crystal
  if (dividedTile.isCrystal) {
    currentWaveCrystals.add((targetX, targetY, dividedTile.crystalPrimeIndex));
    queuedLocations.add((targetX, targetY));
    events.add(CrystalBloomedEvent(
      x: targetX,
      y: targetY,
      primeIndex: dividedTile.crystalPrimeIndex,
      wave: 1,
    ));
    currentBoard = currentBoard.set(targetX, targetY, dividedTile);
  } else {
    currentBoard = currentBoard.set(targetX, targetY, dividedTile);
  }

  // Resolve Chain Reactions in FIFO Waves with Snapshot Evaluation
  int waveNumber = 1;
  while (currentWaveCrystals.isNotEmpty) {
    maxWaveReached = waveNumber;
    events.add(WaveStartedEvent(waveNumber));
    final nextWaveCrystals = <(int x, int y, int primeIndex)>[];

    // Chord Wave Calculation
    final distinctPrimesInWave =
        currentWaveCrystals.map((c) => c.$3).toSet().toList()..sort();
    double chordMultiplier = 1.0;
    if (distinctPrimesInWave.length == 2) {
      chordMultiplier = 1.5;
    } else if (distinctPrimesInWave.length >= 3) {
      chordMultiplier = 2.0;
    }

    if (chordMultiplier > 1.0) {
      events.add(ChordWaveEvent(
        wave: waveNumber,
        distinctPrimeIndices: distinctPrimesInWave,
        multiplier: chordMultiplier,
      ));
    }

    // Freeze snapshot of the board at the beginning of this wave
    final boardSnapshot = currentBoard;

    // Step A: Pop all crystals scheduled in this wave (leaving holes)
    for (final (cx, cy, crystalPrime) in currentWaveCrystals) {
      currentBoard = currentBoard.set(cx, cy, null);
      final baseScore = 10 * (crystalPrime + 1) * waveNumber;
      final scoreAwarded = (baseScore * chordMultiplier).round();
      currentScore += scoreAwarded;

      events.add(CrystalPoppedEvent(
        x: cx,
        y: cy,
        primeIndex: crystalPrime,
        wave: waveNumber,
        scoreAwarded: scoreAwarded,
      ));
    }

    // Step B: Radiate crystal factors to neighbors (checked against boardSnapshot)
    for (final (cx, cy, crystalPrime) in currentWaveCrystals) {
      for (final (nx, ny) in boardSnapshot.neighbors(cx, cy)) {
        final snapshotNeighbor = boardSnapshot.get(nx, ny);
        if (snapshotNeighbor != null &&
            snapshotNeighbor.containsPrime(crystalPrime)) {
          final liveNeighbor = currentBoard.get(nx, ny);
          if (liveNeighbor != null &&
              liveNeighbor.containsPrime(crystalPrime)) {
            final neighborDivided = liveNeighbor.removePrime(crystalPrime);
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
              events.add(CrystalBloomedEvent(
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
    }

    events.add(WaveEndedEvent(waveNumber));
    currentWaveCrystals = nextWaveCrystals;
    waveNumber++;
  }

  // Counters & Endless Overdrive
  final nextShotsRemaining = state.shotsRemaining - 1;
  final nextMaxChain =
      state.maxChain > maxWaveReached ? state.maxChain : maxWaveReached;

  int nextShotsUntilRow = state.shotsUntilRow;
  bool isWon = false;
  bool isGameOver = false;

  if (state.mode == GameMode.endless) {
    if (maxWaveReached >= 3) {
      // Overdrive: cascades of 3+ waves freeze pressure countdown!
      events.add(OverdriveTriggeredEvent(maxWaveReached));
    } else {
      nextShotsUntilRow = state.shotsUntilRow - 1;
    }

    if (currentBoard.isEmpty) {
      final endlessWave = (currentScore ~/ 800) + 1;
      final waveBonus = 500 * endlessWave;
      currentScore += waveBonus;
      events.add(BoardClearedEvent(waveBonus));
      final spawnedBoard = LevelGenerator.spawnEndlessWave(
        width: currentBoard.width,
        height: currentBoard.height,
        waveNumber: endlessWave,
        rng: Pcg32(currentScore + nextShotsRemaining * 31 + endlessWave * 7919),
      );
      currentBoard = spawnedBoard;
      nextShotsUntilRow = state.rowInterval;
      events.add(const RowSpawnedEvent());
    } else if (nextShotsUntilRow <= 0) {
      final (shiftedBoard, crossed) = LevelGenerator.shiftAndSpawnRow(
        board: currentBoard,
        activeKey: const [0, 1, 2, 3],
        rng: Pcg32(currentScore + nextShotsRemaining),
      );
      if (crossed) {
        isGameOver = true;
        events.add(const GameOverEvent('A tile crossed the bottom threshold'));
      } else {
        currentBoard = shiftedBoard;
        nextShotsUntilRow = state.rowInterval;
        events.add(const RowSpawnedEvent());
      }
    }

    // In Endless Mode: Maintain an endless, fair 5-shot queue dynamically
    // Cleanse orphaned shots that no longer exist on the board so player never dead-ends
    final activePrimes = currentBoard.activePrimesOnBoard;
    if (activePrimes.isNotEmpty) {
      shotQueue.removeWhere((prime) => !activePrimes.contains(prime));
    }

    while (shotQueue.length < 5) {
      final shotRng = Pcg32((currentScore ^ (nextShotsRemaining + 1)) +
          shotQueue.length * 7919 +
          101);
      shotQueue.add(FairShotGenerator.nextShot(
        board: currentBoard,
        activeKey: const [0, 1, 2, 3],
        rng: shotRng,
      ));
    }
  } else {
    if (currentBoard.isEmpty) {
      isWon = true;
      events.add(WinEvent(currentScore));
    } else if (nextShotsRemaining <= 0) {
      isGameOver = true;
      events.add(const GameOverEvent('Shot budget exhausted'));
    }
  }

  final nextState = state.copyWith(
    board: currentBoard,
    shotQueue: shotQueue,
    score: currentScore,
    shotsRemaining: nextShotsRemaining,
    shotsUntilRow: nextShotsUntilRow,
    maxChain: nextMaxChain,
    isWon: isWon,
    isGameOver: isGameOver,
    moveHistory: nextMoves,
    history: nextHistory,
  );

  return StepResult(nextState, events);
}
