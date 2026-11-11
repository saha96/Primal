import 'package:primal_core/primal_core.dart';
import 'package:test/test.dart';

void main() {
  group('PrimePool & Tile Tests', () {
    test('PrimePool returns correct primes', () {
      expect(PrimePool.getPrime(0), equals(2));
      expect(PrimePool.getPrime(1), equals(3));
      expect(PrimePool.getPrime(2), equals(5));
      expect(PrimePool.getPrime(3), equals(7));
      expect(PrimePool.indexOf(11), equals(4));
    });

    test('Tile calculation and division', () {
      // Tile with factors [2, 2, 3] (indices 0, 0, 1) -> value 12
      final tile = Tile([0, 0, 1]);
      expect(tile.value, equals(12));
      expect(tile.segmentCount, equals(3));
      expect(tile.isCrystal, isFalse);

      final divided = tile.removePrime(0); // remove a 2
      expect(divided.value, equals(6));
      expect(divided.segmentCount, equals(2));

      final crystal = divided.removePrime(0); // remove the other 2
      expect(crystal.value, equals(3));
      expect(crystal.segmentCount, equals(1));
      expect(crystal.isCrystal, isTrue);
      expect(crystal.crystalPrimeIndex, equals(1)); // prime 3
    });
  });

  group('Pure Reducer Step Tests', () {
    test('Firing at empty cell is rejected without penalty', () {
      final board = Board(width: 3, height: 3);
      final state = GameState(
        board: board,
        shotQueue: [0, 1, 2],
        shotsRemaining: 10,
      );

      final result = step(state, const FireAction(0, 0));
      expect(result.events, isEmpty);
      expect(result.nextState.shotQueue, equals([0, 1, 2]));
      expect(result.nextState.shotsRemaining, equals(10));
    });

    test('Missed shot wastes bullet without changing board', () {
      // Cell (0, 0) has tile {3, 5} (indices 1, 2)
      var board = Board(width: 3, height: 3);
      board = board.set(0, 0, Tile([1, 2]));

      // Active shot is prime 2 (index 0)
      final state = GameState(
        board: board,
        shotQueue: [0, 1],
        shotsRemaining: 10,
      );

      final result = step(state, const FireAction(0, 0));
      expect(result.events.length, equals(2));
      expect(result.events[0], isA<ShotFiredEvent>());
      expect(result.events[1], isA<ShotMissedEvent>());

      // Tile remains {3, 5}
      expect(result.nextState.board.get(0, 0), equals(Tile([1, 2])));
      expect(result.nextState.shotQueue, equals([1]));
      expect(result.nextState.shotsRemaining, equals(9));
    });

    test('Hit triggering 2-Wave Chain Reaction', () {
      // Setup:
      // (0, 0): {2, 3} -> prime indices [0, 1]
      // (1, 0) East: {3, 5} -> prime indices [1, 2]
      // (0, 1) South: {2, 3} -> prime indices [0, 1]
      var board = Board(width: 3, height: 3);
      board = board.set(0, 0, Tile([0, 1])); // 6
      board = board.set(0, 1, Tile([0, 1])); // 6
      board = board.set(1, 0, Tile([1, 2])); // 15

      // Fire prime 3 (index 1) at (0, 0)
      final state = GameState(
        board: board,
        shotQueue: [1],
        shotsRemaining: 5,
        score: 0,
      );

      final result = step(state, const FireAction(0, 0));

      // (0, 0) drops to {2} -> crystal (prime 0) in Wave 1
      // Wave 1 pops (0, 0). South neighbor (0, 1) has prime 0.
      // (0, 1) loses 0, leaving {3} -> crystal (prime 1) in Wave 2!
      // Wave 2 pops (0, 1).
      expect(result.nextState.board.get(0, 0), isNull,
          reason: 'Tile (0,0) popped');
      expect(result.nextState.board.get(0, 1), isNull,
          reason: 'Tile (0,1) popped in chain');

      // (1, 0) was neighbor of (0, 0) but didn't contain prime 0, so it remains
      expect(result.nextState.board.get(1, 0), isNotNull);

      // Verify chain events
      final pops = result.events.whereType<CrystalPoppedEvent>().toList();
      expect(pops.length, equals(2));
      expect(pops[0].wave, equals(1));
      expect(pops[0].primeIndex, equals(0)); // prime 2
      expect(pops[1].wave, equals(2));
      expect(pops[1].primeIndex, equals(1)); // prime 3

      expect(result.nextState.maxChain, equals(2));
      expect(result.nextState.score, greaterThan(0));
    });
  });

  group('Deterministic PRNG Tests', () {
    test('PCG32 produces deterministic output', () {
      final rng1 = Pcg32(42);
      final rng2 = Pcg32(42);

      final list1 = List.generate(5, (_) => rng1.nextUint32());
      final list2 = List.generate(5, (_) => rng2.nextUint32());

      expect(list1, equals(list2));
    });
  });
}
