import 'package:flutter/material.dart';
import 'primal_colors.dart';

/// Typography hierarchy for Primal: Factor Chain
/// Enforces tabular numerals for all metrics, stats, and scores.
abstract final class PrimalTypography {
  static const TextStyle displayLarge = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    color: PrimalColors.textPrimary,
  );

  static const TextStyle displayMedium = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: PrimalColors.textPrimary,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    color: PrimalColors.textPrimary,
  );

  static const TextStyle headline1 = displayLarge;
  static const TextStyle headline3 = titleMedium;
  static const TextStyle body = bodyMedium;
  static const TextStyle bodyBold = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: PrimalColors.textPrimary,
  );
  static const TextStyle button = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.1,
    color: PrimalColors.textSecondary,
    height: 1.4,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.8,
    color: PrimalColors.textMuted,
  );

  /// Tabular numbers ensure alignment and prevent jitter during score animations
  static const TextStyle statValue = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    color: PrimalColors.textPrimary,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle mathOverlay = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w900,
    color: Colors.white,
    fontFeatures: [FontFeature.tabularFigures()],
    shadows: [
      Shadow(
        blurRadius: 4,
        color: Colors.black87,
        offset: Offset(0, 1),
      ),
    ],
  );

  /// Celebratory pop-art header for chain reaction cascade card
  static const TextStyle cascadeBanner = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w900,
    color: Color(0xFFFFE600), // Sunshine Yellow
    letterSpacing: -0.5,
    shadows: [
      Shadow(
        blurRadius: 0,
        color: Color(0xFF4A0E4E), // Deep Violet outline drop
        offset: Offset(2, 2.5),
      ),
      Shadow(
        blurRadius: 8,
        color: Color(0xAA9C27B0), // Purple aura
        offset: Offset(0, 0),
      ),
    ],
  );

  /// Logo typography with bubbly 3D presence
  static const TextStyle logoTitle = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w900,
    color: Colors.white,
    letterSpacing: 0.5,
    shadows: [
      Shadow(
        blurRadius: 6,
        color: Color(0xFF4A148C),
        offset: Offset(0, 3),
      ),
    ],
  );

  /// Juicy CTA button label
  static const TextStyle ctaButton = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    color: Colors.white,
    letterSpacing: 0.2,
    shadows: [
      Shadow(
        blurRadius: 4,
        color: Color(0x66000000),
        offset: Offset(0, 1.5),
      ),
    ],
  );
}
