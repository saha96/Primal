import 'package:flutter/material.dart';
import 'primal_colors.dart';
import 'primal_typography.dart';

/// App theme configuring material components to the Primal design language.
abstract final class PrimalTheme {
  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: PrimalColors.backgroundBase,
      colorScheme: const ColorScheme.dark(
        primary: PrimalColors.accent,
        surface: PrimalColors.surfaceElevated,
        surfaceContainerHighest: PrimalColors.surfaceCard,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: PrimalColors.surfaceElevated,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: PrimalTypography.titleMedium,
        iconTheme: IconThemeData(color: PrimalColors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: PrimalColors.surfaceCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: PrimalColors.surfaceCardBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: PrimalColors.surfaceElevated,
        elevation: 16,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: PrimalColors.surfaceCardBorder),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PrimalColors.accent;
          }
          return PrimalColors.textMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PrimalColors.accent.withAlpha(80);
          }
          return PrimalColors.surfaceHighlight;
        }),
      ),
    );
  }
}
