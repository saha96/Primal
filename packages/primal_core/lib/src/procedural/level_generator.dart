import '../model/board.dart';
import '../model/tile.dart';
import '../prng/pcg32.dart';
import '../prng/splitmix64.dart';
import 'difficulty.dart';

/// Seeded procedural board generator based on linkBias factor domino chaining.
class LevelGenerator {
  /// Generates a deterministic puzzle board for a given stage and seed
  static Board generateBoard({
    required int seed,
    required DifficultyParams params,
    int width = 6,
    int height = 8,
  }) {
    final sm = SplitMix64(seed);
    final rng = Pcg32(sm.nextUint64());

    var board = Board(width: width, height: height);
    final targetCount =
        ((width * height) * params.fillRatio).round().clamp(4, width * height);

    // Frontier expansion to generate organic, connected tile clusters
    final placedCoords = <(int, int)>[];
    final frontier = <(int, int)>{};

    // Pick an organic seed coordinate near the center
    final startX = rng.nextIntInRange(1, width - 2);
    final startY = rng.nextIntInRange(2, height - 3);
    frontier.add((startX, startY));

    while (placedCoords.length < targetCount && frontier.isNotEmpty) {
      // Pick a random cell from the active frontier
      final frontierList = frontier.toList();
      final pickIdx = rng.nextInt(frontierList.length);
      final current = frontierList[pickIdx];
      frontier.remove(current);

      if (board.get(current.$1, current.$2) != null) continue;

      // Determine segment count for this tile (2 to maxSegments)
      final segmentCount = rng.nextIntInRange(2, params.maxSegments);

      // Collect primes present in placed neighbors for linkBias factor borrowing
      final neighborPrimes = <int>[];
      for (final (nx, ny) in board.neighbors(current.$1, current.$2)) {
        final nTile = board.get(nx, ny);
        if (nTile != null) {
          neighborPrimes.addAll(nTile.primeIndices);
        }
      }

      final tileFactors = <int>[];
      for (int s = 0; s < segmentCount; s++) {
        // LinkBias: probability of borrowing a prime factor from adjacent neighbor
        if (neighborPrimes.isNotEmpty && rng.nextDouble() < params.linkBias) {
          final borrowed = neighborPrimes[rng.nextInt(neighborPrimes.length)];
          tileFactors.add(borrowed);
        } else {
          // Draw uniformly from the stage's active prime key
          final randomPrime =
              params.activeKey[rng.nextInt(params.activeKey.length)];
          tileFactors.add(randomPrime);
        }
      }

      board = board.set(current.$1, current.$2, Tile(tileFactors));
      placedCoords.add(current);

      // Add unoccupied neighbors to the growing frontier
      for (final n in board.neighbors(current.$1, current.$2)) {
        if (board.get(n.$1, n.$2) == null) {
          frontier.add(n);
        }
      }
    }

    return board;
  }

  /// Spawns a structured, intelligent multi-row wave for Endless Mode when the board clears
  /// or when starting an advanced wave. Ensures high domino connectivity and progressive difficulty.
  static Board spawnEndlessWave({
    required int width,
    required int height,
    required int waveNumber,
    required Pcg32 rng,
  }) {
    var board = Board(width: width, height: height);

    // Dynamic wave progression:
    // Wave 1-2: 3 rows, factors from [0, 1, 2] (2, 3, 5), segmentCount 2
    // Wave 3-4: 3-4 rows, factors from [0, 1, 2, 3] (2, 3, 5, 7), segmentCount 2-3
    // Wave 5+: 4 rows, factors [0, 1, 2, 3], with Catalyst tiles (3 segments) at junctions
    final rowCount = (waveNumber <= 2) ? 3 : 4;
    final activeKey = (waveNumber <= 2) ? const [0, 1, 2] : const [0, 1, 2, 3];
    final catalystChance = (waveNumber >= 3) ? 0.25 : 0.0;

    for (int y = 0; y < rowCount; y++) {
      for (int x = 0; x < width; x++) {
        // Leave occasional aesthetic holes to create interesting chain paths
        if (rng.nextDouble() < 0.15 && (x > 0 && x < width - 1)) {
          continue;
        }

        final isCatalyst = rng.nextDouble() < catalystChance;
        final segCount = isCatalyst
            ? 3
            : (waveNumber >= 4 && rng.nextDouble() < 0.4 ? 3 : 2);
        final factors = <int>[];

        // Synergistic linking with adjacent neighbors (West and North)
        final neighbors = <Tile>[];
        if (x > 0 && board.get(x - 1, y) != null) {
          neighbors.add(board.get(x - 1, y)!);
        }
        if (y > 0 && board.get(x, y - 1) != null) {
          neighbors.add(board.get(x, y - 1)!);
        }

        if (neighbors.isNotEmpty && rng.nextDouble() < 0.8) {
          // Borrow prime factor from a neighbor to form guaranteed chain links
          final donor = neighbors[rng.nextInt(neighbors.length)];
          factors
              .add(donor.primeIndices[rng.nextInt(donor.primeIndices.length)]);
        }

        while (factors.length < segCount) {
          factors.add(activeKey[rng.nextInt(activeKey.length)]);
        }

        board = board.set(x, y, Tile(factors));
      }
    }

    // Safety fallback: ensure at least some tiles exist
    if (board.isEmpty) {
      board = board.set(width ~/ 2, 1, Tile(const [0, 1]));
    }

    return board;
  }

  /// Shifts all rows down by 1 in Endless Mode and spawns a new top row at y = 0.
  /// Returns a record with the updated board and whether a tile crossed the bottom threshold.
  static (Board board, bool crossedBottom) shiftAndSpawnRow({
    required Board board,
    required List<int> activeKey,
    required Pcg32 rng,
  }) {
    // 1. Check if any tile in bottom row
    for (int x = 0; x < board.width; x++) {
      if (board.get(x, board.height - 1) != null) {
        return (board, true);
      }
    }

    // 2. Shift all cells down by 1
    var updated = Board(width: board.width, height: board.height);
    for (int y = board.height - 2; y >= 0; y--) {
      for (int x = 0; x < board.width; x++) {
        final t = board.get(x, y);
        if (t != null) {
          updated = updated.set(x, y + 1, t);
        }
      }
    }

    // 3. Populate new top row at y = 0
    final tileCountInRow = rng.nextIntInRange(2, board.width - 1);
    final cols = List.generate(board.width, (i) => i);
    // Deterministic Knuth shuffle using rng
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

      // Connection heuristic: If the cell directly below (x, 1) has factors,
      // share at least one factor to guarantee solvable domino links
      final neighborBelow = updated.get(x, 1);
      if (neighborBelow != null && neighborBelow.primeIndices.isNotEmpty) {
        final sharedPrime = neighborBelow
            .primeIndices[rng.nextInt(neighborBelow.primeIndices.length)];
        factors.add(sharedPrime);
      }

      while (factors.length < segCount) {
        factors.add(activeKey[rng.nextInt(activeKey.length)]);
      }
      updated = updated.set(x, 0, Tile(factors));
    }

    return (updated, false);
  }
}
