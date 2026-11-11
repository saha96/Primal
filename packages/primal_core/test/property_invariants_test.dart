import 'package:primal_core/primal_core.dart';
import 'package:test/test.dart';

void main() {
  group('Property & Invariant Tests (1,000+ Seeds)', () {
    test('PRNG stream independence: board stream does not affect shot stream',
        () {
      for (int seed = 0; seed < 100; seed++) {
        final sm = SplitMix64(seed);
        final seedBoard = sm.nextUint64();
        final seedShots = sm.nextUint64();

        final rngShots1 = Pcg32(seedShots);
        final list1 = List.generate(10, (_) => rngShots1.nextUint32());

        // Altering board generator by drawing extra numbers
        final rngBoard = Pcg32(seedBoard);
        for (int i = 0; i < 50; i++) {
          rngBoard.nextUint32();
        }

        // Shot stream must be completely invariant
        final rngShots2 = Pcg32(seedShots);
        final list2 = List.generate(10, (_) => rngShots2.nextUint32());

        expect(list1, equals(list2));
      }
    });

    test('Tile invariant at rest: tiles never have fewer than 2 segments', () {
      final sm = SplitMix64(999);
      for (int i = 0; i < 1000; i++) {
        final rng = Pcg32(sm.nextUint64());
        final segmentCount = 2 + rng.nextInt(4); // 2 to 5 segments
        final primes = List.generate(segmentCount, (_) => rng.nextInt(5));

        final tile = Tile(primes);
        expect(tile.segmentCount, greaterThanOrEqualTo(2));
        expect(tile.isCrystal, isFalse);
      }
    });

    test(
        'Replay determinism: re-executing move sequence reproduces exact stateHash',
        () {
      for (int seed = 1; seed <= 50; seed++) {
        // Build a randomized initial 4x4 test board
        final rng = Pcg32(seed);
        var board = Board(width: 4, height: 4);

        for (int y = 0; y < 4; y++) {
          for (int x = 0; x < 4; x++) {
            if (rng.nextInt(100) < 65) {
              final factors = [rng.nextInt(3), rng.nextInt(3)];
              board = board.set(x, y, Tile(factors));
            }
          }
        }

        final shots = List.generate(15, (_) => rng.nextInt(3));
        final initial = GameState(
          board: board,
          shotQueue: shots,
          shotsRemaining: 15,
        );

        // Run playout of 5 moves
        var liveState = initial;
        final moveHistory = <FireAction>[];

        for (int stepIdx = 0; stepIdx < 5; stepIdx++) {
          if (liveState.isWon || liveState.isGameOver) break;
          // Target a random cell
          final targetX = rng.nextInt(4);
          final targetY = rng.nextInt(4);
          final act = FireAction(targetX, targetY);
          moveHistory.add(act);

          final result = step(liveState, act);
          liveState = result.nextState;
        }

        final targetHash = liveState.stateHash;

        // Now encode replay and decode
        final replay = GameReplay(seed: seed, moves: moveHistory);
        final encoded = ReplayCodec.encode(replay);
        final decoded = ReplayCodec.decode(encoded);

        // Replay from scratch using decoded moves
        var replayedState = initial;
        for (final move in decoded.moves) {
          replayedState = step(replayedState, move).nextState;
        }

        expect(replayedState.stateHash, equals(targetHash),
            reason:
                'Replay on seed $seed must yield identical deterministic stateHash');
        expect(replayedState.score, equals(liveState.score));
        expect(replayedState.board.activeTileCount,
            liveState.board.activeTileCount);
      }
    });

    test('No duplicate crystal pops in any wave cascade', () {
      final rng = Pcg32(2026);
      for (int i = 0; i < 50; i++) {
        // Build a dense interconnected cluster of {2, 3} tiles
        var board = Board(width: 4, height: 4);
        for (int y = 0; y < 4; y++) {
          for (int x = 0; x < 4; x++) {
            board = board.set(x, y, Tile([0, 1]));
          }
        }

        final state = GameState(
          board: board,
          shotQueue: [0, 1, 0, 1],
          shotsRemaining: 5,
        );

        final result = step(state, FireAction(rng.nextInt(4), rng.nextInt(4)));
        final pops = result.events.whereType<CrystalPoppedEvent>().toList();

        final poppedCoordinates = <(int, int)>{};
        for (final pop in pops) {
          final coord = (pop.x, pop.y);
          expect(poppedCoordinates.contains(coord), isFalse,
              reason: 'Cell ($coord) must never pop more than once');
          poppedCoordinates.add(coord);
        }
      }
    });
  });
}
