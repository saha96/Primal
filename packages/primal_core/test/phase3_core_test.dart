import 'package:primal_core/primal_core.dart';
import 'package:test/test.dart';

void main() {
  group('Phase 3: Weekly Mutation Challenges', () {
    test(
        'WeeklyChallenge generates deterministic mutations and seeds for a date',
        () {
      final date = DateTime.utc(2026, 11, 14); // Saturday of Week 46, 2026
      final challenge1 = WeeklyChallenge.forDate(date);
      final challenge2 = WeeklyChallenge.forDate(date);

      expect(challenge1.weekId, equals(challenge2.weekId));
      expect(challenge1.mutation, equals(challenge2.mutation));
      expect(challenge1.seed, equals(challenge2.seed));
      expect(challenge1.weekNumber, inInclusiveRange(1, 53));
    });

    test(
        'WeeklyChallenge timeRemaining returns positive duration until next week',
        () {
      final date = DateTime.utc(2026, 11, 14, 12, 0); // Saturday
      final challenge = WeeklyChallenge.forDate(date);
      final remaining = challenge.timeRemaining(date);

      expect(remaining.isNegative, isFalse);
      expect(remaining.inHours, greaterThan(0));
      expect(remaining.inDays, lessThanOrEqualTo(7));
    });

    test('WeeklyMutation metadata has non-empty titles and badges', () {
      for (final m in WeeklyMutation.values) {
        expect(m.title, isNotEmpty);
        expect(m.badge, isNotEmpty);
        expect(m.description, isNotEmpty);
      }
    });

    test(
        'Echo Chamber mutation strips up to 2 matching factors on neighbor hits',
        () {
      // Board with a 2-segment tile at (0, 0) [primes 0, 1] and neighbor at (1, 0) with two 1s [1, 1]
      final board = Board(width: 3, height: 3)
          .set(0, 0, Tile(const [0, 1])) // 2 * 3. Hitting 0 blooms crystal 1!
          .set(1, 0, Tile(const [1, 1])) // 3 * 3. Neighbor has two 1s.
          .set(
              2,
              2,
              Tile(const [
                2,
                2
              ])); // Distant tile so endless wave doesn't immediately respawn

      final state = GameState(
        board: board,
        shotQueue: const [0],
        mode: GameMode.weekly,
        activeMutation: WeeklyMutation.echoChamber,
      );

      final result = step(state, const FireAction(0, 0));
      // Crystal 1 bursts in wave 1; with Echo Chamber, neighbor at (1, 0) has both 1s stripped!
      final neighborAfter = result.nextState.board.get(1, 0);
      expect(neighborAfter, isNull); // Emptied because both factors stripped
    });

    test(
        'Overdrive Frenzy mutation charges fever at 0.30 per wave and grants 8 moves',
        () {
      // Board setup where a pop triggers a cascade
      final board = Board(width: 3, height: 3)
          .set(0, 0, Tile(const [0, 1])) // 2 * 3
          .set(1, 0, Tile(const [1, 2])); // 3 * 5

      final state = GameState(
        board: board,
        shotQueue: const [0],
        mode: GameMode.weekly,
        activeMutation: WeeklyMutation.overdriveFrenzy,
        feverMeter: 0.8, // Almost charged
      );

      final result = step(state, const FireAction(0, 0));
      // Overdrive Frenzy should activate fever and grant 8 moves
      expect(result.nextState.isFeverActive, isTrue);
      expect(result.nextState.feverRemainingMoves, equals(8));
    });
  });

  group('Phase 3: Sawtooth Pity Assist Engine', () {
    test('PityEngine tracks losses and assigns correct PityTier', () {
      final engine = PityEngine();
      expect(engine.getPityTier(5), equals(PityTier.none));

      engine.recordLoss(5);
      expect(engine.getPityTier(5), equals(PityTier.none));

      engine.recordLoss(5);
      expect(engine.getPityTier(5), equals(PityTier.hint));

      engine.recordLoss(5);
      expect(engine.getPityTier(5), equals(PityTier.bonusAmmo));

      // Winning resets sawtooth counter back to 0
      engine.recordWin(5);
      expect(engine.getPityTier(5), equals(PityTier.none));
      expect(engine.getLossCount(5), equals(0));
    });

    test('findBestOpeningMove identifies highest scoring cascade opening', () {
      final engine = PityEngine();

      // Board where (0, 0) is a 2-factor tile with prime 0, and neighbor (1, 0) contains survivor
      final board = Board(width: 3, height: 3)
          .set(0, 0, Tile(const [0, 1])) // 2 * 3
          .set(1, 0, Tile(const [1, 2])) // 3 * 5
          .set(2, 2, Tile(const [0, 3, 3])); // Deep composite

      final best =
          engine.findBestOpeningMove(board, 0); // Armed with prime 0 (2)
      expect(best, isNotNull);
      expect(best!.$1, equals(0));
      expect(best.$2, equals(0));
    });
  });

  group('Phase 3: Endless 2.0 Weekly Modifiers', () {
    test('Glacial Frost mutation spawns ice shields in top row', () {
      final rng = Pcg32(999);
      final board = Board(width: 6, height: 8).set(0, 5, Tile(const [0, 1]));

      final (shifted, crossed) = EndlessEngine.shiftAndSpawnSynergisticRow(
        board: board,
        activeKey: const [0, 1, 2, 3],
        shotQueue: const [0, 1, 2],
        rng: rng,
        mutation: WeeklyMutation.glacialFrost,
      );

      expect(crossed, isFalse);
      // Some tiles should have iceLayers == 1
      final frozenTiles = shifted.activeTiles.where((t) => t.isFrozen);
      expect(frozenTiles, isNotEmpty);
    });

    test('Prime 7 Rush boosts prime 7 weights in demand bag', () {
      final rng = Pcg32(42);
      // Board containing primes 0 and 3 (where 3 is prime 7)
      final board = Board(width: 4, height: 4)
          .set(0, 0, Tile(const [0]))
          .set(1, 0, Tile(const [3]));

      int prime7Picks = 0;
      for (int i = 0; i < 50; i++) {
        final pick = EndlessEngine.nextDemandWeightedShot(
          board: board,
          activeKey: const [0, 1, 2, 3],
          rng: rng,
          mutation: WeeklyMutation.prime7Rush,
        );
        if (pick == 3) prime7Picks++;
      }

      // Prime 7 should be heavily favored over prime 0 due to 3x multiplier
      expect(prime7Picks, greaterThan(25));
    });
  });
}
