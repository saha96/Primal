import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/primal_colors.dart';
import '../animation/board_vfx_manager.dart';

/// CustomPainter rendering live visual effects:
/// 1. Flying shot comet projectiles
/// 2. Crystalline detonations with expanding shockwaves and tumbling diamond shards
/// 3. Contagion shockwave beams propagating domino reactions to neighboring tiles
class BoardVfxPainter extends CustomPainter {
  final List<ProjectileVfx> projectiles;
  final List<ExplosionVfx> explosions;
  final List<ContagionBeamVfx> contagionBeams;
  final int boardWidth;
  final int boardHeight;

  BoardVfxPainter({
    required this.projectiles,
    required this.explosions,
    required this.contagionBeams,
    required this.boardWidth,
    required this.boardHeight,
  });

  Offset _getCellCenter(int x, int y, Size size) {
    const cellSpacing = 6.0;
    final totalSpacingX = cellSpacing * (boardWidth - 1);
    final totalSpacingY = cellSpacing * (boardHeight - 1);
    final cellWidth = (size.width - totalSpacingX) / boardWidth;
    final cellHeight = (size.height - totalSpacingY) / boardHeight;
    final cellSize = cellWidth < cellHeight ? cellWidth : cellHeight;
    final offsetX = (size.width - (cellSize * boardWidth + totalSpacingX)) / 2;
    final offsetY =
        (size.height - (cellSize * boardHeight + totalSpacingY)) / 2;

    return Offset(
      offsetX + x * (cellSize + cellSpacing) + cellSize / 2,
      offsetY + y * (cellSize + cellSpacing) + cellSize / 2,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (boardWidth <= 0 || boardHeight <= 0) return;

    // 1. Draw Contagion Beams (propagating domino reactions between neighbors)
    for (final beam in contagionBeams) {
      final sourcePos = _getCellCenter(beam.sourceX, beam.sourceY, size);
      final targetPos = _getCellCenter(beam.targetX, beam.targetY, size);
      _drawContagionBeam(canvas, sourcePos, targetPos, beam);
    }

    // 2. Draw Flying Projectiles (from bottom launcher to target tile)
    for (final p in projectiles) {
      final targetPos = _getCellCenter(p.targetX, p.targetY, size);
      final startPos = Offset(targetPos.dx, size.height + 40);
      _drawProjectile(canvas, startPos, targetPos, p);
    }

    // 3. Draw Detonations (explosions, shockwaves, crystal shards)
    for (final e in explosions) {
      final center = _getCellCenter(e.x, e.y, size);
      _drawExplosion(canvas, center, e);
    }
  }

  void _drawContagionBeam(
    Canvas canvas,
    Offset source,
    Offset target,
    ContagionBeamVfx beam,
  ) {
    final t = beam.progress.clamp(0.0, 1.0);
    final color = PrimalColors.getPrimeColor(beam.primeIndex);
    final lightColor = PrimalColors.getPrimeLightTint(beam.primeIndex);

    final currentEnd = Offset.lerp(source, target, t)!;
    final delta = target - source;
    final dist = delta.distance;
    final perp = dist > 0
        ? Offset(-delta.dy / dist, delta.dx / dist)
        : const Offset(0, 1);

    // Multi-segment electric lightning path
    final beamPath = Path();
    beamPath.moveTo(source.dx, source.dy);
    const int segments = 12;
    for (int i = 1; i <= segments; i++) {
      final frac = (i / segments) * t;
      final straight = Offset.lerp(source, target, frac)!;
      if (i == segments) {
        beamPath.lineTo(currentEnd.dx, currentEnd.dy);
      } else {
        // High-frequency harmonic electric jitter
        final harmonic =
            math.sin(frac * math.pi * 6 + t * 14.0) * 10.0 * (1.0 - frac * 0.4);
        beamPath.lineTo(
          straight.dx + perp.dx * harmonic,
          straight.dy + perp.dy * harmonic,
        );
      }
    }

    // Layer 1: Broad neon plasma field
    final glowPaint = Paint()
      ..color = color.withAlpha(((1.0 - t * 0.3) * 230).toInt())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawPath(beamPath, glowPaint);

    // Layer 2: Electric laser mid-beam
    final midPaint = Paint()
      ..color = lightColor.withAlpha(((1.0 - t * 0.2) * 255).toInt())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawPath(beamPath, midPaint);

    // Layer 3: Ultra-bright white lightning core
    final corePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(beamPath, corePaint);

    // Front energy head: Diamond plasma bullet
    final headGlow = Paint()
      ..color = color.withAlpha(240)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(currentEnd, 9.0, headGlow);

    final headCore = Paint()..color = Colors.white;
    canvas.drawCircle(currentEnd, 4.5, headCore);

    // Impact ripples at target when beam arrives (t >= 0.38)
    if (t > 0.38) {
      final rippleT = (t - 0.38) / 0.62;
      final rippleRadius = 8.0 + rippleT * 38.0;
      final ripplePaint = Paint()
        ..color = color.withAlpha(((1.0 - rippleT) * 255).toInt())
        ..style = PaintingStyle.stroke
        ..strokeWidth = (3.0 * (1.0 - rippleT)).clamp(0.8, 3.0);
      canvas.drawCircle(target, rippleRadius, ripplePaint);

      final innerRippleRadius = 4.0 + rippleT * 22.0;
      final innerRipplePaint = Paint()
        ..color = Colors.white.withAlpha(((1.0 - rippleT) * 200).toInt())
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(target, innerRippleRadius, innerRipplePaint);
    }
  }

  void _drawProjectile(
    Canvas canvas,
    Offset start,
    Offset target,
    ProjectileVfx p,
  ) {
    final t = p.progress.clamp(0.0, 1.0);
    // Smooth cubic acceleration
    final easedT = t * t * (3.0 - 2.0 * t);
    final color = PrimalColors.getPrimeColor(p.primeIndex);
    final lightColor = PrimalColors.getPrimeLightTint(p.primeIndex);

    // Arc trajectory with subtle lateral curve
    final curveOffset =
        (target.dx - start.dx).sign * 14.0 * math.sin(easedT * math.pi);
    final straightPos = Offset.lerp(start, target, easedT)!;
    final currentPos = Offset(straightPos.dx + curveOffset, straightPos.dy);

    // Stardust trail
    for (int i = 1; i <= 5; i++) {
      final trailFraction = (easedT - (i * 0.05)).clamp(0.0, 1.0);
      final trailStraight = Offset.lerp(start, target, trailFraction)!;
      final trailOffset = (target.dx - start.dx).sign *
          14.0 *
          math.sin(trailFraction * math.pi);
      final trailPos = Offset(trailStraight.dx + trailOffset, trailStraight.dy);
      final trailAlpha = ((1.0 - i / 5.0) * 160).toInt();

      final trailPaint = Paint()
        ..color = color.withAlpha(trailAlpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawCircle(trailPos, 7.0 - (i * 1.0), trailPaint);
    }

    // Outer neon halo
    final glowPaint = Paint()
      ..color = color.withAlpha(230)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(currentPos, 13.0, glowPaint);

    // Core projectile orb
    final corePaint = Paint()
      ..color = lightColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(currentPos, 7.5, corePaint);

    // White center sparkle
    final starPaint = Paint()..color = Colors.white;
    canvas.drawCircle(currentPos, 3.5, starPaint);
  }

  void _drawExplosion(Canvas canvas, Offset center, ExplosionVfx e) {
    final t = e.progress.clamp(0.0, 1.0);
    final color = PrimalColors.getPrimeColor(e.primeIndex);
    final lightColor = PrimalColors.getPrimeLightTint(e.primeIndex);
    final alpha = (1.0 - t).clamp(0.0, 1.0);

    // 1. Triple expanding shockwave rings
    // Primary sharp ring
    final shockRadius1 = 8.0 + math.pow(t, 0.58) * 52.0;
    final shockPaint1 = Paint()
      ..color = color.withAlpha((alpha * 255).toInt())
      ..style = PaintingStyle.stroke
      ..strokeWidth = (4.0 * (1.0 - t)).clamp(1.2, 4.0)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(center, shockRadius1, shockPaint1);

    // Secondary softer outer ring
    final shockRadius2 = 14.0 + math.pow(t, 0.45) * 74.0;
    final shockPaint2 = Paint()
      ..color = lightColor.withAlpha((alpha * 170).toInt())
      ..style = PaintingStyle.stroke
      ..strokeWidth = (2.5 * (1.0 - t)).clamp(0.8, 2.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(center, shockRadius2, shockPaint2);

    // Tertiary atmospheric ripple
    final shockRadius3 = 18.0 + math.pow(t, 0.35) * 96.0;
    final shockPaint3 = Paint()
      ..color = Colors.white.withAlpha((alpha * 90).toInt())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, shockRadius3, shockPaint3);

    // 2. Central 8-Point Supernova Starburst Flare
    if (t < 0.38) {
      final flashT = t / 0.38;
      final flashLength = 28.0 * (1.0 - flashT);
      final diagLength = flashLength * 0.707;
      final flashPaint = Paint()
        ..color = Colors.white.withAlpha(((1.0 - flashT) * 255).toInt())
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      // Cardinal axes
      canvas.drawLine(
        Offset(center.dx - flashLength, center.dy),
        Offset(center.dx + flashLength, center.dy),
        flashPaint,
      );
      canvas.drawLine(
        Offset(center.dx, center.dy - flashLength),
        Offset(center.dx, center.dy + flashLength),
        flashPaint,
      );
      // Diagonal axes
      canvas.drawLine(
        Offset(center.dx - diagLength, center.dy - diagLength),
        Offset(center.dx + diagLength, center.dy + diagLength),
        flashPaint,
      );
      canvas.drawLine(
        Offset(center.dx - diagLength, center.dy + diagLength),
        Offset(center.dx + diagLength, center.dy - diagLength),
        flashPaint,
      );
    }

    // 3. Faceted Diamond Crystal Shards
    for (final shard in e.shards) {
      final shardPos = Offset(
        center.dx + shard.vx * t,
        center.dy +
            shard.vy * t +
            30.0 * t * t, // natural gravity parabolic arc
      );
      final currentRotation = shard.baseRotation + shard.rotSpeed * t;
      final shardSize = shard.size * (1.0 - t * 0.35);

      canvas.save();
      canvas.translate(shardPos.dx, shardPos.dy);
      canvas.rotate(currentRotation);

      final shardPath = Path();
      shardPath.moveTo(0, -shardSize);
      shardPath.lineTo(shardSize * 0.7, 0);
      shardPath.lineTo(0, shardSize);
      shardPath.lineTo(-shardSize * 0.7, 0);
      shardPath.close();

      final shardFill = Paint()
        ..color = lightColor.withAlpha((alpha * 240).toInt())
        ..style = PaintingStyle.fill;
      canvas.drawPath(shardPath, shardFill);

      final shardBorder = Paint()
        ..color = Colors.white.withAlpha((alpha * 255).toInt())
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawPath(shardPath, shardBorder);

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant BoardVfxPainter oldDelegate) {
    return true; // Live animating particle layer
  }
}
