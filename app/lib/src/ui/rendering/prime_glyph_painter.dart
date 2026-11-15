import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Renders geometric accessibility glyphs for prime factors to guarantee
/// 100% colorblind accessibility without requiring math mode.
/// Standardized per AGENTS.md §4:
/// - Prime 2 (idx 0): Circle ⬤
/// - Prime 3 (idx 1): Triangle ▲
/// - Prime 5 (idx 2): Square ■
/// - Prime 7 (idx 3): Diamond ◆
/// - Prime 11+ (idx >= 4): 5-Pointed Star ✦
abstract final class PrimeGlyphPainter {
  /// Renders a small geometric glyph representing the prime factor
  static void drawGlyph(
    Canvas canvas,
    Offset center,
    double radius,
    int primeIndex,
    Color color,
  ) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    switch (primeIndex) {
      case 0: // Prime 2: Circle
        canvas.drawCircle(center, radius, paint);
        break;
      case 1: // Prime 3: Upward Triangle
        final path = Path()
          ..moveTo(center.dx, center.dy - radius)
          ..lineTo(center.dx + radius * 0.866, center.dy + radius * 0.5)
          ..lineTo(center.dx - radius * 0.866, center.dy + radius * 0.5)
          ..close();
        canvas.drawPath(path, paint);
        break;
      case 2: // Prime 5: Square (per AGENTS.md §4)
        final rect = Rect.fromCenter(
            center: center, width: radius * 1.5, height: radius * 1.5);
        canvas.drawRect(rect, paint);
        break;
      case 3: // Prime 7: Diamond (per AGENTS.md §4)
        final path = Path()
          ..moveTo(center.dx, center.dy - radius * 1.1)
          ..lineTo(center.dx + radius * 1.1, center.dy)
          ..lineTo(center.dx, center.dy + radius * 1.1)
          ..lineTo(center.dx - radius * 1.1, center.dy)
          ..close();
        canvas.drawPath(path, paint);
        break;
      default: // Prime 11+ / Wildcard: 5-Pointed Star
        final starPath = Path();
        const int points = 5;
        final double innerR = radius * 0.45;
        final double outerR = radius * 1.1;
        for (int i = 0; i < points * 2; i++) {
          final r = i.isEven ? outerR : innerR;
          final angle = -math.pi / 2 + i * (math.pi / points);
          final x = center.dx + r * math.cos(angle);
          final y = center.dy + r * math.sin(angle);
          if (i == 0) {
            starPath.moveTo(x, y);
          } else {
            starPath.lineTo(x, y);
          }
        }
        starPath.close();
        canvas.drawPath(starPath, paint);
        break;
    }
  }
}
