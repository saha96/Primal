import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:primal_core/primal_core.dart';
import '../../theme/primal_colors.dart';
import '../../theme/primal_typography.dart';
import 'prime_glyph_painter.dart';

/// Premium CustomPainter implementing the Primal Visual Grammar:
/// - Solid Disc = Prime Crystal (1 factor remaining, ready to burst)
/// - Hollow Ring = Composite Tile (2-5 sorted prime factor arc segments)
/// - Synchrony Affordance: Armed prime segments pulse; non-matching tiles dim to 60%
/// - Survivor Bloom: Swell + tremor when collapsing into a single crystal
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
    final baseRadius = size.width / 2 - 4;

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
      // VISUAL GRAMMAR: SOLID DISC (Prime Crystal)
      // ─────────────────────────────────────────────────────────────
      final primeIdx = tile.primeIndices.first;
      final primeColor = PrimalColors.getPrimeColor(primeIdx);

      // Bloom swell factor
      final swell = isBlooming ? 1.15 : 1.0;
      final crystalRadius =
          (baseRadius * 0.75 * swell).clamp(4.0, size.width / 2);

      // Outer glow halo
      final glowPaint = Paint()
        ..color = primeColor.withAlpha((80 * baseOpacity).toInt())
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawCircle(center, crystalRadius + 4, glowPaint);

      // Solid crystal core
      final discPaint = Paint()
        ..color = primeColor.withAlpha((255 * baseOpacity).toInt())
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center, crystalRadius, discPaint);

      // White inner specular reflection
      final specularPaint = Paint()
        ..color = Colors.white.withAlpha((180 * baseOpacity).toInt())
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(
            center.dx - crystalRadius * 0.3, center.dy - crystalRadius * 0.3),
        crystalRadius * 0.25,
        specularPaint,
      );

      // Outer crisp rim
      final rimPaint = Paint()
        ..color = Colors.white.withAlpha((220 * baseOpacity).toInt())
        ..style = PaintingStyle.stroke
        ..strokeWidth = isBlooming ? 3.0 : 1.8;
      canvas.drawCircle(center, crystalRadius, rimPaint);
    } else {
      // ─────────────────────────────────────────────────────────────
      // VISUAL GRAMMAR: HOLLOW RING (Composite Tile)
      // ─────────────────────────────────────────────────────────────
      final baseStrokeWidth = size.width * 0.22;
      final segmentCount = tile.segmentCount;
      const gapAngle = 0.08; // Radians spacing between segments
      const totalSweep = 2 * math.pi;
      final sweepPerSegment =
          (totalSweep - (segmentCount * gapAngle)) / segmentCount;

      double currentAngle = -math.pi / 2; // Start at 12 o'clock

      for (int i = 0; i < segmentCount; i++) {
        final primeIdx = tile.primeIndices[i];
        final isMatchingArmed = activePrimeIndex == primeIdx;
        final primeColor = PrimalColors.getPrimeColor(primeIdx);

        // Synchrony pulse on matching segments (oscillate thickness & brightness)
        final pulseSwell = isMatchingArmed
            ? (1.0 + 0.18 * math.sin(pulsePhase * math.pi))
            : 1.0;
        final strokeWidth = baseStrokeWidth * pulseSwell;
        final ringRadius = baseRadius - strokeWidth / 2;
        final rect = Rect.fromCircle(center: center, radius: ringRadius);

        final segmentPaint = Paint()
          ..color = primeColor.withAlpha((255 * baseOpacity).toInt())
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round;

        // If matching armed prime, add a subtle outer pulse glow
        if (isMatchingArmed) {
          final pulseGlowPaint = Paint()
            ..color = primeColor.withAlpha((120 * baseOpacity).toInt())
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth + 4
            ..strokeCap = StrokeCap.round
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
          canvas.drawArc(
              rect, currentAngle, sweepPerSegment, false, pulseGlowPaint);
        }

        canvas.drawArc(
            rect, currentAngle, sweepPerSegment, false, segmentPaint);

        // Colorblind accessibility glyph along the arc
        if (colorblindMode) {
          final midAngle = currentAngle + sweepPerSegment / 2;
          final glyphCenter = Offset(
            center.dx + ringRadius * math.cos(midAngle),
            center.dy + ringRadius * math.sin(midAngle),
          );
          PrimeGlyphPainter.drawGlyph(
              canvas, glyphCenter, 3.5, primeIdx, Colors.black87);
        }

        currentAngle += sweepPerSegment + gapAngle;
      }
    }

    // ─────────────────────────────────────────────────────────────
    // OVERLAYS: Math Mode Overlay
    // ─────────────────────────────────────────────────────────────
    if (mathMode) {
      final textSpan = TextSpan(
        text: '${tile.value}',
        style: PrimalTypography.mathOverlay.copyWith(
          fontSize: (size.width * 0.30).clamp(10.0, 22.0),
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

    canvas.restore();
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
