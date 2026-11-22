import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Palette defining the atmospheric visual identity of a Stage Realm
class RealmPalette {
  final Color skyTop;
  final Color skyMid;
  final Color skyHorizon;
  final Color auroraColor;
  final Color mountainFar;
  final Color mountainNear;
  final Color particleColor;
  final String environmentName;

  const RealmPalette({
    required this.skyTop,
    required this.skyMid,
    required this.skyHorizon,
    required this.auroraColor,
    required this.mountainFar,
    required this.mountainNear,
    required this.particleColor,
    required this.environmentName,
  });

  static const List<RealmPalette> palettes = [
    // Realm 1: Valley of 2 & 3 (Harmonic Amethyst Valley)
    RealmPalette(
      skyTop: Color(0xFF070212),
      skyMid: Color(0xFF16082F),
      skyHorizon: Color(0xFF2C1154),
      auroraColor: Color(0xFF00E5FF),
      mountainFar: Color(0xFF1B0A3A),
      mountainNear: Color(0xFF100524),
      particleColor: Color(0xFFB388FF),
      environmentName: 'Valley of Genesis',
    ),
    // Realm 2: Prismatic 5 & 7 (Emerald Oasis & Ancient Ruins)
    RealmPalette(
      skyTop: Color(0xFF010F0C),
      skyMid: Color(0xFF032B22),
      skyHorizon: Color(0xFF095241),
      auroraColor: Color(0xFFFFD54F),
      mountainFar: Color(0xFF063D31),
      mountainNear: Color(0xFF022119),
      particleColor: Color(0xFF00E676),
      environmentName: 'Prismatic Canopy',
    ),
    // Realm 3: Crystal Spire 11 & 13 (Glacial Sapphire & Neon Spire)
    RealmPalette(
      skyTop: Color(0xFF02071A),
      skyMid: Color(0xFF0C2456),
      skyHorizon: Color(0xFF1E4BB5),
      auroraColor: Color(0xFFE040FB),
      mountainFar: Color(0xFF112E6E),
      mountainNear: Color(0xFF06153B),
      particleColor: Color(0xFF80D8FF),
      environmentName: 'Resonant Spires',
    ),
    // Realm 4: Celestial Zenith (Infinite Solar Corona)
    RealmPalette(
      skyTop: Color(0xFF120200),
      skyMid: Color(0xFF3B0B00),
      skyHorizon: Color(0xFF821A00),
      auroraColor: Color(0xFFFFB300),
      mountainFar: Color(0xFF4A1000),
      mountainNear: Color(0xFF210600),
      particleColor: Color(0xFFFFD54F),
      environmentName: 'Celestial Zenith',
    ),
  ];

  static RealmPalette lerpPalettes(double progress) {
    final clamped = progress.clamp(0.0, 3.0);
    final index = clamped.floor().clamp(0, 2);
    final t = clamped - index;
    final p0 = palettes[index];
    final p1 = palettes[index + 1];

    return RealmPalette(
      skyTop: Color.lerp(p0.skyTop, p1.skyTop, t)!,
      skyMid: Color.lerp(p0.skyMid, p1.skyMid, t)!,
      skyHorizon: Color.lerp(p0.skyHorizon, p1.skyHorizon, t)!,
      auroraColor: Color.lerp(p0.auroraColor, p1.auroraColor, t)!,
      mountainFar: Color.lerp(p0.mountainFar, p1.mountainFar, t)!,
      mountainNear: Color.lerp(p0.mountainNear, p1.mountainNear, t)!,
      particleColor: Color.lerp(p0.particleColor, p1.particleColor, t)!,
      environmentName: t < 0.5 ? p0.environmentName : p1.environmentName,
    );
  }
}

/// Dynamic Procedural Realm Background Painter
/// Smoothly transitions sky gradients, auroras, and parallax mountains as the player scrolls.
class RealmBackgroundPainter extends CustomPainter {
  final double realmProgress; // 0.0 (Realm 1) .. 3.0 (Realm 4)
  final double scrollOffset; // Raw scroll offset for parallax
  final double animationPhase; // 0.0 .. 1.0 for ambient stardust drift

  const RealmBackgroundPainter({
    required this.realmProgress,
    required this.scrollOffset,
    required this.animationPhase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final palette = RealmPalette.lerpPalettes(realmProgress);

    // 1. SKY GRADIENT (Smoothly morphs across realms)
    final skyRect = Rect.fromLTWH(0, 0, w, h);
    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          palette.skyTop,
          palette.skyMid,
          palette.skyHorizon,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(skyRect);
    canvas.drawRect(skyRect, skyPaint);

    // 2. CELESTIAL AURORA RIBBONS
    _drawAurora(canvas, w, h, palette);

    // 3. PARALLAX DISTANT MOUNTAIN SILHOUETTES
    _drawFarMountains(canvas, w, h, palette);

    // 4. PARALLAX NEAR CRYSTAL SPIRES & RIDGES
    _drawNearPeaks(canvas, w, h, palette);

    // 5. LIVING AMBIENT COSMIC PARTICLES
    _drawParticles(canvas, w, h, palette);

    // 6. SUBTLE VIGNETTE (Keeps stage cards readable)
    final vignettePaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.95,
        colors: const [
          Colors.transparent,
          Color(0x80050814),
          Color(0xC003050C),
        ],
        stops: const [0.35, 0.75, 1.0],
      ).createShader(skyRect);
    canvas.drawRect(skyRect, vignettePaint);
  }

  void _drawAurora(Canvas canvas, double w, double h, RealmPalette palette) {
    final t = animationPhase * 2 * math.pi;
    final path = Path();
    path.moveTo(0, h * 0.18 + math.sin(t) * 12.0);
    path.quadraticBezierTo(
      w * 0.25,
      h * 0.12 + math.cos(t * 1.2) * 16.0,
      w * 0.50,
      h * 0.20 + math.sin(t * 0.9) * 14.0,
    );
    path.quadraticBezierTo(
      w * 0.75,
      h * 0.26 + math.cos(t * 1.1) * 18.0,
      w,
      h * 0.16 + math.sin(t * 1.3) * 12.0,
    );
    path.lineTo(w, h * 0.40);
    path.lineTo(0, h * 0.40);
    path.close();

    final auroraPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          palette.auroraColor.withAlpha(70),
          palette.auroraColor.withAlpha(30),
          palette.auroraColor.withAlpha(0),
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Rect.fromLTWH(0, h * 0.1, w, h * 0.35))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);

    canvas.drawPath(path, auroraPaint);
  }

  void _drawFarMountains(
      Canvas canvas, double w, double h, RealmPalette palette) {
    // Pure vertical parallax: mountains shift vertically as player journeys through stages
    final parallaxY = (scrollOffset * 0.015).clamp(0.0, h * 0.14);

    final path = Path();
    path.moveTo(-w * 0.1, h * 0.60);
    path.lineTo(-w * 0.1, h * 0.52 - parallaxY);

    final step = w / 5.0;
    for (int i = 0; i <= 6; i++) {
      final x = i * step;
      final peakY = (i % 2 == 0) ? h * 0.44 : h * 0.49;
      path.lineTo(x, peakY - parallaxY);
      path.lineTo(x + step * 0.5, h * 0.53 - parallaxY * 0.7);
    }

    path.lineTo(w + step, h);
    path.lineTo(-w * 0.1, h);
    path.close();

    final paint = Paint()
      ..color = palette.mountainFar.withAlpha(190)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, paint);
  }

  void _drawNearPeaks(Canvas canvas, double w, double h, RealmPalette palette) {
    // Near peaks move faster vertically than far peaks for strong vertical depth
    final parallaxY = (scrollOffset * 0.03).clamp(0.0, h * 0.20);

    final path = Path();
    path.moveTo(-w * 0.1, h * 0.66);

    final step = w / 4.0;
    for (int i = 0; i <= 5; i++) {
      final x = i * step;
      final peakY = (i % 2 == 1) ? h * 0.58 : h * 0.62;
      path.lineTo(x, peakY - parallaxY);
      path.lineTo(x + step * 0.5, h * 0.65 - parallaxY * 0.6);
    }

    path.lineTo(w + step, h);
    path.lineTo(-w * 0.1, h);
    path.close();

    final paint = Paint()
      ..color = palette.mountainNear.withAlpha(240)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, paint);
  }

  void _drawParticles(Canvas canvas, double w, double h, RealmPalette palette) {
    const int count = 32;
    for (int i = 0; i < count; i++) {
      final seed = i * 137.5;
      final baseX = (math.sin(seed) * 0.5 + 0.5) * w;
      // Direct vertical streaming driven by scroll offset and animation drift
      final verticalTravel = scrollOffset * 0.25;
      final rawY =
          ((seed * 17.3 + verticalTravel) % h) - (animationPhase * h * 0.3);
      final y = (rawY < 0 ? rawY + h : rawY) % h;
      final size = 1.4 + (math.cos(seed) * 0.5 + 0.5) * 2.2;
      final alpha =
          (math.sin(seed + animationPhase * math.pi * 2) * 0.35 + 0.65)
              .clamp(0.2, 1.0);

      final pPaint = Paint()
        ..color = palette.particleColor.withAlpha((alpha * 190).toInt())
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      canvas.drawCircle(Offset(baseX, y), size, pPaint);
    }
  }

  @override
  bool shouldRepaint(covariant RealmBackgroundPainter oldDelegate) {
    return oldDelegate.realmProgress != realmProgress ||
        oldDelegate.scrollOffset != scrollOffset ||
        oldDelegate.animationPhase != animationPhase;
  }
}
