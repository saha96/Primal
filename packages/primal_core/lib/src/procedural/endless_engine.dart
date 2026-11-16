import '../model/board.dart';
import '../model/prime_pool.dart';
import '../model/tile.dart';
import '../model/weekly_challenge.dart';
import '../prng/pcg32.dart';

/// Endless 2.0 Fair-Row & Demand-Weighted Bag Engine
///
/// Implements:
/// 1. Demand-Weighted Bag: Guarantees prime factor availability matching board needs.
/// 2. Horizontal & Vertical Synergy: Incoming rows share factors with neighbors.
/// 3. Bounded Shot-Availability Check: Verifies at least one queued shot can hit
///    any tile on the candidate row, with up to 12 rerolls to prevent stalls.
///    Note: This is a shot-availability check, not a full multi-move simulation.
class EndlessEngine {
  /// Generates the next shot using a Demand-Weighted Bag.
  ///
  /// Primes present on the board receive weights proportional to their frequency.
  /// If the board has high density (>= 10 tiles), there is a 5% chance of a Prism Wildcard.
  static int nextDemandWeightedShot({
    required Board board,
    required List<int> activeKey,
    required Pcg32 rng,
    WeeklyMutation? mutation,
  }) {
    final activePrimes = board.activePrimesOnBoard;

    // High-density bonus: Prism Wildcard chance
    if (board.tileCount >= 10 && rng.nextDouble() < 0.05) {
      return PrimePool.prismWildcardIndex;
    }

    if (activePrimes.isEmpty) {
      final idx = rng.nextInt(activeKey.length);
      return activeKey[idx];
    }

    final freqs = board.primeFrequencies;
    final weightedPool = <int>[];

    // Every prime on the board gets at least 1 ticket + frequency weight
    for (final prime in activePrimes) {
      final count = freqs[prime] ?? 1;
      final mult =
          (mutation == WeeklyMutation.prime7Rush && prime == 3) ? 3 : 1;
      final weight = (1 + count) * mult;
      for (int i = 0; i < weight; i++) {
        weightedPool.add(prime);
      }
    }

    if (weightedPool.isNotEmpty) {
      final pick = rng.nextInt(weightedPool.length);
      return weightedPool[pick];
    }

    final fallbackIdx = rng.nextInt(activeKey.length);
    return activeKey[fallbackIdx];
  }

  /// Refills the Endless shot queue up to [targetQueueLength] (default 5)
  /// using Demand-Weighted Bag sampling.
  static List<int> refillQueue({
    required List<int> currentQueue,
    required Board board,
    required List<int> activeKey,
    required Pcg32 rng,
    WeeklyMutation? mutation,
    int targetQueueLength = 5,
  }) {
    final queue = List<int>.from(currentQueue);
    final activePrimes = board.activePrimesOnBoard;

    // Remove invalid non-wildcard primes that no longer exist on board
    if (activePrimes.isNotEmpty) {
      queue.removeWhere((prime) =>
          !PrimePool.isWildcard(prime) && !activePrimes.contains(prime));
    }

    while (queue.length < targetQueueLength) {
      queue.add(nextDemandWeightedShot(
        board: board,
        activeKey: activeKey,
        rng: rng,
        mutation: mutation,
      ));
    }

    return queue;
  }

  /// Shifts rows down by 1 and spawns a new top row using Horizontal & Vertical Synergy,
  /// verified by a bounded shot-availability check (rerolls up to 12 times to prevent stalls).
  /// This checks that at least one queued shot can hit a tile on the candidate row;
  /// it does not simulate multiple moves or guarantee full board solvability.
  static (Board board, bool crossedBottom) shiftAndSpawnSynergisticRow({
    required Board board,
    required List<int> activeKey,
    required List<int> shotQueue,
    required Pcg32 rng,
    WeeklyMutation? mutation,
    int maxRerolls = 12,
  }) {
    // 1. Check if any tile exists in the bottom row (y == height - 1)
    for (int x = 0; x < board.width; x++) {
      if (board.get(x, board.height - 1) != null) {
        return (board, true);
      }
    }

    // 2. Shift all rows down by 1
    var shifted = Board(width: board.width, height: board.height);
    for (int y = board.height - 2; y >= 0; y--) {
      for (int x = 0; x < board.width; x++) {
        final t = board.get(x, y);
        if (t != null) {
          shifted = shifted.set(x, y + 1, t);
        }
      }
    }

    // 3. Generate candidate top rows with synergy and test with bounded lookahead
    Board bestBoard = shifted;
    bool foundPlayable = false;

    for (int attempt = 0; attempt < maxRerolls; attempt++) {
      var candidate = shifted;
      final tileCountInRow = rng.nextIntInRange(2, board.width - 1);
      final cols = List.generate(board.width, (i) => i);

      // Knuth shuffle
      for (int i = cols.length - 1; i > 0; i--) {
        final j = rng.nextInt(i + 1);
        final temp = cols[i];
        cols[i] = cols[j];
        cols[j] = temp;
      }

      for (int i = 0; i < tileCountInRow; i++) {
        final x = cols[i];
        final segCount = rng.nextIntInRange(2, 3);
        final factors = <int>[];

        // Vertical Synergy (60%): Borrow prime from tile directly below at (x, 1)
        final below = candidate.get(x, 1);
        if (below != null &&
            below.primeIndices.isNotEmpty &&
            rng.nextDouble() < 0.60) {
          factors
              .add(below.primeIndices[rng.nextInt(below.primeIndices.length)]);
        }

        // Horizontal Synergy (50%): Borrow prime from neighbor to the left at (x - 1, 0)
        if (x > 0) {
          final left = candidate.get(x - 1, 0);
          if (left != null &&
              left.primeIndices.isNotEmpty &&
              rng.nextDouble() < 0.50) {
            factors
                .add(left.primeIndices[rng.nextInt(left.primeIndices.length)]);
          }
        }

        // Fill remaining segments from active key
        while (factors.length < segCount) {
          factors.add(activeKey[rng.nextInt(activeKey.length)]);
        }

        final isFrozen =
            mutation == WeeklyMutation.glacialFrost && rng.nextDouble() < 0.30;
        candidate =
            candidate.set(x, 0, Tile(factors, iceLayers: isFrozen ? 1 : 0));
      }

      // Check if at least one visible shot in the shotQueue can hit any tile on the candidate board
      final activeShots = shotQueue.take(3);
      final isPlayable = activeShots.any((shot) =>
          PrimePool.isWildcard(shot) ||
          candidate.activeTiles.any((t) => t.containsPrime(shot)));

      if (isPlayable) {
        bestBoard = candidate;
        foundPlayable = true;
        break;
      } else {
        bestBoard = candidate;
      }
    }

    // Fallback: If no playable row was found after max attempts, force-add a match
    if (!foundPlayable && shotQueue.isNotEmpty) {
      final forcedPrime = shotQueue.first;
      if (!PrimePool.isWildcard(forcedPrime)) {
        bestBoard = bestBoard.set(
          0,
          0,
          Tile([forcedPrime, activeKey.first]),
        );
      }
    }

    return (bestBoard, false);
  }

  /// Generates a starting board for Continuum (Endless) Mode with synergistic
  /// horizontal and vertical factor relationships in the top rows, leaving
  /// lower rows open as a defensive buffer against the descending conveyor.
  static Board generateFullBoard({
    required int seed,
    int width = 6,
    int height = 8,
    int wave = 1,
    int? startingRows,
    WeeklyMutation? mutation,
  }) {
    final rng = Pcg32(seed);
    var board = Board(width: width, height: height);

    // Active key scales with wave depth
    final activeKey = wave <= 2
        ? const [0, 1, 2] // 2, 3, 5
        : (wave <= 5
            ? const [0, 1, 2, 3] // 2, 3, 5, 7
            : const [0, 1, 2, 3, 4]); // 2, 3, 5, 7, 11

    final maxSegments = wave >= 4 ? 3 : 2;
    final populatedRows = (startingRows ?? height).clamp(2, height);

    for (int y = 0; y < populatedRows; y++) {
      for (int x = 0; x < width; x++) {
        final segCount = rng.nextIntInRange(2, maxSegments);
        final factors = <int>[];

        // Vertical synergy (from tile above if already placed)
        if (y > 0) {
          final above = board.get(x, y - 1);
          if (above != null &&
              above.primeIndices.isNotEmpty &&
              rng.nextDouble() < 0.60) {
            factors.add(
                above.primeIndices[rng.nextInt(above.primeIndices.length)]);
          }
        }

        // Horizontal synergy (from tile to the left if already placed)
        if (x > 0) {
          final left = board.get(x - 1, y);
          if (left != null &&
              left.primeIndices.isNotEmpty &&
              rng.nextDouble() < 0.50) {
            factors
                .add(left.primeIndices[rng.nextInt(left.primeIndices.length)]);
          }
        }

        while (factors.length < segCount) {
          factors.add(activeKey[rng.nextInt(activeKey.length)]);
        }

        final isFrozen =
            mutation == WeeklyMutation.glacialFrost && rng.nextDouble() < 0.25;

        board = board.set(
          x,
          y,
          Tile(factors, iceLayers: isFrozen ? 1 : 0),
        );
      }
    }

    return board;
  }

  /// Applies gravity to all columns (dropping surviving tiles down) and refills
  /// empty spaces at the top with synergistic incoming tiles.
  ///
  /// Difficulty scales dynamically with [movesPlayed] and [score].
  static (Board board, List<(int, int)> refilledCells)
      applyGravityAndRefillFromTop({
    required Board board,
    required List<int> shotQueue,
    required int score,
    required int movesPlayed,
    required Pcg32 rng,
    WeeklyMutation? mutation,
  }) {
    var updatedBoard = Board(width: board.width, height: board.height);
    final refilledCells = <(int, int)>[];

    // Dynamic wave difficulty
    final wave = 1 + (movesPlayed ~/ 12) + (score ~/ 1500);
    final activeKey = wave <= 2
        ? const [0, 1, 2]
        : (wave <= 5 ? const [0, 1, 2, 3] : const [0, 1, 2, 3, 4]);

    final maxSegments = wave >= 5 ? 3 : 2;

    for (int x = 0; x < board.width; x++) {
      // 1. Gather surviving tiles in column x from bottom to top
      final surviving = <Tile>[];
      for (int y = board.height - 1; y >= 0; y--) {
        final t = board.get(x, y);
        if (t != null && (t.primeIndices.isNotEmpty || t.isStoneBlocker)) {
          surviving.add(t);
        }
      }

      // 2. Place surviving tiles at the bottom of column x
      int placeY = board.height - 1;
      for (final tile in surviving) {
        updatedBoard = updatedBoard.set(x, placeY, tile);
        placeY--;
      }

      // 3. Refill the remaining empty top cells (from placeY down to 0)
      for (int y = placeY; y >= 0; y--) {
        refilledCells.add((x, y));
        final segCount = rng.nextIntInRange(2, maxSegments);
        final factors = <int>[];

        // Vertical synergy with tile directly below
        if (y + 1 < board.height) {
          final below = updatedBoard.get(x, y + 1);
          if (below != null &&
              below.primeIndices.isNotEmpty &&
              rng.nextDouble() < 0.65) {
            factors.add(
                below.primeIndices[rng.nextInt(below.primeIndices.length)]);
          }
        }

        // Horizontal synergy with neighbor column to the left
        if (x > 0) {
          final left = updatedBoard.get(x - 1, y);
          if (left != null &&
              left.primeIndices.isNotEmpty &&
              rng.nextDouble() < 0.45) {
            factors
                .add(left.primeIndices[rng.nextInt(left.primeIndices.length)]);
          }
        }

        while (factors.length < segCount) {
          factors.add(activeKey[rng.nextInt(activeKey.length)]);
        }

        // Higher waves can spawn ice shield on 15% of new tiles
        final hasIce = (wave >= 3 && rng.nextDouble() < 0.15) ||
            (mutation == WeeklyMutation.glacialFrost &&
                rng.nextDouble() < 0.30);

        updatedBoard = updatedBoard.set(
          x,
          y,
          Tile(factors, iceLayers: hasIce ? 1 : 0),
        );
      }
    }

    // Guarantee: Ensure at least one prime in the active shotQueue matches an active tile
    if (shotQueue.isNotEmpty &&
        !shotQueue.take(3).any(PrimePool.isWildcard) &&
        !updatedBoard.activeTiles.any(
            (t) => shotQueue.take(3).any((shot) => t.containsPrime(shot)))) {
      final forcedPrime = shotQueue.first;
      // Inject prime into top-left or first refilled cell
      final targetCell =
          refilledCells.isNotEmpty ? refilledCells.first : (0, 0);
      updatedBoard = updatedBoard.set(
        targetCell.$1,
        targetCell.$2,
        Tile([forcedPrime, activeKey.first]),
      );
    }

    return (updatedBoard, refilledCells);
  }

  /// Calculates dynamic Continuum ammo replenishment.
  /// Skilled players chaining combos gain net positive ammo, sustaining indefinite play.
  /// Careless moves deplete ammo towards zero (defeat).
  static int calculateEndlessShotReplenishment({
    required int currentShots,
    required int waveMax,
    required int poppedTileCount,
    required bool isFeverActive,
  }) {
    // Base cost: 1 shot used
    var shots = currentShots - 1;

    // Popping at least 1 tile refunds the shot taken
    if (poppedTileCount >= 1) {
      shots += 1;
    }

    // Cascade Wave 2 combo reward
    if (waveMax >= 2) {
      shots += 1;
    }

    // Cascade Wave 3+ or Fever Overdrive bonus
    if (waveMax >= 3 || isFeverActive) {
      shots += 2;
    }

    // Cap maximum reserve ammo at 25 to preserve tactical tension
    return shots.clamp(0, 25);
  }

  /// Checks if board is deadlocked (no playable moves exist for current shot queue)
  static bool isBoardDeadlocked({
    required Board board,
    required List<int> shotQueue,
  }) {
    if (board.isEmpty) return false;
    if (shotQueue.any(PrimePool.isWildcard)) return false;

    for (final prime in shotQueue) {
      for (final tile in board.activeTiles) {
        if (tile.containsPrime(prime)) return false;
      }
    }
    return true;
  }
}
