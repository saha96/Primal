import 'package:primal_core/primal_core.dart';
import 'package:test/test.dart';

void main() {
  group('OnboardingCurricula Tests (Stages 1..5)', () {
    test('Stage 1 clears board in 1 tap with 2 waves', () {
      final state = OnboardingCurricula.getStage(1)!;
      expect(state.board.activeTileCount, equals(2));
      expect(state.shotsRemaining, equals(1));
      expect(state.currentShot, equals(1)); // Amber (3)

      final res = step(state, const FireAction(2, 3));
      expect(res.nextState.isWon, isTrue,
          reason: 'Board must be fully cleared');
      expect(res.nextState.maxChain, equals(2), reason: 'Must produce 2 waves');
    });

    test('Stage 2 clears board in 1 tap with 4 waves (Domino Line)', () {
      final state = OnboardingCurricula.getStage(2)!;
      expect(state.board.activeTileCount, equals(4));
      expect(state.shotsRemaining, equals(1));
      expect(state.currentShot, equals(0)); // Cyan (2)

      final res = step(state, const FireAction(1, 3));
      expect(res.nextState.isWon, isTrue);
      expect(res.nextState.maxChain, equals(4),
          reason: 'Must produce a 4-wave rolling cascade');
    });

    test('Stage 3 requires tactical choice', () {
      final state = OnboardingCurricula.getStage(3)!;
      expect(state.shotsRemaining, equals(2));

      // Tapping chain branch at (3, 2)
      final res = step(state, const FireAction(3, 2));
      expect(res.nextState.maxChain, equals(3),
          reason: 'Chain branch triggers 3-wave cascade');
    });

    test('Stage 5 handles multi-hit tile', () {
      final state = OnboardingCurricula.getStage(5)!;
      final targetTile = state.board.get(2, 3)!;
      expect(targetTile.segmentCount, equals(3)); // {2, 2, 3}

      // First shot removes a factor 2
      final step1 = step(state, const FireAction(2, 3));
      expect(step1.nextState.board.get(2, 3)!.segmentCount, equals(2));
      expect(step1.nextState.isWon, isFalse);

      // Second shot removes factor 2, leaving factor 3 crystal which pops and clears
      final step2 = step(step1.nextState, const FireAction(2, 3));
      expect(step2.nextState.isWon, isTrue);
    });
  });

  group('DifficultyParams Tests', () {
    test('Active key never exceeds 5 primes (Key cap)', () {
      for (int stage = 1; stage <= 100; stage++) {
        final params = DifficultyParams.forStage(stage);
        expect(params.activeKey.length, lessThanOrEqualTo(5));
        expect(params.maxSegments, inInclusiveRange(2, 5));
        expect(params.fillRatio, inInclusiveRange(0.2, 0.7));
        expect(params.linkBias, inInclusiveRange(0.4, 0.9));
        expect(params.rowInterval, inInclusiveRange(3, 5));
      }
    });

    test('New primes are gradually unlocked with stage progression', () {
      final p1 = DifficultyParams.forStage(1);
      final p10 = DifficultyParams.forStage(10);
      final p20 = DifficultyParams.forStage(20);
      final p30 = DifficultyParams.forStage(30);

      expect(p1.activeKey.length, equals(2)); // Primes 2, 3
      expect(p10.activeKey.length, equals(3)); // Primes 2, 3, 5
      expect(p20.activeKey.length, equals(4)); // Primes 2, 3, 5, 7
      expect(p30.activeKey.length, equals(5)); // 5 primes
    });
  });

  group('LevelBuilder & WitnessSolver Tests', () {
    test('LevelBuilder produces verified solvable levels', () {
      for (int stage = 6; stage <= 15; stage++) {
        final stopwatch = Stopwatch()..start();
        final level = LevelBuilder.buildLevel(
          stage: stage,
          seed: stage * 100,
        );
        stopwatch.stop();

        // Must generate within 500ms performance budget (generous for concurrent test runs)
        expect(stopwatch.elapsedMilliseconds, lessThan(500),
            reason: 'Stage $stage generation exceeded 500ms');

        expect(level.shotQueue, isNotEmpty);
        expect(level.witnessMoves, isNotEmpty);
        expect(
            level.shotBudget, greaterThanOrEqualTo(level.witnessMoves.length));

        // Replay the witness moves and assert 100% victory
        var simState = level.toGameState();
        for (final move in level.witnessMoves) {
          simState = step(simState, move).nextState;
        }

        expect(simState.isWon, isTrue,
            reason: 'Witness solution on stage $stage must clear the board');
      }
    });
  });
}
