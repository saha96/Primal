import 'package:flutter_test/flutter_test.dart';
import 'package:primal_app/src/state/game_controller.dart';
import 'package:primal_core/primal_core.dart';

void main() {
  group('GameController Tests', () {
    test('Initializes with Onboarding Stage 1', () {
      final controller = GameController(initialStage: 1);

      expect(controller.currentStage, equals(1));
      expect(controller.state.board.get(2, 3), isNotNull);
      expect(controller.state.board.get(3, 3), isNotNull);
      expect(controller.state.shotQueue.first, equals(1)); // Prime 3
      expect(controller.canUndo, isFalse);
    });

    test('Loads procedural stages (Stage 6+)', () {
      final controller = GameController(initialStage: 6);

      expect(controller.currentStage, equals(6));
      expect(controller.state.board.activeTileCount, greaterThan(0));
      expect(controller.state.shotQueue.isNotEmpty, isTrue);
      expect(controller.state.shotsRemaining, greaterThan(0));
    });

    test('Executing fire action updates state and history', () {
      final controller = GameController(initialStage: 1);

      // In Stage 1: target (2, 3) has {0, 1} (primes 2, 3) and armed shot is 1 (prime 3)
      final result = controller.fire(2, 3);

      expect(result.events.isNotEmpty, isTrue);
      expect(controller.state.isWon, isTrue);
      expect(controller.canUndo, isFalse); // Won game clears undo
    });

    test('Undo reverts game state on non-winning moves', () {
      // In Stage 3: Two candidates, firing at (1, 2) doesn't clear the whole board
      final controller = GameController(initialStage: 3);
      final initialShots = controller.state.shotsRemaining;

      // Candidate: (1, 2) which contains prime 0 (2)
      controller.fire(1, 2);
      expect(controller.canUndo, isTrue);

      final undone = controller.undo();
      expect(undone, isTrue);
      expect(controller.state.shotsRemaining, equals(initialShots));
      expect(controller.canUndo, isFalse);
    });

    test('Restart resets stage to initial state', () {
      final controller = GameController(initialStage: 3);
      final initialScore = controller.state.score;

      controller.fire(1, 2);
      controller.restart();

      expect(controller.state.score, equals(initialScore));
      expect(controller.canUndo, isFalse);
    });

    test('nextStage advances level counter and loads new board', () {
      final controller = GameController(initialStage: 1);
      controller.nextStage();

      expect(controller.currentStage, equals(2));
      // Stage 2 has 4 connected tiles in a line
      expect(controller.state.board.activeTileCount, equals(4));
    });

    test('Mode switching loads appropriate game configurations', () {
      final controller = GameController(initialStage: 1);

      // Switch to Daily Mode
      controller.switchMode(GameMode.daily);
      expect(controller.mode, equals(GameMode.daily));
      expect(controller.dailySeed, greaterThan(0));
      expect(controller.state.mode, equals(GameMode.daily));

      // Switch to Endless Mode
      controller.switchMode(GameMode.endless);
      expect(controller.mode, equals(GameMode.endless));
      expect(controller.state.mode, equals(GameMode.endless));
      expect(controller.state.shotsUntilRow, equals(5));

      // Switch back to Levels Mode
      controller.switchMode(GameMode.levels);
      expect(controller.mode, equals(GameMode.levels));
      expect(controller.currentStage, equals(1));
    });

    test('Daily share text formats correctly after moves', () {
      final controller = GameController(initialMode: GameMode.daily);
      final shareText = controller.getDailyShareText();

      expect(shareText, contains('PRIMAL Daily'));
      expect(shareText, contains('shots'));
      expect(shareText, contains('peak ⛓️'));
    });
  });
}
