import 'dart:math' as math;
import 'package:flutter/material.dart';

/// CustomPainter that renders a rich, luminous fantasy landscape background
/// inspired by casual fantasy puzzle worlds (floating islands, castle spires,
/// waterfalls, clouds, and mossy foreground cliffs).
///
/// Pure vector painting with zero external asset dependencies, zero network calls,
/// fully responsive across mobile portrait and desktop landscape screens.
class FantasyLandscapePainter extends CustomPainter {
  final double animationPhase; // 0.0 .. 1.0 for subtle floating drift

  FantasyLandscapePainter({this.animationPhase = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. SKY GRADIENT (Bright sapphire to radiant azure horizon)
    final skyRect = Rect.fromLTWH(0, 0, w, h);
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF1E3C72), // Deep azure
          Color(0xFF2A5298), // Bright sapphire
          Color(0xFF6DD5FA), // Light azure
          Color(0xFFB0E0E6), // Morning mist
        ],
        stops: [0.0, 0.35, 0.75, 1.0],
      ).createShader(skyRect);
    canvas.drawRect(skyRect, skyPaint);

    // 2. SOFT BACKGROUND CLOUDS
    _drawClouds(canvas, w, h);

    // 3. FLOATING ISLANDS WITH CASTLE & WATERFALLS
    _drawFloatingIslands(canvas, w, h);

    // 4. FOREGROUND CLIFFS & FOLIAGE (Framing bottom corners)
    _drawForegroundCliffs(canvas, w, h);

    // 5. CENTER INDIGO VIGNETTE (Ensures crisp readability for game board)
    final centerAuraPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.85,
        colors: [
          const Color(0xDE0A1028), // 87% dark indigo center
          const Color(0xB30C1433), // 70% mid indigo
          const Color(0x330C1433), // 20% outer edge
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 0.85, 1.0],
      ).createShader(skyRect);
    canvas.drawRect(skyRect, centerAuraPaint);

    // 6. AMBIENT SPARKLES / LIGHT MOTES
    _drawSparkles(canvas, w, h);
  }

  void _drawClouds(Canvas canvas, double w, double h) {
    final cloudPaint = Paint()
      ..color = Colors.white.withAlpha(90)
      ..style = PaintingStyle.fill;

    // Midground cloud puffs
    final path = Path();
    path.moveTo(0, h * 0.45);
    path.quadraticBezierTo(w * 0.15, h * 0.40, w * 0.30, h * 0.44);
    path.quadraticBezierTo(w * 0.45, h * 0.38, w * 0.60, h * 0.43);
    path.quadraticBezierTo(w * 0.80, h * 0.39, w, h * 0.46);
    path.lineTo(w, h * 0.65);
    path.lineTo(0, h * 0.65);
    path.close();
    canvas.drawPath(path, cloudPaint);

    // Soft misty lower clouds
    final mistPaint = Paint()
      ..color = const Color(0xFFE0F2FE).withAlpha(120)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.52),
        width: w * 1.1,
        height: h * 0.22,
      ),
      mistPaint,
    );
  }

  void _drawFloatingIslands(Canvas canvas, double w, double h) {
    final floatY = math.sin(animationPhase * 2 * math.pi) * 3.0;

    // A. Left Floating Island with Waterfall
    _drawIsland(
      canvas,
      center: Offset(w * 0.14, h * 0.28 + floatY),
      width: w * 0.22,
      height: h * 0.12,
      hasWaterfall: true,
      foliageColor: const Color(0xFF48BB78),
      rockColor: const Color(0xFF4A5568),
    );

    // B. Right Castle Island (Perched high right)
    _drawCastleIsland(
      canvas,
      center: Offset(w * 0.86, h * 0.24 - floatY),
      width: w * 0.26,
      height: h * 0.14,
    );

    // C. Distant Tiny Floating Rocks
    _drawIsland(
      canvas,
      center: Offset(w * 0.26, h * 0.22 + floatY * 0.5),
      width: w * 0.08,
      height: h * 0.05,
      hasWaterfall: false,
      foliageColor: const Color(0xFF68D391),
      rockColor: const Color(0xFF718096),
    );
  }

  void _drawIsland(
    Canvas canvas, {
    required Offset center,
    required double width,
    required double height,
    required bool hasWaterfall,
    required Color foliageColor,
    required Color rockColor,
  }) {
    // Rocky cone base pointing downward
    final rockPath = Path();
    rockPath.moveTo(center.dx - width * 0.5, center.dy);
    rockPath.quadraticBezierTo(
      center.dx - width * 0.2,
      center.dy + height * 0.9,
      center.dx,
      center.dy + height * 1.1,
    );
    rockPath.quadraticBezierTo(
      center.dx + width * 0.2,
      center.dy + height * 0.9,
      center.dx + width * 0.5,
      center.dy,
    );
    rockPath.close();

    final rockPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [rockColor, const Color(0xFF2D3748)],
      ).createShader(rockPath.getBounds());
    canvas.drawPath(rockPath, rockPaint);

    // Lush green top plateau
    final grassRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy - height * 0.08),
      width: width * 1.05,
      height: height * 0.35,
    );
    final grassPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [foliageColor, const Color(0xFF2F855A)],
      ).createShader(grassRect);
    canvas.drawOval(grassRect, grassPaint);

    // Optional waterfall falling down from edge
    if (hasWaterfall) {
      final waterPath = Path();
      waterPath.moveTo(center.dx - width * 0.15, center.dy);
      waterPath.lineTo(center.dx - width * 0.12, center.dy + height * 1.6);
      waterPath.lineTo(center.dx - width * 0.08, center.dy + height * 1.6);
      waterPath.lineTo(center.dx - width * 0.06, center.dy);
      waterPath.close();

      final waterPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE0F7FA),
            Color(0xFF80DEEA),
            Color(0x0080DEEA),
          ],
        ).createShader(waterPath.getBounds());
      canvas.drawPath(waterPath, waterPaint);
    }
  }

  void _drawCastleIsland(
    Canvas canvas, {
    required Offset center,
    required double width,
    required double height,
  }) {
    // Castle spires
    final spirePaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..style = PaintingStyle.fill;
    final roofPaint = Paint()
      ..color = const Color(0xFF6B46C1)
      ..style = PaintingStyle.fill;

    final cx = center.dx;
    final cy = center.dy - height * 0.15;

    // Main tower
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(cx, cy - height * 0.4),
            width: width * 0.22,
            height: height * 0.7),
        const Radius.circular(4),
      ),
      spirePaint,
    );
    // Main roof cone
    final roof1 = Path();
    roof1.moveTo(cx - width * 0.14, cy - height * 0.75);
    roof1.lineTo(cx + width * 0.14, cy - height * 0.75);
    roof1.lineTo(cx, cy - height * 1.25);
    roof1.close();
    canvas.drawPath(roof1, roofPaint);

    // Left turret
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(cx - width * 0.2, cy - height * 0.3),
            width: width * 0.14,
            height: height * 0.5),
        const Radius.circular(3),
      ),
      spirePaint,
    );
    final roof2 = Path();
    roof2.moveTo(cx - width * 0.29, cy - height * 0.55);
    roof2.lineTo(cx - width * 0.11, cy - height * 0.55);
    roof2.lineTo(cx - width * 0.2, cy - height * 0.95);
    roof2.close();
    canvas.drawPath(roof2, roofPaint);

    // Base island
    _drawIsland(
      canvas,
      center: center,
      width: width,
      height: height,
      hasWaterfall: false,
      foliageColor: const Color(0xFF48BB78),
      rockColor: const Color(0xFF4A5568),
    );
  }

  void _drawForegroundCliffs(Canvas canvas, double w, double h) {
    // Bottom left cliff with rich green leaves
    final leftCliffPath = Path();
    leftCliffPath.moveTo(0, h * 0.75);
    leftCliffPath.quadraticBezierTo(w * 0.12, h * 0.82, w * 0.18, h);
    leftCliffPath.lineTo(0, h);
    leftCliffPath.close();

    final cliffPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF276749), Color(0xFF1C4532), Color(0xFF0F291E)],
      ).createShader(leftCliffPath.getBounds());
    canvas.drawPath(leftCliffPath, cliffPaint);

    // Bottom right cliff
    final rightCliffPath = Path();
    rightCliffPath.moveTo(w, h * 0.78);
    rightCliffPath.quadraticBezierTo(w * 0.88, h * 0.84, w * 0.82, h);
    rightCliffPath.lineTo(w, h);
    rightCliffPath.close();

    canvas.drawPath(rightCliffPath, cliffPaint);
  }

  void _drawSparkles(Canvas canvas, double w, double h) {
    final sparklePaint = Paint()
      ..color = Colors.white.withAlpha(160)
      ..style = PaintingStyle.fill;

    final sparkleOffsets = [
      Offset(w * 0.08, h * 0.18),
      Offset(w * 0.22, h * 0.12),
      Offset(w * 0.78, h * 0.15),
      Offset(w * 0.92, h * 0.28),
      Offset(w * 0.15, h * 0.65),
      Offset(w * 0.85, h * 0.68),
    ];

    for (int i = 0; i < sparkleOffsets.length; i++) {
      final pos = sparkleOffsets[i];
      final twinkle = 0.5 + 0.5 * math.sin(animationPhase * 2 * math.pi + i);
      final radius = 2.0 * twinkle;

      // Draw 4-point star
      final star = Path();
      star.moveTo(pos.dx, pos.dy - radius * 2);
      star.quadraticBezierTo(pos.dx, pos.dy, pos.dx + radius * 2, pos.dy);
      star.quadraticBezierTo(pos.dx, pos.dy, pos.dx, pos.dy + radius * 2);
      star.quadraticBezierTo(pos.dx, pos.dy, pos.dx - radius * 2, pos.dy);
      star.quadraticBezierTo(pos.dx, pos.dy, pos.dx, pos.dy - radius * 2);
      star.close();

      canvas.drawPath(star, sparklePaint);
    }
  }

  @override
  bool shouldRepaint(covariant FantasyLandscapePainter oldDelegate) {
    return oldDelegate.animationPhase != animationPhase;
  }
}
