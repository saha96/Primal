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

    // Outer neon glow beam
    final glowPaint = Paint()
      ..color = color.withAlpha(((1.0 - t * 0.4) * 200).toInt())
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawLine(source, currentEnd, glowPaint);

    // Inner bright laser core
    final corePaint = Paint()
      ..color = Colors.white.withAlpha(((1.0 - t * 0.3) * 255).toInt())
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(source, currentEnd, corePaint);

    // Front energy head
    final headPaint = Paint()
      ..color = lightColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(currentEnd, 6.0, headPaint);

    // Impact ripple at target when beam arrives
    if (t > 0.5) {
      final rippleT = (t - 0.5) / 0.5;
      final rippleRadius = 6.0 + rippleT * 24.0;
      final ripplePaint = Paint()
        ..color = color.withAlpha(((1.0 - rippleT) * 220).toInt())
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2;
      canvas.drawCircle(target, rippleRadius, ripplePaint);
    }
  }

  void _drawProjectile(
    Canvas canvas,
    Offset start,
    Offset target,
    ProjectileVfx p,
  ) {
    final t = p.progress.clamp(0.0, 1.0);
    final color = PrimalColors.getPrimeColor(p.primeIndex);
    final lightColor = PrimalColors.getPrimeLightTint(p.primeIndex);

    final currentPos = Offset.lerp(start, target, t)!;

    // Comet tail trailing behind current position
    final tailT = (t - 0.28).clamp(0.0, 1.0);
    final tailPos = Offset.lerp(start, target, tailT)!;

    final tailPaint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.transparent, color],
      ).createShader(Rect.fromPoints(tailPos, currentPos))
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(tailPos, currentPos, tailPaint);

    // Outer neon halo
    final glowPaint = Paint()
      ..color = color.withAlpha(220)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(currentPos, 11.0, glowPaint);

    // Core projectile orb
    final corePaint = Paint()
      ..color = lightColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(currentPos, 6.5, corePaint);

    // White center sparkle
    final starPaint = Paint()..color = Colors.white;
    canvas.drawCircle(currentPos, 3.0, starPaint);
  }

  void _drawExplosion(Canvas canvas, Offset center, ExplosionVfx e) {
    final t = e.progress.clamp(0.0, 1.0);
    final color = PrimalColors.getPrimeColor(e.primeIndex);
    final lightColor = PrimalColors.getPrimeLightTint(e.primeIndex);
    final alpha = (1.0 - t).clamp(0.0, 1.0);

    // 1. Expanding shockwave ring
    final shockRadius = 8.0 + t * 42.0;
    final shockPaint = Paint()
      ..color = color.withAlpha((alpha * 240).toInt())
      ..style = PaintingStyle.stroke
      ..strokeWidth = (3.5 * (1.0 - t)).clamp(1.0, 3.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(center, shockRadius, shockPaint);

    // 2. Central starburst flash
    if (t < 0.4) {
      final flashT = t / 0.4;
      final flashRadius = 18.0 * (1.0 - flashT);
      final flashPaint = Paint()
        ..color = Colors.white.withAlpha(((1.0 - flashT) * 255).toInt())
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(center, flashRadius, flashPaint);
    }

    // 3. Faceted Diamond Crystal Shards
    for (final shard in e.shards) {
      final shardPos = Offset(
        center.dx + shard.vx * t,
        center.dy + shard.vy * t + 25.0 * t * t, // slight gravity drop
      );
      final currentRotation = shard.baseRotation + shard.rotSpeed * t;
      final shardSize = shard.size * (1.0 - t * 0.4);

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
