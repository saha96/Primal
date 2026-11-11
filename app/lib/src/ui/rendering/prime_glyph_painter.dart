import 'package:flutter/material.dart';

/// Renders geometric accessibility glyphs for prime factors to guarantee
/// 100% colorblind accessibility without requiring math mode.
abstract final class PrimeGlyphPainter {
  /// Renders a small geometric glyph representing the prime factor
  /// Prime 2 (idx 0): Circle
  /// Prime 3 (idx 1): Triangle
  /// Prime 5 (idx 2): Diamond
  /// Prime 7 (idx 3): Square
  /// Prime 11+ (idx >= 4): Dot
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
      case 0: // 2: Circle
        canvas.drawCircle(center, radius, paint);
        break;
      case 1: // 3: Upward Triangle
        final path = Path()
          ..moveTo(center.dx, center.dy - radius)
          ..lineTo(center.dx + radius * 0.866, center.dy + radius * 0.5)
          ..lineTo(center.dx - radius * 0.866, center.dy + radius * 0.5)
          ..close();
        canvas.drawPath(path, paint);
        break;
      case 2: // 5: Diamond
        final path = Path()
          ..moveTo(center.dx, center.dy - radius)
          ..lineTo(center.dx + radius, center.dy)
          ..lineTo(center.dx, center.dy + radius)
          ..lineTo(center.dx - radius, center.dy)
          ..close();
        canvas.drawPath(path, paint);
        break;
      case 3: // 7: Square
        final rect = Rect.fromCenter(
            center: center, width: radius * 1.5, height: radius * 1.5);
        canvas.drawRect(rect, paint);
        break;
      default: // 11+: Dot
        canvas.drawCircle(center, radius * 0.7, paint);
        break;
    }
  }
}
