import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:primal_core/primal_core.dart';
import '../../theme/primal_colors.dart';
import '../../theme/primal_typography.dart';
import 'prime_glyph_painter.dart';

/// Elite CustomPainter implementing the 3D Fantasy Visual Grammar:
/// - Single Factor Prime = Glossy 3D Crystal Sphere/Marble with specular highlight & bounce light.
/// - Multi-Factor Composite = 3D Beveled Segmented Donut Ring with dark hollow core.
/// - Synchrony Affordance: Matching armed segments pulse with intense neon aura; non-matching dim to 60%.
/// - Detonation & Bloom VFX: Starburst flare, radiant rays, and faceted diamond crystal shards.
class TilePainter extends CustomPainter {
  final Tile tile;
  final int? activePrimeIndex;
  final double pulsePhase; // 0.0 .. 1.0 sine animation
  final bool isBlooming;
  final double telegraphAngle;
  final bool mathMode;
  final bool colorblindMode;

  TilePainter({
    required this.tile,
    this.activePrimeIndex,
    this.pulsePhase = 0.0,
    this.isBlooming = false,
    this.telegraphAngle = 0.0,
    this.mathMode = false,
    this.colorblindMode = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (tile.segmentCount == 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width / 2 - 3;

    // Check if tile contains the currently armed prime shot
    final hasActivePrime = activePrimeIndex != null &&
        tile.primeIndices.contains(activePrimeIndex!);

    // Synchrony dimming: non-matching tiles dim to 60%
    final baseOpacity =
        (activePrimeIndex == null || hasActivePrime) ? 1.0 : 0.60;

    canvas.save();

    // Telegraph leaning: rotate tile slightly toward detonating neighbor
    if (telegraphAngle != 0.0) {
      canvas.translate(center.dx, center.dy);
      canvas.rotate(telegraphAngle);
      canvas.translate(-center.dx, -center.dy);
    }

    if (tile.segmentCount == 1) {
      // ─────────────────────────────────────────────────────────────
      // 3D GLOSSY SPHERE (Prime Crystal)
      // ─────────────────────────────────────────────────────────────
      _drawPrimeSphere(canvas, center, baseRadius, baseOpacity, size);
    } else {
      // ─────────────────────────────────────────────────────────────
      // 3D BEVELED TORUS RING (Composite Tile)
      // ─────────────────────────────────────────────────────────────
      _drawCompositeRing(canvas, center, baseRadius, baseOpacity, size);
    }

    // ─────────────────────────────────────────────────────────────
    // DETONATION VFX: Starburst Core & Crystalline Shards
    // ─────────────────────────────────────────────────────────────
    if (isBlooming) {
      _drawDetonationVfx(canvas, center, baseRadius);
    }

    // ─────────────────────────────────────────────────────────────
    // OVERLAYS: Optional Math Mode Overlay
    // ─────────────────────────────────────────────────────────────
    if (mathMode) {
      _drawMathOverlay(canvas, center, size, baseOpacity);
    }

    canvas.restore();
  }

  void _drawPrimeSphere(
    Canvas canvas,
    Offset center,
    double baseRadius,
    double baseOpacity,
    Size size,
  ) {
    final primeIdx = tile.primeIndices.first;
    final primeColor = PrimalColors.getPrimeColor(primeIdx);
    final lightTint = PrimalColors.getPrimeLightTint(primeIdx);
    final darkShade = PrimalColors.getPrimeDarkShade(primeIdx);

    // Bloom swell factor
    final swell = isBlooming ? 1.20 : 1.0;
    final radius = (baseRadius * 0.82 * swell).clamp(4.0, size.width / 2);

    // 1. Outer Neon Aura Glow
    final glowPaint = Paint()
      ..color = primeColor.withAlpha((110 * baseOpacity).toInt())
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(center, radius + 5, glowPaint);

    // 2. 3D Spherical Radial Gradient (Light source at top-left)
    final lightOffset = Offset(
      center.dx - radius * 0.32,
      center.dy - radius * 0.32,
    );
    final spherePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.35),
        radius: 0.95,
        colors: [
          lightTint.withAlpha((255 * baseOpacity).toInt()),
          primeColor.withAlpha((255 * baseOpacity).toInt()),
          darkShade.withAlpha((255 * baseOpacity).toInt()),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, spherePaint);

    // 3. Bottom-Right Ambient Bounce Light (Rim reflect)
    final bouncePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.45, 0.45),
        radius: 0.6,
        colors: [
          lightTint.withAlpha((100 * baseOpacity).toInt()),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, bouncePaint);

    // 4. Brilliant Top-Left Specular Glare (Gloss reflection)
    final specularPaint = Paint()
      ..color = Colors.white.withAlpha((230 * baseOpacity).toInt())
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: lightOffset,
        width: radius * 0.42,
        height: radius * 0.28,
      ),
      specularPaint,
    );

    // Secondary tiny pin-point gloss dot
    canvas.drawCircle(
      Offset(lightOffset.dx + radius * 0.20, lightOffset.dy + radius * 0.12),
      radius * 0.08,
      specularPaint,
    );

    // 5. Crisp Outer Glass Rim
    final rimPaint = Paint()
      ..color = Colors.white.withAlpha((160 * baseOpacity).toInt())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(center, radius, rimPaint);

    // Colorblind glyph indicator
    if (colorblindMode) {
      PrimeGlyphPainter.drawGlyph(
        canvas,
        center,
        4.5,
        primeIdx,
        Colors.white.withAlpha((220 * baseOpacity).toInt()),
      );
    }
  }

  void _drawCompositeRing(
    Canvas canvas,
    Offset center,
    double baseRadius,
    double baseOpacity,
    Size size,
  ) {
    final strokeWidth = size.width * 0.22;
    final ringRadius = baseRadius - strokeWidth / 2 - 1;
    final innerHoleRadius = ringRadius - strokeWidth / 2;

    // 1. Dark hollow center hole with sunken socket shadow
    final holePaint = Paint()
      ..color = const Color(0xFF070C1E).withAlpha((230 * baseOpacity).toInt())
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, innerHoleRadius, holePaint);

    // Inner rim shadow
    final innerRimPaint = Paint()
      ..color = Colors.black.withAlpha((140 * baseOpacity).toInt())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, innerHoleRadius, innerRimPaint);

    // 2. 3D Beveled Arc Segments
    final segmentCount = tile.segmentCount;
    const gapAngle = 0.09; // Clean gap between segments
    const totalSweep = 2 * math.pi;
    final sweepPerSegment =
        (totalSweep - (segmentCount * gapAngle)) / segmentCount;

    double currentAngle = -math.pi / 2; // Start at 12 o'clock

    final rect = Rect.fromCircle(center: center, radius: ringRadius);

    for (int i = 0; i < segmentCount; i++) {
      final primeIdx = tile.primeIndices[i];
      final isMatchingArmed = activePrimeIndex == primeIdx;
      final primeColor = PrimalColors.getPrimeColor(primeIdx);
      final lightTint = PrimalColors.getPrimeLightTint(primeIdx);
      final darkShade = PrimalColors.getPrimeDarkShade(primeIdx);

      // Synchrony pulse on matching segments (oscillate thickness & brightness)
      final pulseSwell = isMatchingArmed
          ? (1.0 + 0.22 * math.sin(pulsePhase * math.pi))
          : 1.0;
      final currentStroke = strokeWidth * pulseSwell;

      // Neon pulse halo for matching prime
      if (isMatchingArmed) {
        final pulseGlowPaint = Paint()
          ..color = primeColor.withAlpha((160 * baseOpacity).toInt())
          ..style = PaintingStyle.stroke
          ..strokeWidth = currentStroke + 8
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
        canvas.drawArc(
          rect,
          currentAngle,
          sweepPerSegment,
          false,
          pulseGlowPaint,
        );
      }

      // Base arc with dark shadow under-layer for 3D depth
      final shadowArcPaint = Paint()
        ..color = darkShade.withAlpha((240 * baseOpacity).toInt())
        ..style = PaintingStyle.stroke
        ..strokeWidth = currentStroke + 1.5
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        rect,
        currentAngle,
        sweepPerSegment,
        false,
        shadowArcPaint,
      );

      // Vibrant prime arc
      final segmentPaint = Paint()
        ..color = primeColor.withAlpha((255 * baseOpacity).toInt())
        ..style = PaintingStyle.stroke
        ..strokeWidth = currentStroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        rect,
        currentAngle,
        sweepPerSegment,
        false,
        segmentPaint,
      );

      // Top specular highlight line on the arc (gives curved 3D tube look)
      final highlightRect =
          Rect.fromCircle(center: center, radius: ringRadius + currentStroke * 0.20);
      final highlightPaint = Paint()
        ..color = lightTint.withAlpha((180 * baseOpacity).toInt())
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        highlightRect,
        currentAngle + 0.04,
        sweepPerSegment - 0.08,
        false,
        highlightPaint,
      );

      // Colorblind accessibility glyph along the arc
      if (colorblindMode) {
        final midAngle = currentAngle + sweepPerSegment / 2;
        final glyphCenter = Offset(
          center.dx + ringRadius * math.cos(midAngle),
          center.dy + ringRadius * math.sin(midAngle),
        );
        PrimeGlyphPainter.drawGlyph(
          canvas,
          glyphCenter,
          3.8,
          primeIdx,
          Colors.white,
        );
      }

      currentAngle += sweepPerSegment + gapAngle;
    }
  }

  void _drawDetonationVfx(Canvas canvas, Offset center, double baseRadius) {
    // 1. Central golden-white starburst flare
    final corePaint = Paint()
      ..color = Colors.white.withAlpha(240)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(center, baseRadius * 0.7, corePaint);

    final sunburstPaint = Paint()
      ..color = const Color(0xFFFFEB3B).withAlpha(180)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(center, baseRadius * 1.1, sunburstPaint);

    // 2. Faceted Diamond Crystal Shards flying outward
    final shardPaint = Paint()
      ..color = const Color(0xFF80D8FF)
      ..style = PaintingStyle.fill;
    final shardRimPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final random = math.Random(center.dx.toInt() ^ center.dy.toInt());
    for (int i = 0; i < 7; i++) {
      final angle = (i * 2 * math.pi / 7) + random.nextDouble() * 0.3;
      final dist = baseRadius * (0.8 + random.nextDouble() * 0.5);
      final shardCenter = Offset(
        center.dx + dist * math.cos(angle),
        center.dy + dist * math.sin(angle),
      );
      final shardSize = baseRadius * 0.22;

      final shardPath = Path();
      shardPath.moveTo(shardCenter.dx, shardCenter.dy - shardSize);
      shardPath.lineTo(shardCenter.dx + shardSize * 0.7, shardCenter.dy);
      shardPath.lineTo(shardCenter.dx, shardCenter.dy + shardSize);
      shardPath.lineTo(shardCenter.dx - shardSize * 0.7, shardCenter.dy);
      shardPath.close();

      canvas.drawPath(shardPath, shardPaint);
      canvas.drawPath(shardPath, shardRimPaint);
    }
  }

  void _drawMathOverlay(
    Canvas canvas,
    Offset center,
    Size size,
    double baseOpacity,
  ) {
    final textSpan = TextSpan(
      text: '${tile.value}',
      style: PrimalTypography.mathOverlay.copyWith(
        fontSize: (size.width * 0.32).clamp(10.0, 24.0),
        color: Colors.white.withAlpha((255 * baseOpacity).toInt()),
      ),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant TilePainter oldDelegate) {
    return oldDelegate.tile != tile ||
        oldDelegate.activePrimeIndex != activePrimeIndex ||
        oldDelegate.pulsePhase != pulsePhase ||
        oldDelegate.isBlooming != isBlooming ||
        oldDelegate.telegraphAngle != telegraphAngle ||
        oldDelegate.mathMode != mathMode ||
        oldDelegate.colorblindMode != colorblindMode;
  }
}
