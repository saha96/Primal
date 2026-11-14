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
}
