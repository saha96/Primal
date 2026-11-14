import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Expressive emotional moods of the Sparky mascot companion.
enum SparkyMood {
  happy,
  tense,
  victorious,
  fever,
}

/// CustomPainter rendering Sparky: an adorable, living 2D crystal spark companion.
class SparkyPainter extends CustomPainter {
  final SparkyMood mood;
  final double hoverOffset; // 0.0 to 1.0 sine wave
  final double blinkProgress; // 0.0 (open) to 1.0 (shut)
  final double feverPulse; // 0.0 to 1.0 rapid pulsation
  final Color primaryGlow;

  SparkyPainter({
    required this.mood,
    required this.hoverOffset,
    required this.blinkProgress,
    required this.feverPulse,
    this.primaryGlow = const Color(0xFF00E5FF),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + (hoverOffset * 4.0);
    final radius = size.width * 0.38;

    // 1. Aura & Glow
    final glowColor = switch (mood) {
      SparkyMood.happy => primaryGlow.withValues(alpha: 0.35),
      SparkyMood.tense => const Color(0xFFFF9800).withValues(alpha: 0.45),
      SparkyMood.victorious => const Color(0xFFFFD700).withValues(alpha: 0.5),
      SparkyMood.fever => const Color(0xFFFF00E5).withValues(alpha: 0.6),
    };

    final glowPaint = Paint()
      ..color = glowColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(Offset(cx, cy), radius * 1.25, glowPaint);

    // 2. Crystal Gem Body (Diamond / Hexagon silhouette)
    final bodyPath = Path();
    final points = 6;
    for (int i = 0; i < points; i++) {
      final angle = (i * 2 * math.pi / points) - (math.pi / 2);
      final r = (i % 2 == 0) ? radius : radius * 0.85;
      final px = cx + r * math.cos(angle);
      final py = cy + r * math.sin(angle);
      if (i == 0) {
        bodyPath.moveTo(px, py);
      } else {
        bodyPath.lineTo(px, py);
      }
    }
    bodyPath.close();

    final bodyGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: switch (mood) {
        SparkyMood.happy => [
            const Color(0xFF80D8FF),
            const Color(0xFF0091EA),
            const Color(0xFF004D40),
          ],
        SparkyMood.tense => [
            const Color(0xFFFFE082),
            const Color(0xFFFF9800),
            const Color(0xFFE65100),
          ],
        SparkyMood.victorious => [
            const Color(0xFFFFF9C4),
            const Color(0xFFFFD600),
            const Color(0xFFFF6D00),
          ],
        SparkyMood.fever => [
            const Color(0xFFEA80FC),
            const Color(0xFFAA00FF),
            const Color(0xFF00E5FF),
          ],
      },
    );

    final bodyPaint = Paint()
      ..shader = bodyGradient.createShader(
        Rect.fromCircle(center: Offset(cx, cy), radius: radius),
      )
      ..style = PaintingStyle.fill;
    canvas.drawPath(bodyPath, bodyPaint);

    // Facet Highlight lines
    final facetPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawPath(bodyPath, facetPaint);

    // 3. Antennae / Horns
    final antennaPaint = Paint()
      ..color = switch (mood) {
        SparkyMood.tense => const Color(0xFFFF5252),
        SparkyMood.fever => const Color(0xFFFFD700),
        _ => Colors.white,
      }
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(cx - radius * 0.4, cy - radius * 0.7),
      Offset(cx - radius * 0.7, cy - radius * 1.3),
      antennaPaint,
    );
    canvas.drawLine(
      Offset(cx + radius * 0.4, cy - radius * 0.7),
      Offset(cx + radius * 0.7, cy - radius * 1.3),
      antennaPaint,
    );
    // Antenna spark tips
    canvas.drawCircle(
      Offset(cx - radius * 0.7, cy - radius * 1.3),
      3.0,
      Paint()..color = const Color(0xFFFFD700),
    );
    canvas.drawCircle(
      Offset(cx + radius * 0.7, cy - radius * 1.3),
      3.0,
      Paint()..color = const Color(0xFFFFD700),
    );

    // 4. Expressive Eyes
    final eyeSpacing = radius * 0.38;
    final eyeY = cy - radius * 0.1;
    final eyeHeight = (1.0 - blinkProgress).clamp(0.1, 1.0);

    if (mood == SparkyMood.fever) {
      // Sleek Neon Sunglasses
      final glassesPaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.85)
        ..style = PaintingStyle.fill;
      final glassesBorder = Paint()
        ..color = const Color(0xFF00E5FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;

      final glassesRect = Rect.fromCenter(
        center: Offset(cx, eyeY),
        width: radius * 1.2,
        height: radius * 0.4,
      );
      final rrect =
          RRect.fromRectAndRadius(glassesRect, const Radius.circular(4));
      canvas.drawRRect(rrect, glassesPaint);
      canvas.drawRRect(rrect, glassesBorder);
    } else if (mood == SparkyMood.victorious) {
      // Beaming Joyful Curved Eyes (^ ^)
      final happyEyePaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;

      final leftEye = Path()
        ..moveTo(cx - eyeSpacing - 5, eyeY)
        ..quadraticBezierTo(
            cx - eyeSpacing, eyeY - 6, cx - eyeSpacing + 5, eyeY);
      final rightEye = Path()
        ..moveTo(cx + eyeSpacing - 5, eyeY)
        ..quadraticBezierTo(
            cx + eyeSpacing, eyeY - 6, cx + eyeSpacing + 5, eyeY);
      canvas.drawPath(leftEye, happyEyePaint);
      canvas.drawPath(rightEye, happyEyePaint);
    } else {
      // Normal / Tense Eyes with Pupil and Catchlight
      final eyeR = mood == SparkyMood.tense ? 5.5 : 4.5;
      final eyePaint = Paint()..color = Colors.white;
      final pupilPaint = Paint()..color = const Color(0xFF1A237E);
      final catchlightPaint = Paint()..color = Colors.white;

      for (final eyeX in [cx - eyeSpacing, cx + eyeSpacing]) {
        canvas.save();
        canvas.translate(eyeX, eyeY);
        canvas.scale(1.0, eyeHeight);

        canvas.drawCircle(Offset.zero, eyeR, eyePaint);
        canvas.drawCircle(Offset(0, mood == SparkyMood.tense ? -1 : 0),
            eyeR * 0.65, pupilPaint);
        canvas.drawCircle(
            Offset(eyeR * 0.3, -eyeR * 0.3), eyeR * 0.28, catchlightPaint);

        canvas.restore();
      }

      // Tense sweat drop
      if (mood == SparkyMood.tense) {
        final sweatPaint = Paint()..color = const Color(0xFF40C4FF);
        canvas.drawCircle(
            Offset(cx + radius * 0.7, cy - radius * 0.3), 3.0, sweatPaint);
      }
    }

    // 5. Cute Smile Mouth
    if (mood != SparkyMood.tense && mood != SparkyMood.fever) {
      final mouthPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;

      final mouth = Path()
        ..moveTo(cx - 4, cy + radius * 0.3)
        ..quadraticBezierTo(cx, cy + radius * 0.45, cx + 4, cy + radius * 0.3);
      canvas.drawPath(mouth, mouthPaint);
    }
  }

  @override
  bool shouldRepaint(covariant SparkyPainter oldDelegate) {
    return oldDelegate.mood != mood ||
        oldDelegate.hoverOffset != hoverOffset ||
        oldDelegate.blinkProgress != blinkProgress ||
        oldDelegate.feverPulse != feverPulse;
  }
}
