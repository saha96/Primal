import '../model/board.dart';
import '../model/prime_pool.dart';

/// Levels of Dynamic Difficulty Adjustment (DDA) assist granted to players.
enum PityTier {
  /// Baseline gameplay without assist.
  none,

  /// Soft tactical highlight on the optimal candidate tile.
  hint,

  /// +2 bonus ammunition moves granted at stage start.
  bonusAmmo,
}

/// Sawtooth Pity Assist Engine: dynamically adjusts difficulty on repeated stage failures,
/// eliminating player churn while maintaining competitive 3-star integrity.
class PityEngine {
  final Map<int, int> consecutiveLosses;

  PityEngine({Map<int, int>? consecutiveLosses})
      : consecutiveLosses = consecutiveLosses ?? {};

  /// Records a level defeat or out-of-moves abandonment.
  void recordLoss(int stage) {
    consecutiveLosses[stage] = (consecutiveLosses[stage] ?? 0) + 1;
  }

  /// Records a successful stage clear, resetting the sawtooth counter to zero.
  void recordWin(int stage) {
    consecutiveLosses[stage] = 0;
  }

  /// Returns the current consecutive loss count for [stage].
  int getLossCount(int stage) => consecutiveLosses[stage] ?? 0;

  /// Determines the active pity tier based on failure history:
  /// - 0..1 losses: None
  /// - 2 losses: Tactical Hint (best opening move highlighted)
  /// - 3+ losses: +2 Bonus Ammo moves
  PityTier getPityTier(int stage) {
    final losses = getLossCount(stage);
    if (losses >= 3) return PityTier.bonusAmmo;
    if (losses == 2) return PityTier.hint;
    return PityTier.none;
  }

  /// Deterministically evaluates the board and returns the best opening target coordinate
  /// `(x, y)` that triggers the highest immediate cascade chain potential.
  (int, int)? findBestOpeningMove(Board board, int armedPrime) {
    (int, int)? bestCoord;
    int highestScore = -1;

    for (int y = 0; y < board.height; y++) {
      for (int x = 0; x < board.width; x++) {
        final tile = board.get(x, y);
        if (tile == null || tile.isStoneBlocker) continue;

        // Check if tile accepts the armed prime or wildcard
        final matches =
            PrimePool.isWildcard(armedPrime) || tile.containsPrime(armedPrime);
        if (!matches) continue;

        int score = 0;

        // 1. If tile has 2 segments, hitting it triggers an immediate survivor bloom & burst!
        if (tile.segmentCount == 2) {
          score += 20;

          // Determine survivor prime index
          final survivor = tile.primeIndices.first == armedPrime
              ? tile.primeIndices.last
              : tile.primeIndices.first;

          // Check 4 orthogonal neighbors for chain reaction potential
          for (final (nx, ny) in board.neighbors(x, y)) {
            final neighbor = board.get(nx, ny);
            if (neighbor != null && neighbor.containsPrime(survivor)) {
              score += (neighbor.segmentCount == 2 ? 15 : 5);
            }
          }
        } else if (tile.isCrystal) {
          // Already crystal, direct pop
          score += 25;
        } else {
          // Reduces factor depth
          score += 2;
        }

        if (score > highestScore) {
          highestScore = score;
          bestCoord = (x, y);
        }
      }
    }

    return bestCoord;
  }
}
