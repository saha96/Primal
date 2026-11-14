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

  // Prime Factor Palette (High-contrast, saturated, vibrant 3D sphere colors)
  // Index 0 (Prime 2): Electric Azure / Cyan
  // Index 1 (Prime 3): Royal Violet / Purple
  // Index 2 (Prime 5): Radiant Amber / Gold
  // Index 3 (Prime 7): Emerald Jade
  // Index 4 (Prime 11): Vivid Coral / Rose
  // Index 5 (Prime 13): Deep Orange
  // Index 6 (Prime 17): Bright Sky Blue
  // Index 7 (Prime 19): Electric Lime
  // Index 8 (Prime 23): Hot Magenta
  // Index 9 (Prime 29): Neon Teal
  static const List<Color> primePalette = [
    Color(0xFF00B4D8), // 2: Cyan / Azure
    Color(0xFF9D4EDD), // 3: Royal Purple
    Color(0xFFFFB703), // 5: Radiant Golden Amber
    Color(0xFF06D6A0), // 7: Emerald Green
    Color(0xFFFF007A), // 11: Vivid Rose
    Color(0xFFFB8500), // 13: Neon Orange
    Color(0xFF3A86FF), // 17: Deep Sky Blue
    Color(0xFF70E000), // 19: Electric Lime
    Color(0xFFFF4D6D), // 23: Hot Pink
    Color(0xFF00F5D4), // 29: Vivid Teal
  ];

  /// Dark shade for 3D sphere bottom shadow / ambient occlusion
  static const List<Color> primeDarkShades = [
    Color(0xFF005F73), // 2
    Color(0xFF5A189A), // 3
    Color(0xFFD97706), // 5
    Color(0xFF008170), // 7
    Color(0xFFA0004E), // 11
    Color(0xFF9A3412), // 13
    Color(0xFF1D4ED8), // 17
    Color(0xFF386641), // 19
    Color(0xFF9F1239), // 23
    Color(0xFF0F766E), // 29
  ];

  /// Light tint for 3D sphere top-left highlight
  static const List<Color> primeLightTints = [
    Color(0xFF90E0EF), // 2
    Color(0xFFE0AAFF), // 3
    Color(0xFFFFF3B0), // 5
    Color(0xFFA7F3D0), // 7
    Color(0xFFFFB3D9), // 11
    Color(0xFFFED7AA), // 13
    Color(0xFFBAE6FD), // 17
    Color(0xFFD9F99D), // 19
    Color(0xFFFECDD3), // 23
    Color(0xFF99F6E4), // 29
  ];

  static const Color wildcardColor = Color(0xFFFFD700); // Radiant Gold
  static const Color wildcardLightTint = Color(0xFFFFFBEB);
  static const Color wildcardDarkShade = Color(0xFFB45309);

  /// Get the theme color associated with a prime index
  static Color getPrimeColor(int primeIndex) {
    if (primeIndex == -1) return wildcardColor;
    if (primeIndex < 0) return textMuted;
    return primePalette[primeIndex % primePalette.length];
  }

  /// Get the darker 3D shade for sphere ambient occlusion
  static Color getPrimeDarkShade(int primeIndex) {
    if (primeIndex == -1) return wildcardDarkShade;
    if (primeIndex < 0) return const Color(0xFF1E293B);
    return primeDarkShades[primeIndex % primeDarkShades.length];
  }

  /// Get the lighter 3D tint for sphere highlight
  static Color getPrimeLightTint(int primeIndex) {
    if (primeIndex == -1) return wildcardLightTint;
    if (primeIndex < 0) return Colors.white;
    return primeLightTints[primeIndex % primeLightTints.length];
  }

  /// Subtle glow color with reduced alpha for crystal halos
  static Color getPrimeGlow(int primeIndex) {
    return getPrimeColor(primeIndex).withAlpha(120);
  }
}
