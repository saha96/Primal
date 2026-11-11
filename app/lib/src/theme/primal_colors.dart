import 'package:flutter/material.dart';

/// Semantic Design Tokens for Primal: Factor Chain
/// Following design-system and ui-ux-pro-max guidelines.
abstract final class PrimalColors {
  // Background & Surface elevation tokens
  static const Color backgroundBase = Color(0xFF080C16);
  static const Color surfaceElevated = Color(0xFF0F172A);
  static const Color surfaceCard = Color(0xFF162032);
  static const Color surfaceCardBorder = Color(0xFF23324E);
  static const Color surfaceHighlight = Color(0xFF1E2D45);

  // Text & Typography tokens
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  // Status & Feedback tokens
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color accent = Color(0xFF00E5FF);

  // Prime Factor Palette (High-contrast, saturated, colorblind distinguishable)
  static const List<Color> primePalette = [
    Color(0xFF00E5FF), // 2: Electric Cyan
    Color(0xFFFFB300), // 3: Radiant Amber
    Color(0xFFFF1744), // 5: Vivid Rose
    Color(0xFF00E676), // 7: Emerald Green
    Color(0xFF7C4DFF), // 11: Royal Violet
    Color(0xFFFF6D00), // 13: Neon Coral
    Color(0xFF2979FF), // 17: Pure Azure
    Color(0xFFAEEA00), // 19: Electric Lime
    Color(0xFFFF4081), // 23: Hot Pink
    Color(0xFF1DE9B6), // 29: Vivid Teal
  ];

  /// Get the theme color associated with a prime index
  static Color getPrimeColor(int primeIndex) {
    if (primeIndex < 0) return textMuted;
    return primePalette[primeIndex % primePalette.length];
  }

  /// Subtle glow color with reduced alpha for crystal halos
  static Color getPrimeGlow(int primeIndex) {
    return getPrimeColor(primeIndex).withAlpha(100);
  }
}
