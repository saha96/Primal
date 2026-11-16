import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/primal_colors.dart';
import '../animation/board_vfx_manager.dart';

/// CustomPainter rendering live visual effects:
/// 1. Interactive Laser Aiming Beam & Holographic Reticle (Hover & Target Lock)
/// 2. Radial blast shockwaves rippling into immediate adjacent neighbor cells
/// 3. Flying shot comet projectiles & hyper-beam laser pulses
/// 4. Crystalline detonations with expanding shockwaves and tumbling diamond shards
/// 5. Contagion beams / Domino cascade energy arcs
class BoardVfxPainter extends CustomPainter {
  final List<ProjectileVfx> projectiles;
  final List<ExplosionVfx> explosions;
  final List<BlastWaveVfx> blastWaves;
  final List<ContagionBeamVfx> contagionBeams;
  final List<VictoryCelebrationVfx> celebrations;
  final int boardWidth;
  final int boardHeight;

  // Laser Targeting Parameters
  final int? targetedX;
  final int? targetedY;
  final bool isTargetValid;
  final int? targetedPrimeIndex;
  final double laserPulse;
  final double pulsePhase;

  BoardVfxPainter({
    required this.projectiles,
    required this.explosions,
    this.blastWaves = const [],
    required this.contagionBeams,
    this.celebrations = const [],
    required this.boardWidth,
    required this.boardHeight,
    this.targetedX,
    this.targetedY,
    this.isTargetValid = false,
    this.targetedPrimeIndex,
    this.laserPulse = 0.0,
    this.pulsePhase = 0.0,
  });

  Offset _gridToPixel(double gx, double gy, Size size) {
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
      offsetX + gx * (cellSize + cellSpacing) + cellSize / 2,
      offsetY + gy * (cellSize + cellSpacing) + cellSize / 2,
    );
  }

  Offset _getCellCenter(int x, int y, Size size) {
    return _gridToPixel(x.toDouble(), y.toDouble(), size);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (boardWidth <= 0 || boardHeight <= 0) return;

    // 0. Draw Interactive Laser Aiming Beam & Reticle (Hover targeting)
    _drawLaserAim(canvas, size);

    // 1. Draw Radial Blast Shockwaves (concussive ripples spreading to adjacent neighbors)
    for (final wave in blastWaves) {
      final originPos = _getCellCenter(wave.originX, wave.originY, size);
      _drawBlastWave(canvas, originPos, wave, size);
    }

    // 2. Draw Contagion Beams / Domino Energy Arcs
    for (final beam in contagionBeams) {
      final sourcePos = _getCellCenter(beam.sourceX, beam.sourceY, size);
      final targetPos = _getCellCenter(beam.targetX, beam.targetY, size);
      _drawContagionBeam(canvas, sourcePos, targetPos, beam);
    }

    // 3. Draw Flying Projectiles & Laser Shot Pulses
    for (final p in projectiles) {
      final targetPos = _getCellCenter(p.targetX, p.targetY, size);
      final startPos = Offset(targetPos.dx, size.height + 40);
      _drawProjectile(canvas, startPos, targetPos, p);
    }

    // 4. Draw Detonations (explosions, tumbling crystal shards)
    for (final e in explosions) {
      final center = _getCellCenter(e.x, e.y, size);
      _drawExplosion(canvas, center, e);
    }

    // 5. Draw Full-Board Victory Celebration (confetti & golden sparkles)
    for (final c in celebrations) {
      _drawVictoryCelebration(canvas, size, c);
    }
  }

  void _drawLaserAim(Canvas canvas, Size size) {
    if (targetedX == null || targetedY == null) return;

    const cellSpacing = 6.0;
    final totalSpacingX = cellSpacing * (boardWidth - 1);
    final totalSpacingY = cellSpacing * (boardHeight - 1);
    final cellWidth = (size.width - totalSpacingX) / boardWidth;
    final cellHeight = (size.height - totalSpacingY) / boardHeight;
    final cellSize =
        (cellWidth < cellHeight ? cellWidth : cellHeight).clamp(44.0, 92.0);

    final targetCenter = _getCellCenter(targetedX!, targetedY!, size);
    final originPos = Offset(size.width / 2, size.height + 35);

    if (isTargetValid) {
      final prime = targetedPrimeIndex ?? 0;
      final color = PrimalColors.getPrimeColor(prime);
      final lightColor = PrimalColors.getPrimeLightTint(prime);

      // --- A. LASER FIRING HYPER-BEAM FLASH (when shot is fired) ---
      if (laserPulse > 0.0) {
        final pulseWidth = (14.0 * laserPulse).clamp(3.0, 16.0);
        final flashGlow = Paint()
          ..color = color.withAlpha((laserPulse * 240).toInt())
          ..strokeWidth = pulseWidth * 2.2
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
        canvas.drawLine(originPos, targetCenter, flashGlow);

        final flashCore = Paint()
          ..color = Colors.white.withAlpha((laserPulse * 255).toInt())
          ..strokeWidth = pulseWidth
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(originPos, targetCenter, flashCore);
      }

      // --- B. STEADY LASER AIMING BEAM ---
      // 1. Broad outer plasma beam
      final beamGlow = Paint()
        ..color = color.withAlpha(95 + (pulsePhase * 45).toInt())
        ..strokeWidth = 6.0
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawLine(originPos, targetCenter, beamGlow);

      // 2. Neon laser core wire
      final beamCore = Paint()
        ..color = lightColor.withAlpha(220)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(originPos, targetCenter, beamCore);

      // 3. Bright white central laser line
      final beamWire = Paint()
        ..color = Colors.white.withAlpha(240)
        ..strokeWidth = 1.0
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(originPos, targetCenter, beamWire);

      // 4. Kinetic energy pulses flowing along the laser beam towards the target
      const int energyBeadCount = 4;
      for (int i = 0; i < energyBeadCount; i++) {
        final beadT = (pulsePhase + (i / energyBeadCount)) % 1.0;
        final beadPos = Offset.lerp(originPos, targetCenter, beadT)!;
        final beadGlow = Paint()
          ..color = Colors.white
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
        canvas.drawCircle(beadPos, 2.5, beadGlow);
      }

      // --- C. HOLOGRAPHIC TARGETING RETICLE ---
      final halfSize = cellSize / 2 + 3.0;
      final bracketLen = cellSize * 0.22;
      final bracketPaint = Paint()
        ..color = lightColor
        ..strokeWidth = 2.6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      // Top-Left bracket: ┌
      canvas.drawLine(
        Offset(targetCenter.dx - halfSize,
            targetCenter.dy - halfSize + bracketLen),
        Offset(targetCenter.dx - halfSize, targetCenter.dy - halfSize),
        bracketPaint,
      );
      canvas.drawLine(
        Offset(targetCenter.dx - halfSize, targetCenter.dy - halfSize),
        Offset(targetCenter.dx - halfSize + bracketLen,
            targetCenter.dy - halfSize),
        bracketPaint,
      );

      // Top-Right bracket: ┐
      canvas.drawLine(
        Offset(targetCenter.dx + halfSize,
            targetCenter.dy - halfSize + bracketLen),
        Offset(targetCenter.dx + halfSize, targetCenter.dy - halfSize),
        bracketPaint,
      );
      canvas.drawLine(
        Offset(targetCenter.dx + halfSize, targetCenter.dy - halfSize),
        Offset(targetCenter.dx + halfSize - bracketLen,
            targetCenter.dy - halfSize),
        bracketPaint,
      );

      // Bottom-Left bracket: └
      canvas.drawLine(
        Offset(targetCenter.dx - halfSize,
            targetCenter.dy + halfSize - bracketLen),
        Offset(targetCenter.dx - halfSize, targetCenter.dy + halfSize),
        bracketPaint,
      );
      canvas.drawLine(
        Offset(targetCenter.dx - halfSize, targetCenter.dy + halfSize),
        Offset(targetCenter.dx - halfSize + bracketLen,
            targetCenter.dy + halfSize),
        bracketPaint,
      );

      // Bottom-Right bracket: ┘
      canvas.drawLine(
        Offset(targetCenter.dx + halfSize,
            targetCenter.dy + halfSize - bracketLen),
        Offset(targetCenter.dx + halfSize, targetCenter.dy + halfSize),
        bracketPaint,
      );
      canvas.drawLine(
        Offset(targetCenter.dx + halfSize, targetCenter.dy + halfSize),
        Offset(targetCenter.dx + halfSize - bracketLen,
            targetCenter.dy + halfSize),
        bracketPaint,
      );

      // Rotating inner diamond lock-on crosshair
      final diamondRadius = cellSize * 0.18 * (0.92 + 0.08 * pulsePhase);
      final diamondAngle = pulsePhase * math.pi;
      final diamondPath = Path();
      for (int i = 0; i < 4; i++) {
        final a = diamondAngle + (i * math.pi / 2);
        final pt = Offset(
          targetCenter.dx + diamondRadius * math.cos(a),
          targetCenter.dy + diamondRadius * math.sin(a),
        );
        if (i == 0) {
          diamondPath.moveTo(pt.dx, pt.dy);
        } else {
          diamondPath.lineTo(pt.dx, pt.dy);
        }
      }
      diamondPath.close();

      final diamondPaint = Paint()
        ..color = Colors.white.withAlpha(200)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4;
      canvas.drawPath(diamondPath, diamondPaint);

      // Concentric targeting aura circle
      final auraPaint = Paint()
        ..color = color.withAlpha((70 + 35 * pulsePhase).toInt())
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawCircle(targetCenter, halfSize * 0.95, auraPaint);
    } else {
      // --- INVALID TARGET / OUT OF RANGE / NO FACTOR ---
      const warningColor = Color(0xFFFF1744);

      // 1. Faint dashed/translucent warning beam
      final warnBeam = Paint()
        ..color = warningColor.withAlpha(85)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(originPos, targetCenter, warnBeam);

      // 2. Red corner brackets
      final halfSize = cellSize / 2 + 2.0;
      final bracketLen = cellSize * 0.18;
      final warnBracket = Paint()
        ..color = warningColor.withAlpha(180)
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      // Brackets
      canvas.drawLine(
        Offset(targetCenter.dx - halfSize,
            targetCenter.dy - halfSize + bracketLen),
        Offset(targetCenter.dx - halfSize, targetCenter.dy - halfSize),
        warnBracket,
      );
      canvas.drawLine(
        Offset(targetCenter.dx - halfSize, targetCenter.dy - halfSize),
        Offset(targetCenter.dx - halfSize + bracketLen,
            targetCenter.dy - halfSize),
        warnBracket,
      );
      canvas.drawLine(
        Offset(targetCenter.dx + halfSize,
            targetCenter.dy - halfSize + bracketLen),
        Offset(targetCenter.dx + halfSize, targetCenter.dy - halfSize),
        warnBracket,
      );
      canvas.drawLine(
        Offset(targetCenter.dx + halfSize, targetCenter.dy - halfSize),
        Offset(targetCenter.dx + halfSize - bracketLen,
            targetCenter.dy - halfSize),
        warnBracket,
      );
      canvas.drawLine(
        Offset(targetCenter.dx - halfSize,
            targetCenter.dy + halfSize - bracketLen),
        Offset(targetCenter.dx - halfSize, targetCenter.dy + halfSize),
        warnBracket,
      );
      canvas.drawLine(
        Offset(targetCenter.dx - halfSize, targetCenter.dy + halfSize),
        Offset(targetCenter.dx - halfSize + bracketLen,
            targetCenter.dy + halfSize),
        warnBracket,
      );
      canvas.drawLine(
        Offset(targetCenter.dx + halfSize,
            targetCenter.dy + halfSize - bracketLen),
        Offset(targetCenter.dx + halfSize, targetCenter.dy + halfSize),
        warnBracket,
      );
      canvas.drawLine(
        Offset(targetCenter.dx + halfSize, targetCenter.dy + halfSize),
        Offset(targetCenter.dx + halfSize - bracketLen,
            targetCenter.dy + halfSize),
        warnBracket,
      );

      // Centered barred indicator: diagonal slash 🚫
      final slashRadius = cellSize * 0.22;
      final slashPaint = Paint()
        ..color = warningColor.withAlpha(220)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(targetCenter.dx - slashRadius, targetCenter.dy - slashRadius),
        Offset(targetCenter.dx + slashRadius, targetCenter.dy + slashRadius),
        slashPaint,
      );
      canvas.drawCircle(
        targetCenter,
        slashRadius * 1.15,
        Paint()
          ..color = warningColor.withAlpha(160)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
  }

  void _drawBlastWave(
      Canvas canvas, Offset origin, BlastWaveVfx wave, Size size) {
    const cellSpacing = 6.0;
    final totalSpacingX = cellSpacing * (boardWidth - 1);
    final totalSpacingY = cellSpacing * (boardHeight - 1);
    final cellWidth = (size.width - totalSpacingX) / boardWidth;
    final cellHeight = (size.height - totalSpacingY) / boardHeight;
    final cellSize = cellWidth < cellHeight ? cellWidth : cellHeight;
    final neighborDistance = cellSize + cellSpacing;

    final t = wave.progress.clamp(0.0, 1.0);
    final easeT = Curves.easeOutCubic.transform(t);
    final currentRadius =
        neighborDistance * (0.25 + (wave.maxRadius - 0.25) * easeT);

    final color = PrimalColors.getPrimeColor(wave.primeIndex);
    final lightColor = PrimalColors.getPrimeLightTint(wave.primeIndex);
    final alpha = (1.0 - t).clamp(0.0, 1.0);

    // 1. Broad outer plasma shockwave
    final glowPaint = Paint()
      ..color = color.withAlpha((alpha * 190).toInt())
      ..style = PaintingStyle.stroke
      ..strokeWidth = (5.5 * (1.0 - t * 0.4)).clamp(1.4, 5.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(origin, currentRadius, glowPaint);

    // 2. High-energy neon core ring
    final corePaint = Paint()
      ..color = lightColor.withAlpha((alpha * 240).toInt())
      ..style = PaintingStyle.stroke
      ..strokeWidth = (2.2 * (1.0 - t * 0.3)).clamp(1.0, 2.2);
    canvas.drawCircle(origin, currentRadius, corePaint);

    // 3. Directional shock crests aimed at the 4 cardinal adjacent neighbors
    final pulsePaint = Paint()
      ..color = Colors.white.withAlpha((alpha * 255).toInt())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    const pulseArc = math.pi / 5.2; // ~34 degree crest
    // Cardinal angles: East (0), South (pi/2), West (pi), North (3pi/2)
    const cardinalAngles = [0.0, math.pi / 2, math.pi, 3 * math.pi / 2];

    for (final angle in cardinalAngles) {
      canvas.drawArc(
        Rect.fromCircle(center: origin, radius: currentRadius),
        angle - pulseArc / 2,
        pulseArc,
        false,
        pulsePaint,
      );

      // Luminous energy sparks riding the shockwave crest towards neighbor cells
      if (t > 0.12 && t < 0.90) {
        final sparkDist = currentRadius * 0.92;
        final sparkPos = Offset(
          origin.dx + sparkDist * math.cos(angle),
          origin.dy + sparkDist * math.sin(angle),
        );
        final sparkGlow = Paint()
          ..color = color.withAlpha((alpha * 220).toInt())
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
        canvas.drawCircle(sparkPos, 4.0 * (1.0 - t * 0.4), sparkGlow);

        final sparkCore = Paint()
          ..color = Colors.white.withAlpha((alpha * 255).toInt());
        canvas.drawCircle(sparkPos, 2.0 * (1.0 - t * 0.4), sparkCore);
      }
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
        final harmonic =
            math.sin(frac * math.pi * 6 + t * 14.0) * 10.0 * (1.0 - frac * 0.4);
        beamPath.lineTo(
          straight.dx + perp.dx * harmonic,
          straight.dy + perp.dy * harmonic,
        );
      }
    }

    final glowPaint = Paint()
      ..color = color.withAlpha(((1.0 - t * 0.3) * 230).toInt())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawPath(beamPath, glowPaint);

    final midPaint = Paint()
      ..color = lightColor.withAlpha(((1.0 - t * 0.2) * 255).toInt())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawPath(beamPath, midPaint);

    final corePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(beamPath, corePaint);

    final headGlow = Paint()
      ..color = color.withAlpha(240)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(currentEnd, 9.0, headGlow);

    final headCore = Paint()..color = Colors.white;
    canvas.drawCircle(currentEnd, 4.5, headCore);
  }

  void _drawProjectile(
    Canvas canvas,
    Offset start,
    Offset target,
    ProjectileVfx p,
  ) {
    final t = p.progress.clamp(0.0, 1.0);
    final easedT = t * t * (3.0 - 2.0 * t);
    final color = PrimalColors.getPrimeColor(p.primeIndex);
    final lightColor = PrimalColors.getPrimeLightTint(p.primeIndex);

    final curveOffset =
        (target.dx - start.dx).sign * 14.0 * math.sin(easedT * math.pi);
    final straightPos = Offset.lerp(start, target, easedT)!;
    final currentPos = Offset(straightPos.dx + curveOffset, straightPos.dy);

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

    final glowPaint = Paint()
      ..color = color.withAlpha(230)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(currentPos, 13.0, glowPaint);

    final corePaint = Paint()
      ..color = lightColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(currentPos, 7.5, corePaint);

    final starPaint = Paint()..color = Colors.white;
    canvas.drawCircle(currentPos, 3.5, starPaint);
  }

  void _drawExplosion(Canvas canvas, Offset center, ExplosionVfx e) {
    final t = e.progress.clamp(0.0, 1.0);
    final color = PrimalColors.getPrimeColor(e.primeIndex);
    final lightColor = PrimalColors.getPrimeLightTint(e.primeIndex);
    final alpha = (1.0 - t).clamp(0.0, 1.0);

    // 1. Initial Thermal Fireball Bloom (Intense white-hot core with plasma corona)
    if (t < 0.32) {
      final flashT = t / 0.32;
      final flashRadius = 38.0 * math.sin(flashT * math.pi);
      final flashAlpha = (1.0 - flashT).clamp(0.0, 1.0);
      final flashPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withAlpha((flashAlpha * 255).toInt()),
            lightColor.withAlpha((flashAlpha * 230).toInt()),
            color.withAlpha((flashAlpha * 150).toInt()),
            color.withAlpha(0),
          ],
          stops: const [0.0, 0.28, 0.65, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: flashRadius));
      canvas.drawCircle(center, flashRadius, flashPaint);
    }

    // 2. 8-Point Diffraction Starburst Needle Flare
    if (t < 0.30) {
      final flareT = t / 0.30;
      final flareLen = 32.0 * (1.0 - flareT);
      final flareAlpha = ((1.0 - flareT) * 255).toInt();
      final flarePaint = Paint()
        ..color = Colors.white.withAlpha(flareAlpha)
        ..strokeWidth = 2.4 * (1.0 - flareT)
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

      canvas.drawLine(
        Offset(center.dx - flareLen, center.dy),
        Offset(center.dx + flareLen, center.dy),
        flarePaint,
      );
      canvas.drawLine(
        Offset(center.dx, center.dy - flareLen),
        Offset(center.dx, center.dy + flareLen),
        flarePaint,
      );
      final dLen = flareLen * 0.707;
      canvas.drawLine(
        Offset(center.dx - dLen, center.dy - dLen),
        Offset(center.dx + dLen, center.dy + dLen),
        flarePaint,
      );
      canvas.drawLine(
        Offset(center.dx - dLen, center.dy + dLen),
        Offset(center.dx + dLen, center.dy - dLen),
        flarePaint,
      );
    }

    // 3. Concussive High-Velocity Blast Shockwaves
    final shockEase = Curves.easeOutCubic.transform(t);
    final shockRadius = 12.0 + shockEase * 62.0;

    // Glowing plasma compression wave
    final outerShock = Paint()
      ..color = color.withAlpha(((1.0 - shockEase) * 200).toInt())
      ..style = PaintingStyle.stroke
      ..strokeWidth = (4.5 * (1.0 - shockEase)).clamp(1.0, 4.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(center, shockRadius, outerShock);

    // Specular inner neon edge
    final innerShock = Paint()
      ..color = Colors.white.withAlpha(((1.0 - shockEase) * 240).toInt())
      ..style = PaintingStyle.stroke
      ..strokeWidth = (1.8 * (1.0 - shockEase)).clamp(0.6, 1.8);
    canvas.drawCircle(center, shockRadius * 0.94, innerShock);

    // 4. Realistic Particles (Incandescent Sparks + 3D Faceted Crystal Shards)
    for (final shard in e.shards) {
      // Exponential air drag deceleration curve
      final moveT = (1.0 - math.exp(-3.6 * t)) / (1.0 - math.exp(-3.6));
      final posX = center.dx + shard.vx * 0.42 * moveT;
      final posY = center.dy + shard.vy * 0.42 * moveT + (46.0 * t * t);

      if (shard.isSpark) {
        // High-velocity incandescent spark ember with motion streak
        final sparkAlpha = ((1.0 - t * 1.35).clamp(0.0, 1.0) * 255).toInt();
        if (sparkAlpha <= 0) continue;

        final sparkAngle = math.atan2(shard.vy, shard.vx);
        final streakLen = (shard.size * 3.0 * (1.0 - t * 0.5)).clamp(3.0, 14.0);
        final tailX = posX - math.cos(sparkAngle) * streakLen;
        final tailY = posY - math.sin(sparkAngle) * streakLen;

        // Glowing outer streak
        final sparkGlow = Paint()
          ..color = lightColor.withAlpha((sparkAlpha * 0.75).toInt())
          ..strokeWidth = shard.size * 1.8
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
        canvas.drawLine(Offset(tailX, tailY), Offset(posX, posY), sparkGlow);

        // White-hot burning core
        final sparkCore = Paint()
          ..color = Colors.white.withAlpha(sparkAlpha)
          ..strokeWidth = shard.size * 0.9
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(tailX + (posX - tailX) * 0.35, tailY + (posY - tailY) * 0.35),
          Offset(posX, posY),
          sparkCore,
        );
      } else {
        // 3D Faceted Crystal Glass Shard with dual-tone lighting and specular ridge
        final shardAlpha = (alpha * 255).toInt();
        if (shardAlpha <= 0) continue;

        final currentRotation = shard.baseRotation + shard.rotSpeed * t;
        final cosSpin =
            math.cos(shard.rotSpeed * 0.5 * t).abs().clamp(0.25, 1.0);
        final shardSize = shard.size * (1.0 - t * 0.30);

        canvas.save();
        canvas.translate(posX, posY);
        canvas.rotate(currentRotation);
        canvas.scale(cosSpin, 1.0);

        // Left facet (illuminated with light tint)
        final leftFacet = Path()
          ..moveTo(0, -shardSize)
          ..lineTo(-shardSize * 0.7, 0)
          ..lineTo(0, shardSize)
          ..close();
        final leftPaint = Paint()
          ..color = lightColor.withAlpha((shardAlpha * 0.95).toInt())
          ..style = PaintingStyle.fill;
        canvas.drawPath(leftFacet, leftPaint);

        // Right facet (shadowed with deep prime color)
        final rightFacet = Path()
          ..moveTo(0, -shardSize)
          ..lineTo(shardSize * 0.7, 0)
          ..lineTo(0, shardSize)
          ..close();
        final rightPaint = Paint()
          ..color = color.withAlpha((shardAlpha * 0.85).toInt())
          ..style = PaintingStyle.fill;
        canvas.drawPath(rightFacet, rightPaint);

        // Specular highlight ridge along the crystal spine
        final spinePaint = Paint()
          ..color = Colors.white.withAlpha(shardAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;
        canvas.drawLine(
            Offset(0, -shardSize), Offset(0, shardSize), spinePaint);

        canvas.restore();
      }
    }
  }

  void _drawVictoryCelebration(
    Canvas canvas,
    Size size,
    VictoryCelebrationVfx celebration,
  ) {
    final t = celebration.progress.clamp(0.0, 1.0);
    final globalAlpha =
        ((1.0 - math.pow(t, 3.5)).clamp(0.0, 1.0) * 255).toInt();
    if (globalAlpha <= 0) return;

    for (final p in celebration.confetti) {
      final pixelPos = _gridToPixel(p.x, p.y, size);
      final sway = math.sin(p.age * p.swayFreq) * p.swayAmp * 24.0;
      final posX = pixelPos.dx + sway;
      final posY = pixelPos.dy;

      if (posY < -30 || posY > size.height + 40) continue;

      canvas.save();
      canvas.translate(posX, posY);
      canvas.rotate(p.rotation);

      // Simulate 3D tumbling flip
      final cosFlip = math.cos(p.rotation * 1.6);
      final scaleX = cosFlip.abs().clamp(0.12, 1.0);
      canvas.scale(scaleX, 1.0);

      final w = p.size * 1.35;
      final h = p.size * 0.75;
      final rect = Rect.fromCenter(center: Offset.zero, width: w, height: h);

      final fillPaint = Paint()
        ..color = p.color.withAlpha(globalAlpha)
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2.0)),
        fillPaint,
      );

      // Specular glint on metallic paper edge
      if (cosFlip.abs() < 0.45) {
        final glintPaint = Paint()
          ..color = Colors.white.withAlpha((globalAlpha * 0.9).toInt())
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2;
        canvas.drawLine(Offset(-w * 0.4, 0), Offset(w * 0.4, 0), glintPaint);
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant BoardVfxPainter oldDelegate) {
    return true;
  }
}
