import '../model/prime_pool.dart';

/// Pure, monotonic difficulty parameters governing procedural level generation.
class DifficultyParams {
  final int stage;
  final List<int> activeKey;
  final int maxSegments;
  final double fillRatio;
  final double linkBias;
  final int rowInterval;
  final int shotSlack;

  const DifficultyParams({
    required this.stage,
    required this.activeKey,
    required this.maxSegments,
    required this.fillRatio,
    required this.linkBias,
    required this.rowInterval,
    required this.shotSlack,
  });

  /// Factory computing calibrated difficulty parameters for a given stage number
  factory DifficultyParams.forStage(int stage) {
    assert(stage >= 1, 'Stage must be >= 1');

    // 1. Determine active prime key (capped at 5 primes per board)
    // Prime unlocked roughly every 8-10 stages:
    // Stages 1-7: [2, 3] (2 primes)
    // Stages 8-15: [2, 3, 5] (3 primes)
    // Stages 16-25: [2, 3, 5, 7] (4 primes)
    // Stages 26+: 5 primes (sliding key to explore higher primes without palette overload)
    final List<int> key;
    if (stage <= 7) {
      key = const [0, 1]; // Primes 2, 3
    } else if (stage <= 15) {
      key = const [0, 1, 2]; // Primes 2, 3, 5
    } else if (stage <= 25) {
      key = const [0, 1, 2, 3]; // Primes 2, 3, 5, 7
    } else {
      // Rotating 5-prime key exploring higher primes
      final keyOffset =
          ((stage - 26) ~/ 10).clamp(0, PrimePool.primes.length - 5);
      key = List.generate(5, (i) => keyOffset + i);
    }

    // 2. Max segments per tile (2 to 5)
    final int maxSegs;
    if (stage <= 5) {
      maxSegs = 2;
    } else if (stage <= 15) {
      maxSegs = 3;
    } else if (stage <= 35) {
      maxSegs = 4;
    } else {
      maxSegs = 5;
    }

    // 3. Fill ratio: board coverage (0.25 -> 0.65)
    final double fill;
    if (stage <= 5) {
      fill = 0.25;
    } else if (stage <= 15) {
      fill = 0.35 + (stage - 6) * 0.015;
    } else {
      fill = (0.50 + (stage - 16) * 0.005).clamp(0.50, 0.65);
    }

    // 4. linkBias: probability of sharing factor with neighbor (0.85 -> 0.45)
    // Higher linkBias creates easier, rolling domino chain reactions
    final double bias;
    if (stage <= 5) {
      bias = 0.85;
    } else if (stage <= 20) {
      bias = (0.80 - (stage - 6) * 0.02).clamp(0.55, 0.80);
    } else {
      bias = (0.55 - (stage - 21) * 0.005).clamp(0.40, 0.55);
    }

    // 5. Endless rowInterval: pressure pacing (5 down to 3)
    final int interval = stage <= 20 ? 5 : (stage <= 50 ? 4 : 3);

    // 6. Shot slack: extra shots beyond witness solution
    final int slack = stage <= 10 ? 2 : (stage <= 30 ? 1 : 0);

    return DifficultyParams(
      stage: stage,
      activeKey: List.unmodifiable(key),
      maxSegments: maxSegs,
      fillRatio: fill,
      linkBias: bias,
      rowInterval: interval,
      shotSlack: slack,
    );
  }
}
