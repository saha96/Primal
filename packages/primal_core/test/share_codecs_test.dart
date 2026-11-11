import 'package:primal_core/primal_core.dart';
import 'package:test/test.dart';

void main() {
  group('SkylineFormatter Tests', () {
    test('Skyline formats correctly for daily puzzle', () {
      final text = SkylineFormatter.format(
        dailyNumber: 318,
        shotsUsed: 8,
        shotBudget: 9,
        peakChain: 9,
        waveDepths: [1, 2, 0, 4, 1, 7, 3, 9],
        cleared: true,
        streak: 14,
      );

      expect(text, contains('PRIMAL Daily #318 · 8/9 shots · peak ⛓️9'));
      expect(text, contains('Cleared ✅ · streak 🔥14'));
      expect(text, contains(' ▂ ▄ ▇▃█'));
    });
  });

  group('FingerprintFormatter Tests', () {
    test('Fingerprint generates 6x8 grid with correct colors', () {
      final pops = <(int, int), int>{
        (0, 0): 1, // 🟦
        (1, 0): 2, // 🟩
        (2, 0): 4, // 🟨
        (3, 0): 6, // 🟧
        (4, 0): 8, // 🟥
      };

      final output = FingerprintFormatter.format(
        width: 6,
        height: 8,
        popWaves: pops,
      );

      final lines = output.split('\n');
      expect(lines.length, equals(8));
      expect(lines[0], equals('🟦🟩🟨🟧🟥⬛'));
      expect(lines[1], equals('⬛⬛⬛⬛⬛⬛'));
    });
  });

  group('ReplayCodec Tests', () {
    test('Replay round-trip encode and decode preserves seed and moves', () {
      const original = GameReplay(
        seed: 0xCAFEBABE,
        moves: [
          FireAction(0, 0),
          FireAction(5, 7),
          FireAction(3, 4),
          FireAction(2, 1),
        ],
      );

      final encoded = ReplayCodec.encode(original);
      expect(encoded, isNotEmpty);
      expect(encoded.contains('-'), isTrue,
          reason: 'Must be formatted with hyphens');

      final decoded = ReplayCodec.decode(encoded);
      expect(decoded.seed, equals(original.seed));
      expect(decoded.moves.length, equals(original.moves.length));

      for (int i = 0; i < original.moves.length; i++) {
        expect(decoded.moves[i].x, equals(original.moves[i].x));
        expect(decoded.moves[i].y, equals(original.moves[i].y));
      }
    });

    test('ReplayCodec handles empty move list', () {
      const original = GameReplay(seed: 12345, moves: []);
      final encoded = ReplayCodec.encode(original);
      final decoded = ReplayCodec.decode(encoded);

      expect(decoded.seed, equals(12345));
      expect(decoded.moves, isEmpty);
    });
  });
}
