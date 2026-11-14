import 'package:meta/meta.dart';

@immutable
sealed class GameEvent {
  const GameEvent();
}

/// A shot was dequeued and launched toward a cell
final class ShotFiredEvent extends GameEvent {
  final int primeIndex;
  final int targetX;
  final int targetY;

  const ShotFiredEvent({
    required this.primeIndex,
    required this.targetX,
    required this.targetY,
  });

  @override
  String toString() =>
      'ShotFiredEvent(prime: $primeIndex, target: ($targetX, $targetY))';
}

/// Action was rejected (tap on empty cell or non-matching factor); zero cost incurred
final class ActionRejectedEvent extends GameEvent {
  final int targetX;
  final int targetY;
  final String reason;

  const ActionRejectedEvent({
    required this.targetX,
    required this.targetY,
    required this.reason,
  });

  @override
  String toString() =>
      'ActionRejectedEvent(target: ($targetX, $targetY), reason: $reason)';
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

  @override
  String toString() =>
      'TileDividedEvent(($x, $y), removed: $removedPrimeIndex, remaining: $remainingSegments, wave: $wave)';
}

/// A tile dropped to 1 segment and bloomed into an unstable Prime Crystal
final class CrystalBloomedEvent extends GameEvent {
  final int x;
  final int y;
  final int primeIndex;
  final int wave;

  const CrystalBloomedEvent({
    required this.x,
    required this.y,
    required this.primeIndex,
    required this.wave,
  });

  @override
  String toString() =>
      'CrystalBloomedEvent(($x, $y), prime: $primeIndex, wave: $wave)';
}

/// A crystal popped and discharged its energy wave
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

  @override
  String toString() =>
      'CrystalPoppedEvent(($x, $y), prime: $primeIndex, wave: $wave, score: +$scoreAwarded)';
}

/// Multiple crystals of distinct primes popped in the same wave, sounding a chord
final class ChordWaveEvent extends GameEvent {
  final int wave;
  final List<int> distinctPrimeIndices;
  final double multiplier;

  const ChordWaveEvent({
    required this.wave,
    required this.distinctPrimeIndices,
    required this.multiplier,
  });

  @override
  String toString() =>
      'ChordWaveEvent(wave: $wave, primes: $distinctPrimeIndices, mult: ${multiplier}x)';
}

/// A cascade wave started
final class WaveStartedEvent extends GameEvent {
  final int wave;
  const WaveStartedEvent(this.wave);

  @override
  String toString() => 'WaveStartedEvent($wave)';
}

/// A cascade wave completed
final class WaveEndedEvent extends GameEvent {
  final int wave;
  const WaveEndedEvent(this.wave);

  @override
  String toString() => 'WaveEndedEvent($wave)';
}

/// Deep cascade (wave >= 3) triggered Endless Overdrive, freezing pressure timer
final class OverdriveTriggeredEvent extends GameEvent {
  final int wave;
  const OverdriveTriggeredEvent(this.wave);

  @override
  String toString() => 'OverdriveTriggeredEvent(wave: $wave)';
}

/// Board shifted down and a new row was spawned
final class RowSpawnedEvent extends GameEvent {
  const RowSpawnedEvent();

  @override
  String toString() => 'RowSpawnedEvent()';
}

/// Board cleared bonus
final class BoardClearedEvent extends GameEvent {
  final int bonusScore;
  const BoardClearedEvent(this.bonusScore);

  @override
  String toString() => 'BoardClearedEvent(bonus: +$bonusScore)';
}

/// Undo move was executed
final class UndoPerformedEvent extends GameEvent {
  const UndoPerformedEvent();

  @override
  String toString() => 'UndoPerformedEvent()';
}

/// Victory condition achieved
final class WinEvent extends GameEvent {
  final int finalScore;
  const WinEvent(this.finalScore);

  @override
  String toString() => 'WinEvent(score: $finalScore)';
}

/// Game over condition reached
final class GameOverEvent extends GameEvent {
  final String reason;
  const GameOverEvent(this.reason);

  @override
  String toString() => 'GameOverEvent(reason: $reason)';
}

/// A shot was held or swapped into the hold pocket
final class ShotHeldEvent extends GameEvent {
  final int activePrime;
  final int? previousHeldPrime;

  const ShotHeldEvent({
    required this.activePrime,
    this.previousHeldPrime,
  });

  @override
  String toString() =>
      'ShotHeldEvent(active: $activePrime, prevHeld: $previousHeldPrime)';
}

/// Sledgehammer smashed a tile
final class HammerUsedEvent extends GameEvent {
  final int targetX;
  final int targetY;

  const HammerUsedEvent({required this.targetX, required this.targetY});

  @override
  String toString() => 'HammerUsedEvent(($targetX, $targetY))';
}

/// An ice layer on a tile cracked
final class IceCrackedEvent extends GameEvent {
  final int x;
  final int y;
  final int remainingLayers;

  const IceCrackedEvent({
    required this.x,
    required this.y,
    required this.remainingLayers,
  });

  @override
  String toString() =>
      'IceCrackedEvent(($x, $y), remainingLayers: $remainingLayers)';
}

/// A stone blocker was destroyed by an adjacent shockwave
final class StoneBlockerDestroyedEvent extends GameEvent {
  final int x;
  final int y;
  final int wave;

  const StoneBlockerDestroyedEvent({
    required this.x,
    required this.y,
    required this.wave,
  });

  @override
  String toString() => 'StoneBlockerDestroyedEvent(($x, $y), wave: $wave)';
}

/// Neon Fever Overdrive mode activated (2x multiplier)
final class FeverActivatedEvent extends GameEvent {
  final int durationMoves;
  const FeverActivatedEvent({this.durationMoves = 5});

  @override
  String toString() => 'FeverActivatedEvent(moves: $durationMoves)';
}

/// Neon Fever Overdrive expired
final class FeverExpiredEvent extends GameEvent {
  const FeverExpiredEvent();

  @override
  String toString() => 'FeverExpiredEvent()';
}

/// Fever meter charged
final class FeverChargedEvent extends GameEvent {
  final double meter;
  const FeverChargedEvent(this.meter);

  @override
  String toString() => 'FeverChargedEvent(meter: $meter)';
}
