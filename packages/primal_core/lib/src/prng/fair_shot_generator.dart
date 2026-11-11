import '../model/board.dart';
import 'pcg32.dart';

/// Generates a fair prime shot stream for Endless Mode.
///
/// Invariant: The visible 3-shot queue must always contain at least one prime
/// currently present on the board, preventing impossible dead-ends.
class FairShotGenerator {
  /// Generates the next fair prime index
  static int nextShot({
    required Board board,
    required List<int> activeKey,
    required Pcg32 rng,
  }) {
    assert(activeKey.isNotEmpty, 'activeKey must not be empty');

    final boardPrimes = board.activePrimesOnBoard;
    if (boardPrimes.isEmpty) {
      // Board is empty: pick uniformly from active key
      final idx = rng.nextInt(activeKey.length);
      return activeKey[idx];
    }

    // Weighted selection by prime frequency on board
    final freqs = board.primeFrequencies;
    final weightedPool = <int>[];

    for (final prime in boardPrimes) {
      final count = freqs[prime] ?? 1;
      for (int i = 0; i < count; i++) {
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
}
