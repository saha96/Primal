import '../model/action.dart';
import '../model/board.dart';
import '../model/event.dart';
import '../model/game_state.dart';
import '../model/prime_pool.dart';
import '../model/weekly_challenge.dart';
import '../prng/fair_shot_generator.dart';
import '../prng/pcg32.dart';
import '../procedural/endless_engine.dart';
import '../procedural/level_generator.dart';

/// Pure state machine reducer implementing normative Prime Dominoes resolution
StepResult step(GameState state, GameAction action) {
  if (state.isGameOver || state.isWon) {
    return StepResult(state, const []);
  }

  return switch (action) {
    FireAction(:final x, :final y) => _resolveFire(state, x, y),
    UndoAction() => _resolveUndo(state),
    HoldAction() => _resolveHold(state),
    HammerAction(:final x, :final y) => _resolveHammer(state, x, y),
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

StepResult _resolveHold(GameState state) {
  if (state.shotQueue.isEmpty) {
    return StepResult(state, const []);
  }

  final currentActive = state.currentShot;
  final queue = List<int>.from(state.shotQueue);

  if (state.heldShot == null) {
    queue.removeAt(0);
    if (queue.isEmpty) {
      final shotRng = Pcg32(state.stateHash + 77);
      queue.add(FairShotGenerator.nextShot(
        board: state.board,
        activeKey: const [0, 1, 2, 3],
        rng: shotRng,
      ));
    }
    final nextState = state.copyWith(
      heldShot: currentActive,
      shotQueue: queue,
    );
    return StepResult(nextState, [
      ShotHeldEvent(
        activePrime: nextState.currentShot,
        previousHeldPrime: null,
      ),
    ]);
  } else {
    final prevHeld = state.heldShot!;
    queue[0] = prevHeld;
    final nextState = state.copyWith(
      heldShot: currentActive,
      shotQueue: queue,
    );
    return StepResult(nextState, [
      ShotHeldEvent(
        activePrime: prevHeld,
        previousHeldPrime: currentActive,
      ),
    ]);
  }
}

StepResult _resolveHammer(GameState state, int targetX, int targetY) {
  final targetTile = state.board.get(targetX, targetY);
  if (targetTile == null) {
    return StepResult(state, [
      ActionRejectedEvent(
        targetX: targetX,
        targetY: targetY,
        reason: 'empty_cell',
      ),
    ]);
  }

  if (state.hammerCount <= 0) {
    return StepResult(state, [
      ActionRejectedEvent(
        targetX: targetX,
        targetY: targetY,
        reason: 'no_hammers_remaining',
      ),
    ]);
  }

  final nextBoard = state.board.set(targetX, targetY, null);
  final isWon = nextBoard.isEmpty;
  final nextScore = state.score + 50;

  final nextState = state.copyWith(
    board: nextBoard,
    score: nextScore,
    hammerCount: (state.hammerCount - 1).clamp(0, 999),
    isWon: isWon,
    history: [...state.history, state],
    moveHistory: [...state.moveHistory, HammerAction(targetX, targetY)],
  );

  return StepResult(nextState, [
    HammerUsedEvent(targetX: targetX, targetY: targetY),
    if (isWon) WinEvent(nextScore),
  ]);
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

  // Ice Shield Rule: An ice layer absorbs the hit and cracks first.
  // Routes through common end-of-turn processing (row pressure, queue refill,
  // win/loss checks) so it doesn't bypass mode-specific counters.
  if (targetTile.isFrozen) {
    final crackedTile = targetTile.crackIce();
    final updatedBoard = state.board.set(targetX, targetY, crackedTile);
    final shotQueue = List<int>.from(state.shotQueue)..removeAt(0);
    final nextHistory = [...state.history, state];
    final nextMoves = [...state.moveHistory, FireAction(targetX, targetY)];
    final nextShotsRemaining = state.shotsRemaining - 1;

    return _applyCommonTurnProcessing(
      state,
      updatedBoard,
      shotQueue,
      nextShotsRemaining,
      nextHistory,
      nextMoves,
      [
        ShotFiredEvent(
            primeIndex: shotPrime, targetX: targetX, targetY: targetY),
        IceCrackedEvent(
          x: targetX,
          y: targetY,
          remainingLayers: crackedTile.iceLayers,
        ),
      ],
    );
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

  // Determine actual removed prime index (wildcard takes the first factor)
  final removedPrime = PrimePool.isWildcard(shotPrime)
      ? targetTile.primeIndices.first
      : shotPrime;

  // Consume matching prime from target tile
  final dividedTile = targetTile.removePrime(shotPrime);
  events.add(TileDividedEvent(
    x: targetX,
    y: targetY,
    removedPrimeIndex: removedPrime,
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
      final feverMultiplier = state.isFeverActive ? 2.0 : 1.0;
      final scoreAwarded =
          (baseScore * chordMultiplier * feverMultiplier).round();
      currentScore += scoreAwarded;

      events.add(CrystalPoppedEvent(
        x: cx,
        y: cy,
        primeIndex: crystalPrime,
        wave: waveNumber,
        scoreAwarded: scoreAwarded,
      ));

      // Prime 7 Rush mutation: 7-bursts vaporize their entire horizontal row!
      if (state.activeMutation == WeeklyMutation.prime7Rush &&
          crystalPrime == 3) {
        for (int rx = 0; rx < currentBoard.width; rx++) {
          if (rx != cx && currentBoard.get(rx, cy) != null) {
            currentBoard = currentBoard.set(rx, cy, null);
            currentScore += 25;
            events.add(CrystalPoppedEvent(
              x: rx,
              y: cy,
              primeIndex: 3,
              wave: waveNumber,
              scoreAwarded: 25,
            ));
          }
        }
      }
    }

    // Step B: Radiate crystal factors to neighbors (checked against boardSnapshot)
    for (final (cx, cy, crystalPrime) in currentWaveCrystals) {
      for (final (nx, ny) in boardSnapshot.neighbors(cx, cy)) {
        final snapshotNeighbor = boardSnapshot.get(nx, ny);
        if (snapshotNeighbor == null) continue;

        // Inert Stone Blockers are shattered by adjacent crystal shockwaves!
        if (snapshotNeighbor.isStoneBlocker) {
          currentBoard = currentBoard.set(nx, ny, null);
          events
              .add(StoneBlockerDestroyedEvent(x: nx, y: ny, wave: waveNumber));
          currentScore += 30;
          continue;
        }

        // Frozen ice shield absorbs the shockwave and cracks
        if (snapshotNeighbor.isFrozen) {
          if (snapshotNeighbor.containsPrime(crystalPrime)) {
            final liveNeighbor = currentBoard.get(nx, ny);
            if (liveNeighbor != null && liveNeighbor.isFrozen) {
              final cracked = liveNeighbor.crackIce();
              currentBoard = currentBoard.set(nx, ny, cracked);
              events.add(IceCrackedEvent(
                x: nx,
                y: ny,
                remainingLayers: cracked.iceLayers,
              ));
            }
          }
          continue;
        }

        if (snapshotNeighbor.containsPrime(crystalPrime)) {
          final liveNeighbor = currentBoard.get(nx, ny);
          if (liveNeighbor != null &&
              liveNeighbor.containsPrime(crystalPrime)) {
            var neighborDivided = liveNeighbor.removePrime(crystalPrime);
            if (state.activeMutation == WeeklyMutation.echoChamber &&
                neighborDivided.containsPrime(crystalPrime)) {
              neighborDivided = neighborDivided.removePrime(crystalPrime);
            }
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
              currentBoard = currentBoard.set(
                nx,
                ny,
                neighborDivided.segmentCount == 0 ? null : neighborDivided,
              );
            }
          }
        }
      }
    }

    events.add(WaveEndedEvent(waveNumber));
    currentWaveCrystals = nextWaveCrystals;
    waveNumber++;
  }

  // Fever Overdrive Logic (non-fever-active charging handled by common processor)
  double nextFeverMeter = state.feverMeter;
  bool nextIsFeverActive = state.isFeverActive;
  int nextFeverRemainingMoves = state.feverRemainingMoves;

  if (state.isFeverActive) {
    nextFeverRemainingMoves = state.feverRemainingMoves - 1;
    if (nextFeverRemainingMoves <= 0) {
      nextIsFeverActive = false;
      nextFeverMeter = 0.0;
      events.add(const FeverExpiredEvent());
    } else {
      nextFeverMeter = (nextFeverRemainingMoves / 5.0).clamp(0.0, 1.0);
    }
  }

  final nextShotsRemaining = state.shotsRemaining - 1;
  final nextMaxChain =
      state.maxChain > maxWaveReached ? state.maxChain : maxWaveReached;

  return _applyCommonTurnProcessing(
    state,
    currentBoard,
    shotQueue,
    nextShotsRemaining,
    nextHistory,
    nextMoves,
    events,
    nextFeverMeter: nextFeverMeter,
    nextIsFeverActive: nextIsFeverActive,
    nextFeverRemainingMoves: nextFeverRemainingMoves,
    maxChain: nextMaxChain,
    score: currentScore,
  );
}

/// Common end-of-turn processing shared by normal fire hits and ice cracks.
///
/// Ensures every successful shot advances mode-specific counters (row pressure,
/// queue refill, endless wave spawn) and win/loss checks consistently, so ice
/// hits no longer bypass endless/weekly turn processing.
StepResult _applyCommonTurnProcessing(
  GameState state,
  Board currentBoard,
  List<int> shotQueue,
  int nextShotsRemaining,
  List<GameState> nextHistory,
  List<GameAction> nextMoves,
  List<GameEvent> events, {
  double? nextFeverMeter,
  bool? nextIsFeverActive,
  int? nextFeverRemainingMoves,
  int? maxChain,
  int? score,
}) {
  var currentScore = score ?? state.score;
  nextFeverMeter ??= state.feverMeter;
  nextIsFeverActive ??= state.isFeverActive;
  nextFeverRemainingMoves ??= state.feverRemainingMoves;
  final effectiveMaxChain = maxChain ?? 0;

  // Fever charging from cascade waves
  final waveMax = _maxWaveFromEvents(events);
  if (waveMax > 0) {
    final chargeRate =
        state.activeMutation == WeeklyMutation.overdriveFrenzy ? 0.30 : 0.15;
    final chargeGain = chargeRate * waveMax;
    nextFeverMeter = (nextFeverMeter + chargeGain).clamp(0.0, 1.0);
    if (nextFeverMeter >= 1.0) {
      nextIsFeverActive = true;
      final moves =
          state.activeMutation == WeeklyMutation.overdriveFrenzy ? 8 : 5;
      nextFeverRemainingMoves = moves;
      nextFeverMeter = 1.0;
      events.add(FeverActivatedEvent(durationMoves: moves));
    } else {
      events.add(FeverChargedEvent(nextFeverMeter));
    }
  }

  // Counters & Endless Overdrive
  final nextMaxChain =
      effectiveMaxChain > waveMax ? effectiveMaxChain : waveMax;

  int nextShotsUntilRow = state.shotsUntilRow;
  bool isWon = false;
  bool isGameOver = false;

  if (state.mode == GameMode.endless && state.rowInterval == 0) {
    // === CONTINUUM: GRAVITY CASCADE & DYNAMIC AMMO PRESSURE ===
    final poppedCount = events.whereType<CrystalPoppedEvent>().length;

    // 1. Column Gravity & Top Refill when any tiles pop
    if (poppedCount > 0) {
      final (gravityBoard, refilled) =
          EndlessEngine.applyGravityAndRefillFromTop(
        board: currentBoard,
        shotQueue: shotQueue,
        score: currentScore,
        movesPlayed: state.history.length,
        rng: Pcg32(currentScore +
            (nextShotsRemaining * 31) +
            (state.history.length * 101)),
        mutation: state.activeMutation,
      );
      currentBoard = gravityBoard;
      if (refilled.isNotEmpty) {
        events.add(const RowSpawnedEvent());
      }
    }

    // 2. Dynamic Ammo Replenishment
    nextShotsRemaining = EndlessEngine.calculateEndlessShotReplenishment(
      currentShots: state.shotsRemaining,
      waveMax: waveMax,
      poppedTileCount: poppedCount,
      isFeverActive: nextIsFeverActive,
    );

    // 3. Defeat Condition: Ammo Depleted or Board Deadlocked
    if (nextShotsRemaining <= 0) {
      isGameOver = true;
      events.add(const GameOverEvent('Ammo exhausted'));
    } else if (EndlessEngine.isBoardDeadlocked(
        board: currentBoard, shotQueue: shotQueue)) {
      isGameOver = true;
      events.add(const GameOverEvent('No valid prime factor moves available'));
    }

    // 4. Refill shot queue using Demand-Weighted Bag
    final refillRng = Pcg32((currentScore ^ (nextShotsRemaining + 1)) +
        shotQueue.length * 7919 +
        101);
    final refilled = EndlessEngine.refillQueue(
      currentQueue: shotQueue,
      board: currentBoard,
      activeKey: const [0, 1, 2, 3],
      rng: refillRng,
      mutation: state.activeMutation,
      targetQueueLength: 5,
    );
    shotQueue
      ..clear()
      ..addAll(refilled);
  } else if (state.mode == GameMode.endless || state.mode == GameMode.weekly) {
    // ── Continuum Descending Lattice Engine ──
    // Player shoots upward to destroy tiles before they cross the bottom boundary.
    // Cascades buy crucial breathing room by freezing descent!
    if (waveMax >= 3) {
      // Overdrive: Deep cascade freezes conveyor countdown
      events.add(OverdriveTriggeredEvent(waveMax));
      nextShotsUntilRow = state.shotsUntilRow;
    } else if (waveMax >= 2) {
      // Tactical combo pushback: 2-wave cascade freezes descent countdown
      nextShotsUntilRow = state.shotsUntilRow;
    } else {
      nextShotsUntilRow = state.shotsUntilRow - 1;
    }

    // In Endless mode, player has infinite ammo supply; defeat is strictly spatial
    if (state.mode == GameMode.endless) {
      nextShotsRemaining = 99;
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
      // Step-by-step conveyor advance: All rows shift down, new synergistic row enters top
      final (shiftedBoard, crossed) = EndlessEngine.shiftAndSpawnSynergisticRow(
        board: currentBoard,
        activeKey: const [0, 1, 2, 3],
        shotQueue: shotQueue,
        rng: Pcg32(currentScore + nextShotsRemaining * 17 + 907),
        mutation: state.activeMutation,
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

    // Endless 2.0: Refill shot queue using Demand-Weighted Bag
    final refillRng = Pcg32((currentScore ^ (nextShotsRemaining + 1)) +
        shotQueue.length * 7919 +
        101);
    final refilled = EndlessEngine.refillQueue(
      currentQueue: shotQueue,
      board: currentBoard,
      activeKey: const [0, 1, 2, 3],
      rng: refillRng,
      mutation: state.activeMutation,
      targetQueueLength: 5,
    );
    shotQueue
      ..clear()
      ..addAll(refilled);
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
    feverMeter: nextFeverMeter,
    isFeverActive: nextIsFeverActive,
    feverRemainingMoves: nextFeverRemainingMoves,
    isWon: isWon,
    isGameOver: isGameOver,
    moveHistory: nextMoves,
    history: nextHistory,
  );

  return StepResult(nextState, events);
}

int _maxWaveFromEvents(List<GameEvent> events) {
  final pops = events.whereType<CrystalPoppedEvent>().toList();
  if (pops.isEmpty) return 0;
  return pops.map((e) => e.wave).reduce((a, b) => a > b ? a : b);
}
