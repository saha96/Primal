import 'package:meta/meta.dart';

@immutable
sealed class GameEvent {
  const GameEvent();
}

/// A shot was dequeued and launched
final class ShotFiredEvent extends GameEvent {
  final int primeIndex;
  final int targetX;
  final int targetY;

  const ShotFiredEvent({
    required this.primeIndex,
    required this.targetX,
    required this.targetY,
  });
}

/// A tile was divided (one prime segment removed)
final class TileDividedEvent extends GameEvent {
  final int x;
  final int y;
  final int removedPrimeIndex;
  final int remainingSegments;
  final int wave;

  const TileDividedEvent({
    required this.x,
    required this.y,
    required this.removedPrimeIndex,
    required this.remainingSegments,
    this.wave = 0,
  });
}

/// A tile dropped to 1 segment and transformed into an unstable Prime Crystal
final class CrystalFormedEvent extends GameEvent {
  final int x;
  final int y;
  final int primeIndex;
  final int wave;

  const CrystalFormedEvent({
    required this.x,
    required this.y,
    required this.primeIndex,
    required this.wave,
  });
}

/// A crystal popped and discharged its energy wave to neighbors
final class CrystalPoppedEvent extends GameEvent {
  final int x;
  final int y;
  final int primeIndex;
  final int wave;
  final int scoreAwarded;

  const CrystalPoppedEvent({
    required this.x,
    required this.y,
    required this.primeIndex,
    required this.wave,
    required this.scoreAwarded,
  });
}

/// A shot missed the target tile (prime not present)
final class ShotMissedEvent extends GameEvent {
  final int primeIndex;
  final int targetX;
  final int targetY;

  const ShotMissedEvent({
    required this.primeIndex,
    required this.targetX,
    required this.targetY,
  });
}

/// Pressure dropped a new top row onto the board
final class RowSpawnedEvent extends GameEvent {
  const RowSpawnedEvent();
}

/// Victory condition met
final class WinEvent extends GameEvent {
  final int finalScore;
  const WinEvent(this.finalScore);
}

/// Defeat condition met
final class GameOverEvent extends GameEvent {
  final String reason;
  const GameOverEvent(this.reason);
}
