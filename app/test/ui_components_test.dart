import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:primal_app/src/ui/animation/board_vfx_manager.dart';
import 'package:primal_app/src/ui/components/cascade_score_card.dart';
import 'package:primal_app/src/ui/components/next_shots_panel.dart';
import 'package:primal_app/src/ui/rendering/fantasy_landscape_painter.dart';

void main() {
  group('UI Components & Aesthetics Tests', () {
    testWidgets('NextShotsPanel renders active orb and queued orbs',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: NextShotsPanel(
              shotQueue: [0, 1, 2], // Primes 2, 3, 5
              isVertical: true,
            ),
          ),
        ),
      );

      expect(find.text('Next Shots'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('CascadeScoreCard renders wave breakdown and chord multiplier',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CascadeScoreCard(
              waveCount: 2,
              waveHistory: [
                (wave: 1, primeIndex: 0, points: 10),
                (wave: 2, primeIndex: 1, points: 15),
              ],
              chordMultiplier: 1.5,
              totalChainScore: 37,
              currentScore: 1240,
            ),
          ),
        ),
      );

      expect(find.text('2-Wave\nCascade!'), findsOneWidget);
      expect(find.text('Wave 1'), findsOneWidget);
      expect(find.text('+10'), findsOneWidget);
      expect(find.text('Wave 2'), findsOneWidget);
      expect(find.text('+15'), findsOneWidget);
      expect(find.text('Chord Bonus'), findsOneWidget);
      expect(find.text('×1.5'), findsOneWidget);
      expect(find.text('37'), findsOneWidget);
    });

    testWidgets(
        'FantasyLandscapePainter renders vector landscape without errors',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomPaint(
              painter: FantasyLandscapePainter(animationPhase: 0.5),
              size: const Size(800, 600),
            ),
          ),
        ),
      );

      final landscapeFinder = find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint && widget.painter is FantasyLandscapePainter,
      );
      expect(landscapeFinder, findsOneWidget);
    });

    test('BoardVfxManager manages projectiles, explosions, and contagion beams',
        () {
      final vfx = BoardVfxManager();
      expect(vfx.hasActiveVfx, isFalse);

      vfx.spawnShotProjectile(targetX: 2, targetY: 3, primeIndex: 0);
      expect(vfx.hasActiveVfx, isTrue);
      expect(vfx.projectiles.length, equals(1));

      vfx.spawnExplosion(x: 2, y: 3, primeIndex: 0);
      expect(vfx.explosions.length, equals(1));

      vfx.spawnContagionBeam(
          sourceX: 2, sourceY: 3, targetX: 3, targetY: 3, primeIndex: 1);
      expect(vfx.contagionBeams.length, equals(1));

      // Update simulation step
      vfx.update(0.05);
      expect(vfx.hasActiveVfx, isTrue);

      // Fast forward past duration
      vfx.update(0.5);
      expect(vfx.hasActiveVfx, isFalse);
    });
  });
}
