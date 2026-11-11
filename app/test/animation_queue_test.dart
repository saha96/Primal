import 'package:flutter_test/flutter_test.dart';
import 'package:primal_app/src/ui/animation/animation_queue.dart';
import 'package:primal_core/primal_core.dart';

void main() {
  group('AnimationQueue Tests', () {
    test('Reduced motion mode dispatches all events immediately', () async {
      final dispatched = <GameEvent>[];
      bool completed = false;

      final queue = AnimationQueue(
        reducedMotion: true,
        onEvent: (e) => dispatched.add(e),
        onComplete: () => completed = true,
      );

      final events = <GameEvent>[
        const ShotFiredEvent(primeIndex: 0, targetX: 1, targetY: 1),
        const TileDividedEvent(
          x: 1,
          y: 1,
          removedPrimeIndex: 0,
          remainingSegments: 1,
          wave: 0,
        ),
        const WaveStartedEvent(1),
        const CrystalPoppedEvent(
          x: 1,
          y: 1,
          primeIndex: 1,
          wave: 1,
          scoreAwarded: 20,
        ),
      ];

      await queue.processEvents(events);

      expect(completed, isTrue);
      expect(dispatched.length, equals(4));
    });

    test('Empty events list triggers onComplete immediately', () async {
      bool completed = false;

      final queue = AnimationQueue(
        onEvent: (_) {},
        onComplete: () => completed = true,
      );

      await queue.processEvents([]);
      expect(completed, isTrue);
    });
  });
}
