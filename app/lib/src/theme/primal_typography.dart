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
}
