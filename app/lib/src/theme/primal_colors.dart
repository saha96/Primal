import 'package:flutter/material.dart';

/// Semantic Design Tokens for Primal: Factor Chain
/// Extracted from the high-fidelity 3D fantasy casual puzzle visual system.
/// Adheres to design-system and ui-ux-pro-max guidelines.
abstract final class PrimalColors {
  // Surface elevation & Glassmorphism tokens
  static const Color backgroundBase = Color(0xFF0A1026);
  static const Color glassPanel = Color(0x73111C44); // Frosted dark indigo
  static const Color glassPanelLight = Color(0x8A1A2A60);
  static const Color glassBorder = Color(0x528CB4FF); // Luminous cyan-blue rim
  static const Color glassHighlight =
      Color(0x33FFFFFF); // Top specular reflection
  static const Color boardContainer =
      Color(0x990C1533); // Dark center board aura
  static const Color boardGridLine = Color(0x1FFFFFFF);

  // Surface elevation legacy aliases for compatibility
  static const Color surfaceElevated = Color(0xFF131D42);
  static const Color surfaceDark = Color(0xFF131D42);
  static const Color surfaceCard = Color(0xFF182654);
  static const Color surfaceCardBorder = Color(0xFF283F7A);
  static const Color surfaceHighlight = Color(0xFF22356B);

  // Text & Typography tokens
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFC7D3F5);
  static const Color textMuted = Color(0xFF7F91C3);
  static const Color textGold = Color(0xFFFFD54F);

  // Status & Feedback tokens
  static const Color success = Color(0xFF00E676);
  static const Color error = Color(0xFFFF3366);
  static const Color warning = Color(0xFFFFB300);
  static const Color accent = Color(0xFF00E5FF);
  static const Color primaryCyan = Color(0xFF00E5FF);
  static const Color neonCyan = Color(0xFF00E5FF);
  static const Color neonMagenta = Color(0xFFFF007F);
  static const Color solarGold = Color(0xFFFFD700);
  static const Color neonAmber = Color(0xFFFFD700);
  static const Color primePurple = Color(0xFF9D4EDD);

  // Star & Rating tokens
  static const Color starFilled = Color(0xFFFFCA28);
  static const Color starEmpty = Color(0xFF38436B);
  static const Color starGlow = Color(0x80FFD54F);

  // CTA & Action Button tokens
  static const Color ctaGradientStart = Color(0xFFE01A8A); // Vivid Magenta
  static const Color ctaGradientEnd = Color(0xFF7928CA); // Deep Electric Violet
  static const Color ctaBorder = Color(0xFFFFA6DF);
  static const Color badgeYellow = Color(0xFFFFC107);
  static const Color badgeText = Color(0xFF4A2800);

  // Prime Factor Palette (AGENTS.md §4 canonical colors)
  // Index 0 (Prime 2): Cyan #00E5FF (Circle ⬤)
  // Index 1 (Prime 3): Purple/Magenta #D500F9 (Triangle ▲)
  // Index 2 (Prime 5): Solar Amber/Gold #FFAB00 (Square ■)
  // Index 3 (Prime 7): Ruby Red #FF1744 (Diamond ◆)
  static const List<Color> primePalette = [
    Color(0xFF00E5FF), // 2: Cyan
    Color(0xFFD500F9), // 3: Purple / Magenta
    Color(0xFFFFAB00), // 5: Solar Amber / Gold
    Color(0xFFFF1744), // 7: Ruby Red
  ];

  /// Dark shade for 3D sphere bottom shadow / ambient occlusion
  static const List<Color> primeDarkShades = [
    Color(0xFF00838F), // 2
    Color(0xFF8E00A8), // 3
    Color(0xFFC67C00), // 5
    Color(0xFFB71C1C), // 7
  ];

  /// Light tint for 3D sphere top-left highlight
  static const List<Color> primeLightTints = [
    Color(0xFF80F7FF), // 2
    Color(0xFFEA80FC), // 3
    Color(0xFFFFD54F), // 5
    Color(0xFFFF8A80), // 7
  ];

  static const Color wildcardColor = Color(0xFFFFD700); // Radiant Gold
  static const Color wildcardLightTint = Color(0xFFFFFBEB);
  static const Color wildcardDarkShade = Color(0xFFB45309);

  /// Get the theme color associated with a prime index
  static Color getPrimeColor(int primeIndex) {
    if (primeIndex == -1) return wildcardColor;
    if (primeIndex < 0) return textMuted;
    if (primeIndex >= primePalette.length) return wildcardColor;
    return primePalette[primeIndex];
  }

  /// Get the darker 3D shade for sphere ambient occlusion
  static Color getPrimeDarkShade(int primeIndex) {
    if (primeIndex == -1) return wildcardDarkShade;
    if (primeIndex < 0) return const Color(0xFF1E293B);
    if (primeIndex >= primeDarkShades.length) return wildcardDarkShade;
    return primeDarkShades[primeIndex];
  }

  /// Get the lighter 3D tint for sphere highlight
  static Color getPrimeLightTint(int primeIndex) {
    if (primeIndex == -1) return wildcardLightTint;
    if (primeIndex < 0) return Colors.white;
    if (primeIndex >= primeLightTints.length) return wildcardLightTint;
    return primeLightTints[primeIndex];
  }

  /// Subtle glow color with reduced alpha for crystal halos
  static Color getPrimeGlow(int primeIndex) {
    return getPrimeColor(primeIndex).withAlpha(120);
  }
}

/// Centralized Spacing, Radius, and Border Width Tokens
abstract final class PrimalSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;

  static const double radiusSm = 8.0;
  static const double radiusMd = 14.0;
  static const double radiusLg = 20.0;
  static const double radiusXl = 28.0;
  static const double radiusFull = 999.0;

  static const double borderThin = 1.0;
  static const double borderDefault = 1.5;
  static const double borderThick = 2.0;
}
