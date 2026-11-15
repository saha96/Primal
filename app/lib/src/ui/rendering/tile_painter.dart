import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:primal_core/primal_core.dart';
import '../../theme/primal_colors.dart';
import '../../theme/primal_typography.dart';
import 'prime_glyph_painter.dart';

/// Elite CustomPainter implementing the 3D Fantasy Visual Grammar:
/// - Single Factor Prime = Glossy 3D Crystal Sphere/Marble with specular highlight & bounce light.
/// - Multi-Factor Composite = 3D Beveled Segmented Donut Ring with geometric Pip shape indicators.
/// - Stone Blocker = Runic Slate Monolith with glowing fissures.
/// - Ice Shield = Glacial crystalline coating with dynamic crack patterns.
/// - Synchrony Affordance: Matching armed segments pulse with intense neon aura; non-matching dim to 60%.
/// - Detonation & Bloom VFX: Starburst flare, radiant rays, and faceted diamond crystal shards.
class TilePainter extends CustomPainter {
  final Tile tile;
  final int? activePrimeIndex;
  final int? absorbingPrimeIndex;
  final double pulsePhase; // 0.0 .. 1.0 sine animation
  final bool isBlooming;
  final double telegraphAngle;
  final bool mathMode;
  final bool colorblindMode;
  final TextDirection textDirection;

  TilePainter({
    required this.tile,
    this.activePrimeIndex,
    this.absorbingPrimeIndex,
    this.pulsePhase = 0.0,
    this.isBlooming = false,
    this.telegraphAngle = 0.0,
    this.mathMode = false,
    this.colorblindMode = false,
    this.textDirection = TextDirection.ltr,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width / 2 - 3;

    // Check if tile contains the currently armed prime shot
    final hasActivePrime =
        activePrimeIndex != null && tile.containsPrime(activePrimeIndex!);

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

    if (tile.isStoneBlocker) {
      _drawStoneBlocker(canvas, center, baseRadius, baseOpacity, size);
      canvas.restore();
      return;
    }

    if (tile.segmentCount == 0) {
      canvas.restore();
      return;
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
    // ICE SHIELD: Glacial Frost & Crack Layer
    // ─────────────────────────────────────────────────────────────
    if (tile.isFrozen) {
      _drawIceShield(canvas, center, baseRadius, tile.iceLayers);
    }

    // ─────────────────────────────────────────────────────────────
    // DETONATION & ABSORPTION VFX: Starburst Core & Crystalline Shards
    // ─────────────────────────────────────────────────────────────
    if (isBlooming || absorbingPrimeIndex != null) {
      _drawDetonationVfx(canvas, center, baseRadius, absorbingPrimeIndex);
    }

    // ─────────────────────────────────────────────────────────────
    // NON-MATCHING HATCH PATTERN (Colorblind Accessibility)
    // ─────────────────────────────────────────────────────────────
    if (activePrimeIndex != null && !hasActivePrime) {
      _drawNonMatchingPattern(canvas, center, baseRadius);
    }

    // ─────────────────────────────────────────────────────────────
    // OVERLAYS: Optional Math Mode Overlay
    // ─────────────────────────────────────────────────────────────
    if (mathMode) {
      _drawMathOverlay(canvas, center, size, baseOpacity);
    }

    canvas.restore();
  }

  void _drawNonMatchingPattern(Canvas canvas, Offset center, double radius) {
    canvas.save();
    final clipPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius * 0.96));
    canvas.clipPath(clipPath);

    final hatchPaint = Paint()
      ..color = const Color(0x33FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    const step = 8.0;
    final r = radius * 1.3;
    for (double d = -r; d <= r; d += step) {
      canvas.drawLine(
        Offset(center.dx + d, center.dy - r),
        Offset(center.dx + d + r, center.dy + r),
        hatchPaint,
      );
    }

    final borderPaint = Paint()
      ..color = const Color(0x38FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, radius * 0.95, borderPaint);

    canvas.restore();
  }

  void _drawStoneBlocker(
    Canvas canvas,
    Offset center,
    double baseRadius,
    double baseOpacity,
    Size size,
  ) {
    final rect = Rect.fromCircle(center: center, radius: baseRadius * 0.88);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(10));

    // Stone drop shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withAlpha((180 * baseOpacity).toInt())
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawRRect(rrect.shift(const Offset(0, 3)), shadowPaint);

    // Stone body gradient (dark slate runic block)
    final stonePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF334155), Color(0xFF1E293B), Color(0xFF0F172A)],
      ).createShader(rect);
    canvas.drawRRect(rrect, stonePaint);

    // 3D Stone beveled rim
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = const Color(0xFF64748B).withAlpha((180 * baseOpacity).toInt());
    canvas.drawRRect(rrect, rimPaint);

    // Ancient runic fissure (cracked stone symbol)
    final runePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF94A3B8).withAlpha((190 * baseOpacity).toInt());

    final path = Path()
      ..moveTo(center.dx - baseRadius * 0.35, center.dy - baseRadius * 0.35)
      ..lineTo(center.dx, center.dy - baseRadius * 0.1)
      ..lineTo(center.dx - baseRadius * 0.1, center.dy + baseRadius * 0.2)
      ..lineTo(center.dx + baseRadius * 0.35, center.dy + baseRadius * 0.35);
    canvas.drawPath(path, runePaint);

    // Center rune diamond
    final runeDot = Paint()
      ..color = const Color(0xFF38BDF8).withAlpha((200 * baseOpacity).toInt())
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawCircle(center, 3.5, runeDot);
  }

  void _drawIceShield(
    Canvas canvas,
    Offset center,
    double baseRadius,
    int iceLayers,
  ) {
    final radius = baseRadius * 0.94;

    // Translucent glacial aura
    final frostGlow = Paint()
      ..color = const Color(0xFF7DD3FC).withAlpha(120)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, radius + 2, frostGlow);

    // Crystalline frost glaze
    final icePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.2, -0.2),
        radius: 0.9,
        colors: [
          const Color(0xFFBAE6FD).withAlpha(160),
          const Color(0xFF38BDF8).withAlpha(110),
          const Color(0xFF0284C7).withAlpha(80),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, icePaint);

    // Sharp ice crack lines
    final crackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withAlpha(220);

    final crackPath = Path()
      ..moveTo(center.dx - radius * 0.5, center.dy - radius * 0.3)
      ..lineTo(center.dx - radius * 0.1, center.dy - radius * 0.1)
      ..lineTo(center.dx + radius * 0.1, center.dy + radius * 0.2)
      ..lineTo(center.dx + radius * 0.6, center.dy + radius * 0.4)
      ..moveTo(center.dx - radius * 0.1, center.dy - radius * 0.1)
      ..lineTo(center.dx + radius * 0.3, center.dy - radius * 0.5);
    canvas.drawPath(crackPath, crackPaint);

    // Frost rim
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = const Color(0xFFE0F2FE).withAlpha(200);
    canvas.drawCircle(center, radius, rimPaint);

    // If multiple layers, draw frost indicator badge
    if (iceLayers > 1) {
      final badgeCenter =
          Offset(center.dx + radius * 0.55, center.dy - radius * 0.55);
      final badgePaint = Paint()..color = const Color(0xFF0369A1);
      canvas.drawCircle(badgeCenter, 8, badgePaint);
      final textSpan = TextSpan(
        text: '$iceLayers',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      );
      final tp = TextPainter(text: textSpan, textDirection: TextDirection.ltr)
        ..layout();
      tp.paint(
          canvas,
          Offset(
              badgeCenter.dx - tp.width / 2, badgeCenter.dy - tp.height / 2));
    }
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

    // Pip Shape indicator in center of crystal
    PrimeGlyphPainter.drawGlyph(
      canvas,
      center,
      radius * 0.34,
      primeIdx,
      Colors.white.withAlpha((220 * baseOpacity).toInt()),
    );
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
      final isMatchingArmed = activePrimeIndex == primeIdx ||
          (activePrimeIndex != null && activePrimeIndex == -1);
      final isAbsorbing = absorbingPrimeIndex == primeIdx ||
          (absorbingPrimeIndex != null && absorbingPrimeIndex == -1);
      final primeColor = PrimalColors.getPrimeColor(primeIdx);
      final lightTint = PrimalColors.getPrimeLightTint(primeIdx);
      final darkShade = PrimalColors.getPrimeDarkShade(primeIdx);

      // Synchrony pulse on matching segments (or dramatic swell on incoming absorbing wave)
      final pulseSwell = isAbsorbing
          ? 1.35
          : (isMatchingArmed
              ? (1.0 + 0.22 * math.sin(pulsePhase * math.pi))
              : 1.0);
      final currentStroke = strokeWidth * pulseSwell;

      // Neon pulse halo for matching or absorbing prime
      if (isMatchingArmed || isAbsorbing) {
        final glowColor = isAbsorbing ? Colors.white : primeColor;
        final pulseGlowPaint = Paint()
          ..color = glowColor
              .withAlpha((isAbsorbing ? 230 : 160 * baseOpacity).toInt())
          ..style = PaintingStyle.stroke
          ..strokeWidth = currentStroke + (isAbsorbing ? 10 : 8)
          ..strokeCap = StrokeCap.round
          ..maskFilter =
              MaskFilter.blur(BlurStyle.normal, isAbsorbing ? 10 : 8);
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
      final highlightRect = Rect.fromCircle(
          center: center, radius: ringRadius + currentStroke * 0.20);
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

      // Pip & Shape indicator along the arc (circle, triangle, square, diamond)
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
        Colors.white.withAlpha((230 * baseOpacity).toInt()),
      );

      currentAngle += sweepPerSegment + gapAngle;
    }
  }

  void _drawDetonationVfx(
    Canvas canvas,
    Offset center,
    double baseRadius, [
    int? primeIdx,
  ]) {
    final auraColor = primeIdx != null
        ? PrimalColors.getPrimeColor(primeIdx)
        : const Color(0xFFFFEB3B);
    final lightColor = primeIdx != null
        ? PrimalColors.getPrimeLightTint(primeIdx)
        : const Color(0xFF80D8FF);

    // 1. Central prime-colored energy burst
    final corePaint = Paint()
      ..color = Colors.white.withAlpha(245)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawCircle(center, baseRadius * 0.75, corePaint);

    final sunburstPaint = Paint()
      ..color = auraColor.withAlpha(190)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawCircle(center, baseRadius * 1.15, sunburstPaint);

    // 2. High-contrast chromatic shock ring of this specific prime color
    final ringPaint = Paint()
      ..color = lightColor.withAlpha(230)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    canvas.drawCircle(
        center, baseRadius * (1.0 + 0.25 * pulsePhase), ringPaint);

    // 3. Faceted Diamond Crystal Shards flying outward
    final shardPaint = Paint()
      ..color = lightColor
      ..style = PaintingStyle.fill;
    final shardRimPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4) + (pulsePhase * 0.5);
      final dist = baseRadius * (0.85 + 0.35 * pulsePhase);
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
      textDirection: textDirection,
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
        oldDelegate.absorbingPrimeIndex != absorbingPrimeIndex ||
        oldDelegate.pulsePhase != pulsePhase ||
        oldDelegate.isBlooming != isBlooming ||
        oldDelegate.telegraphAngle != telegraphAngle ||
        oldDelegate.mathMode != mathMode ||
        oldDelegate.colorblindMode != colorblindMode ||
        oldDelegate.textDirection != textDirection;
  }
}
