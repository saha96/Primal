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
      expect(tile.distinctPrimes, equals([0, 1]));
      expect(tile.countOf(0), equals(2));
      expect(tile.countOf(1), equals(1));

      final divided = tile.removePrime(0); // remove a 2
      expect(divided.value, equals(6));
      expect(divided.segmentCount, equals(2));

      final crystal = divided.removePrime(0); // remove the other 2
      expect(crystal.value, equals(3));
      expect(crystal.segmentCount, equals(1));
      expect(crystal.isCrystal, isTrue);
      expect(crystal.crystalPrimeIndex, equals(1)); // prime 3
    });

    test('Tile sorting guarantees visual silhouette equality', () {
      final tile1 = Tile([1, 0, 0]);
      final tile2 = Tile([0, 1, 0]);
      expect(tile1, equals(tile2));
      expect(tile1.primeIndices, equals([0, 0, 1]));
    });
  });

  group('Pure Reducer Step Tests', () {
    test('Firing at empty cell is rejected without penalty (Soft Thunk)', () {
      final board = Board(width: 3, height: 3);
      final state = GameState(
        board: board,
        shotQueue: [0, 1, 2],
        shotsRemaining: 10,
      );

      final result = step(state, const FireAction(0, 0));
      expect(result.events.length, equals(1));
      expect(result.events.first, isA<ActionRejectedEvent>());
      expect((result.events.first as ActionRejectedEvent).reason,
          equals('empty_cell'));
      expect(result.nextState.shotQueue, equals([0, 1, 2]));
      expect(result.nextState.shotsRemaining, equals(10));
    });

    test('Non-matching factor tap is rejected with zero shot spent', () {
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
      expect(result.events.length, equals(1));
      expect(result.events.first, isA<ActionRejectedEvent>());
      expect((result.events.first as ActionRejectedEvent).reason,
          equals('non_matching_factor'));

      // Tile remains unaltered and no shot was consumed!
      expect(result.nextState.board.get(0, 0), equals(Tile([1, 2])));
      expect(result.nextState.shotQueue, equals([0, 1]));
      expect(result.nextState.shotsRemaining, equals(10));
    });

    test('Prime Domino cascade: hit triggers 2-Wave Chain Reaction', () {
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

      // (0, 0) loses 3, leaves {2} -> crystal (prime 0) blooms and pops in Wave 1.
      // Wave 1 radiates 2 to South neighbor (0, 1) {2, 3}.
      // (0, 1) loses 2, leaves {3} -> crystal (prime 1) blooms and pops in Wave 2!
      expect(result.nextState.board.get(0, 0), isNull,
          reason: 'Tile (0,0) left a hole');
      expect(result.nextState.board.get(0, 1), isNull,
          reason: 'Tile (0,1) left a hole');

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

    test('Chord Wave triggers multiplier on simultaneous distinct primes', () {
      // Setup:
      // (1, 1): {2, 3} -> hit with 3 leaves prime 2 crystal
      // (1, 0): {2, 5} -> neighbor containing 2, leaves prime 5 crystal in wave 2
      // (1, 2): {2, 7} -> neighbor containing 2, leaves prime 7 crystal in wave 2
      // In wave 2, both prime 5 (index 2) and prime 7 (index 3) pop together!
      var board = Board(width: 3, height: 3);
      board = board.set(1, 1, Tile([0, 1])); // {2, 3}
      board = board.set(1, 0, Tile([0, 2])); // {2, 5}
      board = board.set(1, 2, Tile([0, 3])); // {2, 7}

      final state = GameState(
        board: board,
        shotQueue: [1],
        shotsRemaining: 5,
        score: 0,
      );

      final result = step(state, const FireAction(1, 1));
      final chords = result.events.whereType<ChordWaveEvent>().toList();

      expect(chords.isNotEmpty, isTrue);
      expect(chords.first.wave, equals(2));
      expect(chords.first.distinctPrimeIndices, equals([2, 3]));
      expect(chords.first.multiplier, equals(1.5));
    });

    test('UndoAction successfully restores previous GameState', () {
      var board = Board(width: 3, height: 3);
      board = board.set(0, 0, Tile([0, 1]));
      board = board.set(2, 2, Tile([1, 2]));

      final initial = GameState(
        board: board,
        shotQueue: [0, 1],
        shotsRemaining: 10,
        score: 0,
      );

      // Fire shot
      final stepResult = step(initial, const FireAction(0, 0));
      expect(stepResult.nextState.shotsRemaining, equals(9));
      expect(stepResult.nextState.canUndo, isTrue);

      // Perform Undo
      final undoResult = step(stepResult.nextState, const UndoAction());
      expect(undoResult.events.first, isA<UndoPerformedEvent>());
      expect(undoResult.nextState.shotsRemaining, equals(10));
      expect(undoResult.nextState.score, equals(0));
      expect(undoResult.nextState.board.get(0, 0), equals(Tile([0, 1])));
      expect(undoResult.nextState.board.get(2, 2), equals(Tile([1, 2])));
      expect(undoResult.nextState.undoCount, equals(1));
    });

    test('Endless Overdrive freezes row countdown on 3+ wave cascades', () {
      // Construct a 3-wave linear domino chain:
      // (0, 0) {2, 3} -> (0, 1) {2, 5} -> (0, 2) {5, 7}
      var board = Board(width: 3, height: 3);
      board = board.set(0, 0, Tile([0, 1])); // {2, 3}
      board = board.set(0, 1, Tile([0, 2])); // {2, 5}
      board = board.set(0, 2, Tile([2, 3])); // {5, 7}

      final state = GameState(
        board: board,
        shotQueue: [1],
        mode: GameMode.endless,
        shotsUntilRow: 5,
      );

      final result = step(state, const FireAction(0, 0));
      expect(result.nextState.maxChain, equals(3));
      expect(result.events.any((e) => e is OverdriveTriggeredEvent), isTrue);
      // Pressure timer is frozen at 5 (not decremented to 4)
      expect(result.nextState.shotsUntilRow, equals(5));
    });
  });

  group('Deterministic PRNG Tests', () {
    test('PCG32 produces deterministic output', () {
      final rng1 = Pcg32(42);
      final rng2 = Pcg32(42);

      final list1 = List.generate(10, (_) => rng1.nextUint32());
      final list2 = List.generate(10, (_) => rng2.nextUint32());

      expect(list1, equals(list2));
    });

    test('FairShotGenerator draws exclusively from active board primes', () {
      var board = Board(width: 3, height: 3);
      board = board.set(0, 0, Tile([1, 2])); // Primes 3, 5 (indices 1, 2)

      final rng = Pcg32(100);
      for (int i = 0; i < 20; i++) {
        final shot = FairShotGenerator.nextShot(
          board: board,
          activeKey: [0, 1, 2, 3],
          rng: rng,
        );
        expect(shot == 1 || shot == 2, isTrue,
            reason: 'Drawn shot must exist on active board');
      }
    });
  });
}
