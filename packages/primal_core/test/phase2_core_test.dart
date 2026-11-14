import 'package:primal_core/primal_core.dart';
import 'package:test/test.dart';

void main() {
  group('Phase 2 Core Mechanics Tests', () {
    test('EndlessEngine: Demand-Weighted Bag draws primes present on the board',
        () {
      // Board with only Primes 2 (idx 0) and 3 (idx 1)
      var board = Board(width: 6, height: 8);
      board = board.set(0, 0, Tile(const [0, 1])); // 6 (2 * 3)
      board = board.set(1, 0, Tile(const [0, 0])); // 4 (2 * 2)

      final rng = Pcg32(12345);
      final activeKey = const [0, 1, 2, 3];

      final sampleShots = List.generate(
        30,
        (_) => EndlessEngine.nextDemandWeightedShot(
          board: board,
          activeKey: activeKey,
          rng: rng,
        ),
      );

      // Should only draw primes 0 and 1 (or wildcard -1 if triggered)
      for (final shot in sampleShots) {
        expect(shot == 0 || shot == 1 || shot == PrimePool.prismWildcardIndex,
            isTrue);
      }
    });

    test('EndlessEngine: shiftAndSpawnSynergisticRow guarantees valid play',
        () {
      var board = Board(width: 6, height: 8);
      board = board.set(0, 3, Tile(const [0, 1]));
      board = board.set(1, 3, Tile(const [1, 2]));

      final rng = Pcg32(999);
      final activeKey = const [0, 1, 2, 3];
      final shotQueue = [0, 1, 2];

      final (shifted, crossed) = EndlessEngine.shiftAndSpawnSynergisticRow(
        board: board,
        activeKey: activeKey,
        shotQueue: shotQueue,
        rng: rng,
      );

      expect(crossed, isFalse);
      // Row 4 should have the shifted tiles
      expect(shifted.get(0, 4), isNotNull);
      expect(shifted.get(1, 4), isNotNull);
      // Row 0 should have new tiles
      expect(shifted.hasTile(0, 0) || shifted.hasTile(1, 0), isTrue);
    });

    test(
        'Neon Fever Overdrive: Charges, activates at 100%, and awards 2x score',
        () {
      // Setup a board that causes a domino wave
      var board = Board(width: 6, height: 8);
      // Tile at (0, 0) is 2-segment [0, 0]. Shooting prime 0 reduces it to crystal [0] which blooms and pops!
      board = board.set(0, 0, Tile(const [0, 0]));

      var state = GameState(
        board: board,
        shotQueue: const [0, 0, 0],
        feverMeter: 0.90, // Nearly full
        isFeverActive: false,
      );

      final result = step(state, const FireAction(0, 0));
      final nextState = result.nextState;

      // Fever meter should hit 1.0 and activate Fever Overdrive
      expect(nextState.isFeverActive, isTrue);
      expect(nextState.feverRemainingMoves, equals(5));
      expect(result.events.any((e) => e is FeverActivatedEvent), isTrue);

      // In next shot during fever, score multiplier is 2x
      var feverBoard = Board(width: 6, height: 8);
      feverBoard = feverBoard.set(0, 0, Tile(const [0, 0]));
      var activeFeverState = nextState.copyWith(
        board: feverBoard,
        shotQueue: const [0, 0],
        isWon: false,
      );

      final feverResult = step(activeFeverState, const FireAction(0, 0));
      // Base score for prime 0 wave 1 is 10, doubled by fever = 20
      final poppedEvent =
          feverResult.events.whereType<CrystalPoppedEvent>().firstOrNull;
      expect(poppedEvent, isNotNull);
      expect(poppedEvent!.scoreAwarded, equals(20));
      expect(feverResult.nextState.feverRemainingMoves, equals(4));
    });

    test('PrimeCodex: Lookup by value returns correct mathematical definitions',
        () {
      final twelve = PrimeCodex.findByValue(12);
      expect(twelve, isNotNull);
      expect(twelve!.title, equals('The Cosmic Zodiac'));
      expect(twelve.formula, equals('2 × 2 × 3'));
      expect(twelve.primeIndices, equals([0, 0, 1]));

      final thirty = PrimeCodex.findByValue(30);
      expect(thirty, isNotNull);
      expect(thirty!.title, equals('The Tri-Primal Harmony'));
      expect(thirty.formula, equals('2 × 3 × 5'));

      final primorial = PrimeCodex.findByValue(210);
      expect(primorial, isNotNull);
      expect(primorial!.title, equals('The Primal Sovereign'));
      expect(primorial.formula, equals('2 × 3 × 5 × 7'));
    });
  });
}
