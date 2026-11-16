import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:primal_app/src/ui/animation/board_vfx_manager.dart';
import 'package:primal_app/src/ui/rendering/realm_background_painter.dart';

void main() {
  group('Laser Aiming & VFX Tests', () {
    test('BoardVfxManager updates, validates, and clears aim targets', () {
      final vfx = BoardVfxManager();

      expect(vfx.hasActiveAim, isFalse);
      expect(vfx.isTargetValid, isFalse);

      // Aim at valid cell
      vfx.updateAim(targetX: 2, targetY: 3, isValid: true, primeIndex: 0);
      expect(vfx.hasActiveAim, isTrue);
      expect(vfx.targetedX, equals(2));
      expect(vfx.targetedY, equals(3));
      expect(vfx.isTargetValid, isTrue);
      expect(vfx.targetedPrimeIndex, equals(0));

      // Aim at invalid cell
      vfx.updateAim(targetX: 1, targetY: 1, isValid: false, primeIndex: 1);
      expect(vfx.hasActiveAim, isTrue);
      expect(vfx.isTargetValid, isFalse);

      // Clear aim
      vfx.clearAim();
      expect(vfx.hasActiveAim, isFalse);
      expect(vfx.targetedX, isNull);
      expect(vfx.targetedY, isNull);
    });

    test('BoardVfxManager triggers laser shot pulse and decays over time', () {
      final vfx = BoardVfxManager();

      vfx.triggerLaserShot(targetX: 3, targetY: 4, primeIndex: 2);
      expect(vfx.laserPulse, equals(1.0));
      expect(vfx.projectiles.length, equals(1));
      expect(vfx.hasActiveVfx, isTrue);

      // Advance 100ms
      vfx.update(0.10);
      expect(vfx.laserPulse, lessThan(1.0));
      expect(vfx.laserPulse, greaterThan(0.0));

      // Advance past duration (~160ms total)
      vfx.update(0.15);
      expect(vfx.laserPulse, equals(0.0));
    });

    test('BlastWaveVfx scales with wave number', () {
      final vfx = BoardVfxManager();

      vfx.spawnBlastWave(x: 2, y: 2, primeIndex: 1, wave: 3, maxRadius: 1.8);
      expect(vfx.blastWaves.length, equals(1));
      expect(vfx.blastWaves.first.wave, equals(3));
      expect(vfx.blastWaves.first.maxRadius, equals(1.8));

      vfx.update(0.20);
      expect(vfx.blastWaves.first.progress, greaterThan(0.0));
      expect(vfx.blastWaves.first.isFinished, isFalse);

      // Past 380ms
      vfx.update(0.30);
      expect(vfx.blastWaves.isEmpty, isTrue);
    });
  });

  group('RealmBackgroundPainter Tests', () {
    test(
        'RealmPalette.lerpPalettes interpolates accurately across all 4 realms',
        () {
      // Exactly Realm 1 (progress = 0.0)
      final p0 = RealmPalette.lerpPalettes(0.0);
      expect(p0.skyTop, equals(RealmPalette.palettes[0].skyTop));
      expect(p0.environmentName, equals('Valley of Genesis'));

      // Midpoint between Realm 1 and Realm 2 (progress = 0.5)
      final pMid = RealmPalette.lerpPalettes(0.5);
      expect(
        pMid.skyTop,
        equals(Color.lerp(
          RealmPalette.palettes[0].skyTop,
          RealmPalette.palettes[1].skyTop,
          0.5,
        )),
      );

      // Exactly Realm 2 (progress = 1.0)
      final p1 = RealmPalette.lerpPalettes(1.0);
      expect(p1.skyTop, equals(RealmPalette.palettes[1].skyTop));
      expect(p1.environmentName, equals('Prismatic Canopy'));

      // Exactly Realm 3 (progress = 2.0)
      final p2 = RealmPalette.lerpPalettes(2.0);
      expect(p2.skyTop, equals(RealmPalette.palettes[2].skyTop));
      expect(p2.environmentName, equals('Resonant Spires'));

      // Exactly Realm 4 (progress = 3.0)
      final p3 = RealmPalette.lerpPalettes(3.0);
      expect(p3.skyTop, equals(RealmPalette.palettes[3].skyTop));
      expect(p3.environmentName, equals('Celestial Zenith'));
    });

    testWidgets('RealmBackgroundPainter paints without errors', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomPaint(
              size: const Size(400, 800),
              painter: const RealmBackgroundPainter(
                realmProgress: 1.5,
                scrollOffset: 300.0,
                animationPhase: 0.35,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(CustomPaint), findsWidgets);
    });
  });
}
