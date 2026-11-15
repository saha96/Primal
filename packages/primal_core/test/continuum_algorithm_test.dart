import 'package:primal_core/primal_core.dart';
import 'package:test/test.dart';

void main() {
  group('Continuum (Endless) Mode Algorithm Tests', () {
    test('generateFullBoard produces 100% occupied synergistic grid', () {
      final board = EndlessEngine.generateFullBoard(
        seed: 42,
        width: 6,
        height: 8,
        wave: 1,
      );

      expect(board.tileCount, equals(48));
      for (int y = 0; y < 8; y++) {
        for (int x = 0; x < 6; x++) {
          final tile = board.get(x, y);
          expect(tile, isNotNull);
          expect(tile!.primeIndices.length, greaterThanOrEqualTo(2));
          // Wave 1 uses primes 2, 3, 5 (indices 0, 1, 2)
          for (final p in tile.primeIndices) {
            expect(p, inInclusiveRange(0, 2));
          }
        }
      }
    });

    test('generateFullBoard scales difficulty at higher waves', () {
      final boardWave6 = EndlessEngine.generateFullBoard(
        seed: 99,
        width: 6,
        height: 8,
        wave: 6,
      );

      expect(boardWave6.tileCount, equals(48));
      final allPrimes = <int>{};
      for (final t in boardWave6.activeTiles) {
        allPrimes.addAll(t.primeIndices);
      }
      // Wave 6 introduces Prime 7 (idx 3) or Prime 11 (idx 4)
      expect(allPrimes.any((p) => p >= 3), isTrue);
    });

    test(
        'applyGravityAndRefillFromTop drops surviving tiles and fills from top',
        () {
      // Board with tiles at bottom and gaps
      var board = Board(width: 4, height: 4);
      // In column 0, place a tile at y = 0 and clear y = 1..3
      board = board.set(0, 0, Tile(const [0, 1]));

      final (refilledBoard, newCells) =
          EndlessEngine.applyGravityAndRefillFromTop(
        board: board,
        shotQueue: const [0, 1],
        score: 500,
        movesPlayed: 5,
        rng: Pcg32(12345),
      );

      // Total tiles in column 0 must now be 4 (fully refilled)
      for (int y = 0; y < 4; y++) {
        expect(refilledBoard.get(0, y), isNotNull);
      }
      // The surviving tile dropped from y = 0 down to bottom y = 3
      expect(refilledBoard.get(0, 3)?.primeIndices, equals(const [0, 1]));
      // Empty spaces at y = 0, 1, 2 were refilled
      expect(newCells.contains((0, 0)), isTrue);
      expect(newCells.contains((0, 1)), isTrue);
      expect(newCells.contains((0, 2)), isTrue);
    });

    test('calculateEndlessShotReplenishment enforces skill-based survival', () {
      // Unproductive move: costs 1 shot
      var shots = EndlessEngine.calculateEndlessShotReplenishment(
        currentShots: 10,
        waveMax: 0,
        poppedTileCount: 0,
        isFeverActive: false,
      );
      expect(shots, equals(9));

      // Single pop: breaks even (costs 1, refunds 1)
      shots = EndlessEngine.calculateEndlessShotReplenishment(
        currentShots: 10,
        waveMax: 1,
        poppedTileCount: 1,
        isFeverActive: false,
      );
      expect(shots, equals(10));

      // 2-wave combo: net +1 shot
      shots = EndlessEngine.calculateEndlessShotReplenishment(
        currentShots: 10,
        waveMax: 2,
        poppedTileCount: 2,
        isFeverActive: false,
      );
      expect(shots, equals(11));

      // 3-wave overdrive cascade: net +3 shots
      shots = EndlessEngine.calculateEndlessShotReplenishment(
        currentShots: 10,
        waveMax: 3,
        poppedTileCount: 4,
        isFeverActive: true,
      );
      expect(shots, equals(13));

      // Depletion to zero leads to loss
      shots = EndlessEngine.calculateEndlessShotReplenishment(
        currentShots: 1,
        waveMax: 0,
        poppedTileCount: 0,
        isFeverActive: false,
      );
      expect(shots, equals(0));
    });

    test('isBoardDeadlocked detects unplayable grids accurately', () {
      var board = Board(width: 2, height: 2);
      // Board only contains prime 5 (idx 2)
      board = board.set(0, 0, Tile(const [2, 2]));

      // Queue with primes 2 and 3 cannot hit prime 5
      expect(
        EndlessEngine.isBoardDeadlocked(
          board: board,
          shotQueue: const [0, 1],
        ),
        isTrue,
      );

      // Queue containing prime 5 or a wildcard is not deadlocked
      expect(
        EndlessEngine.isBoardDeadlocked(
          board: board,
          shotQueue: const [0, 2],
        ),
        isFalse,
      );

      expect(
        EndlessEngine.isBoardDeadlocked(
          board: board,
          shotQueue: const [PrimePool.prismWildcardIndex],
        ),
        isFalse,
      );
    });
  });
}
