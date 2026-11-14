import 'package:flutter/material.dart';
import '../../theme/primal_colors.dart';
import '../../theme/primal_typography.dart';
import 'prime_glyph_painter.dart';

/// CustomPainter rendering 3D glossy marble ammo orbs with specular reflections.
/// Used in the "Next Shots" queue and launcher.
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
    final lightTint = PrimalColors.getPrimeLightTint(primeIndex);
    final darkShade = PrimalColors.getPrimeDarkShade(primeIndex);

    // 1. Glowing outer halo
    if (isArmed) {
      final glowPaint = Paint()
        ..color = color.withAlpha(160)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
      canvas.drawCircle(center, radius + 6, glowPaint);
    }

    // 2. 3D Spherical Radial Gradient
    final spherePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.35),
        radius: 0.95,
        colors: [
          lightTint,
          color,
          darkShade,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, spherePaint);

    // 3. Bottom-Right Ambient Bounce Light
    final bouncePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.45, 0.45),
        radius: 0.6,
        colors: [
          lightTint.withAlpha(90),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, bouncePaint);

    // 4. Brilliant Top-Left Specular Highlight
    final lightOffset = Offset(
      center.dx - radius * 0.32,
      center.dy - radius * 0.32,
    );
    final specularPaint = Paint()
      ..color = Colors.white.withAlpha(isArmed ? 240 : 180)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: lightOffset,
        width: radius * 0.45,
        height: radius * 0.30,
      ),
      specularPaint,
    );

    // Secondary gloss dot
    canvas.drawCircle(
      Offset(lightOffset.dx + radius * 0.20, lightOffset.dy + radius * 0.12),
      radius * 0.08,
      specularPaint,
    );

    // 5. Crisp Outer Glass Rim
    final rimPaint = Paint()
      ..color = Colors.white.withAlpha(isArmed ? 220 : 120)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isArmed ? 2.2 : 1.2;
    canvas.drawCircle(center, radius, rimPaint);

    // 6. Numeric value text or Wildcard star with drop shadow
    final isWildcard = primeIndex == -1;
    final textSpan = TextSpan(
      text: isWildcard ? '✦' : '$primeValue',
      style: PrimalTypography.statValue.copyWith(
        fontSize: (radius * (isWildcard ? 0.95 : 0.72)).clamp(11.0, 24.0),
        fontWeight: FontWeight.w900,
        color: isWildcard ? const Color(0xFFFFF9C4) : Colors.white,
        shadows: const [
          Shadow(blurRadius: 4, color: Colors.black87, offset: Offset(0, 1.5)),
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
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );

    // 7. Optional colorblind glyph dot at top right
    if (colorblindMode) {
      final glyphCenter =
          Offset(center.dx + radius * 0.5, center.dy - radius * 0.5);
      PrimeGlyphPainter.drawGlyph(
        canvas,
        glyphCenter,
        3.0,
        primeIndex,
        Colors.white,
      );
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
