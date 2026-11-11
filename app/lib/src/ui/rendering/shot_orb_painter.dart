import 'package:flutter/material.dart';
import '../../theme/primal_colors.dart';
import '../../theme/primal_typography.dart';
import 'prime_glyph_painter.dart';

/// CustomPainter rendering the active and queued shot ammo orbs.
/// Conforms to the Solid Disc visual grammar (solid prime ammo).
class ShotOrbPainter extends CustomPainter {
  final int primeIndex;
  final int primeValue;
  final bool isArmed;
  final bool colorblindMode;

  ShotOrbPainter({
    required this.primeIndex,
    required this.primeValue,
    this.isArmed = false,
    this.colorblindMode = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2;
    final color = PrimalColors.getPrimeColor(primeIndex);

    // Glowing halo for armed shot
    if (isArmed) {
      final glowPaint = Paint()
        ..color = color.withAlpha(140)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
      canvas.drawCircle(center, radius + 4, glowPaint);
    }

    // Outer accent rim
    final rimPaint = Paint()
      ..color = isArmed ? Colors.white : color
      ..style = PaintingStyle.stroke
      ..strokeWidth = isArmed ? 2.5 : 1.5;
    canvas.drawCircle(center, radius, rimPaint);

    // Solid core fill with slight transparency
    final fillPaint = Paint()
      ..color = color.withAlpha(isArmed ? 200 : 100)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius - 1, fillPaint);

    // Specular highlight
    final specularPaint = Paint()
      ..color = Colors.white.withAlpha(isArmed ? 160 : 80)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(center.dx - radius * 0.35, center.dy - radius * 0.35),
      radius * 0.25,
      specularPaint,
    );

    // Numeric value
    final textSpan = TextSpan(
      text: '$primeValue',
      style: PrimalTypography.statValue.copyWith(
        fontSize: isArmed ? 18 : 13,
        color: Colors.white,
        shadows: const [
          Shadow(blurRadius: 4, color: Colors.black87, offset: Offset(0, 1)),
        ],
      ),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2,
          center.dy - textPainter.height / 2),
    );

    // Optional colorblind glyph dot at top right
    if (colorblindMode) {
      final glyphCenter =
          Offset(center.dx + radius * 0.5, center.dy - radius * 0.5);
      PrimeGlyphPainter.drawGlyph(
          canvas, glyphCenter, 3.0, primeIndex, Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant ShotOrbPainter oldDelegate) {
    return oldDelegate.primeIndex != primeIndex ||
        oldDelegate.primeValue != primeValue ||
        oldDelegate.isArmed != isArmed ||
        oldDelegate.colorblindMode != colorblindMode;
  }
}
