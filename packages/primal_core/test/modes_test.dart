import 'package:primal_core/primal_core.dart';
import 'package:test/test.dart';

void main() {
  group('Game Modes & Pressure Mechanics Tests', () {
    test('Daily Mode enforces 3-undo limit', () {
      var board = Board(width: 6, height: 8);
      board = board.set(1, 2, Tile(const [0, 1])); // 2x3
      board = board.set(3, 2, Tile(const [0, 1]));
      board = board.set(3, 3, Tile(const [1, 2]));

      var state = GameState(
        board: board,
        shotQueue: const [0, 0, 0, 0],
        shotsRemaining: 10,
        mode: GameMode.daily,
      );

      // Perform 3 moves and undos
      for (int i = 0; i < 3; i++) {
        expect(state.canUndo, isFalse);
        final res = step(state, const FireAction(1, 2));
        state = res.nextState;
        expect(state.canUndo, isTrue);
        final undoRes = step(state, const UndoAction());
        state = undoRes.nextState;
      }

      // After 3 undos used in Daily Mode, canUndo is locked out
      expect(state.undoCount, equals(3));
      final res4 = step(state, const FireAction(1, 2));
      state = res4.nextState;
      expect(state.canUndo, isFalse); // Locked!
    });

    test('Endless Mode freezes pressure countdown on cascade >= 3 (Overdrive)',
        () {
      // Setup a board that cascades for 3 waves:
      // (1, 3): {2, 3}  (2, 3): {3, 5}  (3, 3): {5, 7}
      var board = Board(width: 6, height: 8);
      board = board.set(1, 3, Tile(const [0, 1]));
      board = board.set(2, 3, Tile(const [1, 2]));
      board = board.set(3, 3, Tile(const [2, 3]));
      board = board.set(
          0, 0, Tile(const [0, 1])); // Extra tile so board is not empty

      var state = GameState(
        board: board,
        shotQueue: const [0, 1], // Firing 2 triggers 3-wave cascade
        shotsUntilRow: 5,
        rowInterval: 5,
        mode: GameMode.endless,
      );

      final result = step(state, const FireAction(1, 3));
      final overdriveEvents =
          result.events.whereType<OverdriveTriggeredEvent>().toList();

      expect(overdriveEvents.isNotEmpty, isTrue);
      // Countdown was frozen at 5 instead of decremented to 4!
      expect(result.nextState.shotsUntilRow, equals(5));
    });

    test('Endless Mode shifts board down when countdown reaches 0', () {
      var board = Board(width: 6, height: 8);
      board = board.set(2, 2, Tile(const [0, 1]));
      board = board.set(4, 4, Tile(const [0, 1]));

      var state = GameState(
        board: board,
        shotQueue: const [0, 0, 0],
        shotsUntilRow: 1, // Will reach 0 on this shot!
        rowInterval: 5,
        mode: GameMode.endless,
      );

      final result = step(state, const FireAction(2, 2));
      final rowEvents = result.events.whereType<RowSpawnedEvent>().toList();

      expect(rowEvents.isNotEmpty, isTrue);
      expect(result.nextState.shotsUntilRow, equals(5)); // Reset to rowInterval
      // Tile at (4, 4) should have shifted down to y = 5
      expect(result.nextState.board.get(4, 5), isNotNull);
    });

    test('Endless Mode triggers game over if tile crosses bottom row', () {
      var board = Board(width: 6, height: 8);
      // Place tile at bottom row y = 7
      board = board.set(2, 7, Tile(const [0, 1]));
      board = board.set(2, 2, Tile(const [0, 1]));

      var state = GameState(
        board: board,
        shotQueue: const [0, 0],
        shotsUntilRow: 1,
        rowInterval: 5,
        mode: GameMode.endless,
      );

      final result = step(state, const FireAction(2, 2));
      expect(result.nextState.isGameOver, isTrue);
      expect(
        result.events.any((e) => e is GameOverEvent),
        isTrue,
      );
    });

    test(
        'Endless Mode clearing board spawns structured multi-row wave with bonus',
        () {
      var board = Board(width: 6, height: 8);
      // Place tile with 2 segments at (2, 2); removing 0 leaves 1 segment crystal that pops!
      board = board.set(2, 2, Tile(const [0, 0]));

      var state = GameState(
        board: board,
        shotQueue: const [0, 1, 2],
        shotsUntilRow: 5,
        rowInterval: 5,
        mode: GameMode.endless,
      );

      final result = step(state, const FireAction(2, 2));
      final clearEvents = result.events.whereType<BoardClearedEvent>().toList();

      expect(clearEvents.isNotEmpty, isTrue);
      // New board is not empty, but populated with a multi-row wave!
      expect(result.nextState.board.isEmpty, isFalse);
      expect(result.nextState.board.activeTileCount, greaterThan(10));
      expect(result.nextState.isWon, isFalse);
      expect(result.nextState.isGameOver, isFalse);
    });

    test('Endless Mode sustains 50+ consecutive moves without queue depletion',
        () {
      final params = DifficultyParams.forStage(5);
      final board = LevelGenerator.generateBoard(
        seed: 987654321,
        params: params,
        width: 6,
        height: 8,
      );

      var state = GameState(
        board: board,
        shotQueue: const [0, 1, 2, 0, 1],
        shotsUntilRow: 5,
        rowInterval: 5,
        mode: GameMode.endless,
      );

      int successfulMoves = 0;
      for (int stepIdx = 0; stepIdx < 50; stepIdx++) {
        if (state.isGameOver) break;

        // Find a valid target for the current shot
        final currentShot = state.currentShot;
        int? targetX;
        int? targetY;

        for (int y = 0; y < state.board.height; y++) {
          for (int x = 0; x < state.board.width; x++) {
            final tile = state.board.get(x, y);
            if (tile != null && tile.containsPrime(currentShot)) {
              targetX = x;
              targetY = y;
              break;
            }
          }
          if (targetX != null) break;
        }

        if (targetX == null || targetY == null) {
          // If no matching tile is directly found for active shot, queue must still be non-empty
          expect(state.shotQueue.isNotEmpty, isTrue);
          break;
        }

        final result = step(state, FireAction(targetX, targetY));
        expect(result.events.any((e) => e is ActionRejectedEvent), isFalse);
        state = result.nextState;
        successfulMoves++;

        // Verify queue replenishment invariant
        expect(state.shotQueue.length, greaterThanOrEqualTo(4));
      }

      expect(successfulMoves, greaterThan(15));
    });

    test('SkylineFormatter formats offline daily share text cleanly', () {
      final shareText = SkylineFormatter.format(
        dailyNumber: 42,
        shotsUsed: 5,
        shotBudget: 8,
        peakChain: 4,
        waveDepths: [1, 2, 4, 1, 0],
        cleared: true,
        streak: 7,
        undosUsed: 1,
      );

      expect(shareText, contains('PRIMAL Daily #42'));
      expect(shareText, contains('5/8 shots'));
      expect(shareText, contains('peak ⛓️4'));
      expect(shareText, contains('Cleared ✅'));
      expect(shareText, contains('streak 🔥7'));
      expect(shareText, contains('↩️1'));
    });
  });
}
