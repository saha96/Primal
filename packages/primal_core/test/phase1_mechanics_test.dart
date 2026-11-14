import 'package:primal_core/primal_core.dart';
import 'package:test/test.dart';

void main() {
  group('Phase 1 Core Mechanics Tests', () {
    test('HoldAction stores active shot and swaps on next call', () {
      final board = Board(width: 4, height: 4, cells: [
        Tile([0, 1]), // (0, 0)
        null, null, null,
        null, null, null, null,
        null, null, null, null,
        null, null, null, null,
      ]);

      var state = GameState(
        board: board,
        shotQueue: [0, 1, 2],
      );

      expect(state.currentShot, 0);
      expect(state.heldShot, isNull);

      // First Hold: stores 0 into heldShot, queue advances to [1, 2]
      var result = step(state, const HoldAction());
      state = result.nextState;

      expect(state.heldShot, 0);
      expect(state.currentShot, 1);
      expect(result.events.whereType<ShotHeldEvent>().isNotEmpty, isTrue);

      // Second Hold: swaps currentShot (1) with heldShot (0)
      result = step(state, const HoldAction());
      state = result.nextState;

      expect(state.heldShot, 1);
      expect(state.currentShot, 0);
    });

    test('HammerAction obliterates any single tile without consuming shots',
        () {
      final board = Board(width: 3, height: 3, cells: [
        Tile([0, 1, 2]), // (0, 0)
        Tile([1, 2]), // (1, 0)
        null,
        null, null, null,
        null, null, null,
      ]);

      final state = GameState(
        board: board,
        shotQueue: [0],
        shotsRemaining: 10,
        hammerCount: 2,
      );

      final result = step(state, const HammerAction(0, 0));
      final next = result.nextState;

      expect(next.board.get(0, 0), isNull);
      expect(next.board.get(1, 0), isNotNull);
      expect(next.hammerCount, 1);
      expect(next.shotsRemaining, 10); // Shot budget preserved
      expect(next.score, state.score + 50);
      expect(result.events.whereType<HammerUsedEvent>().isNotEmpty, isTrue);
    });

    test('Ice Shield absorbs hit and cracks layer before factors are divided',
        () {
      final board = Board(width: 3, height: 3, cells: [
        Tile([0, 1], iceLayers: 2), // (0, 0) with 2 layers of ice
        null, null,
        null, null, null,
        null, null, null,
      ]);

      var state = GameState(
        board: board,
        shotQueue: [0, 0, 0],
        shotsRemaining: 10,
      );

      // First hit cracks 1 layer of ice: iceLayers becomes 1, factors untouched
      var result = step(state, const FireAction(0, 0));
      state = result.nextState;
      var tile = state.board.get(0, 0)!;
      expect(tile.iceLayers, 1);
      expect(tile.primeIndices, [0, 1]);
      expect(result.events.whereType<IceCrackedEvent>().isNotEmpty, isTrue);

      // Second hit cracks last ice layer: iceLayers becomes 0
      result = step(state, const FireAction(0, 0));
      state = result.nextState;
      tile = state.board.get(0, 0)!;
      expect(tile.iceLayers, 0);
      expect(tile.primeIndices, [0, 1]);

      // Third hit divides factor 0 -> leaves factor 1 (crystal) -> pops and wins
      result = step(state, const FireAction(0, 0));
      state = result.nextState;
      expect(state.board.get(0, 0), isNull);
      expect(state.isWon, isTrue);
    });

    test(
        'Stone Blocker is immune to direct shots but destroyed by adjacent crystal shockwaves',
        () {
      final board = Board(width: 3, height: 3, cells: [
        Tile([0, 1]), // (0, 0)
        Tile([], isStoneBlocker: true), // (1, 0) Stone blocker
        null,
        null, null, null,
        null, null, null,
      ]);

      final state = GameState(
        board: board,
        shotQueue: [0],
      );

      // Direct shot at stone blocker is rejected (soft thunk)
      final rejectResult = step(state, const FireAction(1, 0));
      expect(rejectResult.events.whereType<ActionRejectedEvent>().isNotEmpty,
          isTrue);
      expect(rejectResult.nextState.board.get(1, 0), isNotNull);

      // Shot at neighbor (0, 0) with 0 divides it, leaving 1 (crystal) which blooms and explodes into (1, 0)
      final fireResult = step(state, const FireAction(0, 0));
      final next = fireResult.nextState;

      expect(next.board.get(0, 0), isNull);
      expect(next.board.get(1, 0),
          isNull); // Stone blocker destroyed by shockwave!
      expect(
          fireResult.events.whereType<StoneBlockerDestroyedEvent>().isNotEmpty,
          isTrue);
      expect(next.isWon, isTrue);
    });

    test('Prism Wildcard matches any prime factor on target tile', () {
      final board = Board(width: 3, height: 3, cells: [
        Tile([1, 2]), // (0, 0) has factors [3, 5] (indices 1, 2)
        null, null,
        null, null, null,
        null, null, null,
      ]);

      final state = GameState(
        board: board,
        shotQueue: [PrimePool.prismWildcardIndex], // Wildcard shot
      );

      final result = step(state, const FireAction(0, 0));
      final next = result.nextState;

      expect(result.events.whereType<ActionRejectedEvent>(), isEmpty);
      expect(result.events.whereType<TileDividedEvent>().isNotEmpty, isTrue);
      // Wildcard stripped the first factor (1), leaving single factor (2) -> crystal!
      expect(next.board.get(0, 0), isNull); // bloomed and popped
      expect(next.isWon, isTrue);
    });
  });
}
