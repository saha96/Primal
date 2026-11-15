import 'package:flutter/material.dart';
import 'package:primal_core/primal_core.dart';
import '../../theme/primal_colors.dart';

/// Overhauled Top Chrome Bar adhering to the 3D Fantasy Casual Game aesthetic:
/// - Left: 3D Bubbly "Primal" Logo with orbiting sparkles & gems
/// - Center: "Level X" Capsule with 3-Star Rating and gold progress bar
/// - Right: Moves Capsule with ⚡ Lightning Bolt + Circular Glass Pause Button
class TopChromeBar extends StatelessWidget {
  final GameMode mode;
  final int stage;
  final int score;
  final int shotsRemaining;
  final int shotsUntilRow;
  final int maxChain;
  final int winStreak;
  final bool overdriveActive;
  final bool canUndo;
  final ValueChanged<GameMode> onModeChanged;
  final VoidCallback? onOpenModeSelector;
  final VoidCallback onUndo;
  final VoidCallback onSettings;
  final VoidCallback? onPause;
  final VoidCallback onRestart;
  final VoidCallback? onHome;

  const TopChromeBar({
    super.key,
    required this.mode,
    required this.stage,
    required this.score,
    required this.shotsRemaining,
    required this.shotsUntilRow,
    required this.maxChain,
    this.winStreak = 0,
    required this.overdriveActive,
    required this.canUndo,
    required this.onModeChanged,
    this.onOpenModeSelector,
    required this.onUndo,
    required this.onSettings,
    this.onPause,
    required this.onRestart,
    this.onHome,
  });

  String _levelTitle() {
    switch (mode) {
      case GameMode.levels:
        return 'Level $stage';
      case GameMode.daily:
        return 'Daily UTC';
      case GameMode.endless:
        return overdriveActive ? '⚡ Overdrive' : 'Continuum';
      case GameMode.weekly:
        return '⚡ Weekly';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SizedBox(
            width: constraints.maxWidth,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ─────────────────────────────────────────────────────────
                  // LEFT: 3D Bubbly Primal Logo
                  // ─────────────────────────────────────────────────────────
                  _buildLogo(),
                  const SizedBox(width: 8),

                  // ─────────────────────────────────────────────────────────
                  // CENTER: Level Pill with 3-Star Rating & Progress Bar
                  // ─────────────────────────────────────────────────────────
                  _buildLevelPill(context),
                  const SizedBox(width: 8),

                  // ─────────────────────────────────────────────────────────
                  // RIGHT: Moves Pill & Circular Glass Settings Button
                  // ─────────────────────────────────────────────────────────
                  _buildMovesAndPause(context),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLogo() {
    return Semantics(
      button: true,
      label: 'Home Screen',
      child: Tooltip(
        message: 'Home',
        child: GestureDetector(
          onTap: onHome,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xE60A1028), // High-contrast deep navy glass
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0x80BA68C8),
                width: 1.5,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
                BoxShadow(
                  color: Color(0x409C27B0),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/app_logo.png',
                  width: 26,
                  height: 26,
                ),
                const SizedBox(width: 8),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Text(
                      'Primal',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                        foreground: Paint()
                          ..shader = const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white,
                              Color(0xFFF3E5F5),
                              Color(0xFFE1BEE7),
                              Color(0xFFCE93D8),
                            ],
                          ).createShader(const Rect.fromLTWH(0, 0, 80, 24)),
                        shadows: const [
                          Shadow(
                            color: Color(0xFF000000),
                            offset: Offset(0, 2),
                            blurRadius: 4,
                          ),
                          Shadow(
                            color: Color(0x80BA68C8),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                    ),
                    const Positioned(
                      top: -6,
                      right: -8,
                      child: Icon(
                        Icons.auto_awesome,
                        size: 14,
                        color: Color(0xFFFFD54F),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLevelPill(BuildContext context) {
    return Semantics(
      button: true,
      label: '${_levelTitle()}, Score $score, Tap to open Stage Map',
      child: Tooltip(
        message: 'Open Stage Map',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onOpenModeSelector,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: PrimalColors.glassPanel,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: PrimalColors.glassBorder, width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x55000000),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _levelTitle(),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                      if (winStreak > 0) ...[
                        const SizedBox(width: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF9100), Color(0xFFFF3D00)],
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.local_fire_department,
                                  size: 12, color: Colors.white),
                              Text(
                                '$winStreak',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_drop_down_rounded,
                        size: 20,
                        color: PrimalColors.accent,
                      ),
                      const SizedBox(width: 4),
                      // 3 Stars (2 filled, 1 empty or dynamic based on stage score)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star_rounded,
                              size: 19, color: PrimalColors.starFilled),
                          const SizedBox(width: 1),
                          const Icon(Icons.star_rounded,
                              size: 19, color: PrimalColors.starFilled),
                          const SizedBox(width: 1),
                          Icon(
                            Icons.star_rounded,
                            size: 19,
                            color: score >= 500
                                ? PrimalColors.starFilled
                                : PrimalColors.starEmpty,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  // Juicy golden segmented progress bar
                  Container(
                    width: 90,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: (score / 600.0).clamp(0.2, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFB300), Color(0xFFFFD54F)],
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x80FFB300),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMovesAndPause(BuildContext context) {
    final isLowAmmo = mode == GameMode.endless && shotsRemaining <= 3;
    final capsuleColor =
        isLowAmmo ? const Color(0x44FF1744) : PrimalColors.glassPanel;
    final borderColor =
        isLowAmmo ? const Color(0xFFFF1744) : PrimalColors.glassBorder;
    final textColor =
        isLowAmmo ? const Color(0xFFFF5252) : const Color(0xFFFFD54F);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Moves / Ammo Capsule
        Semantics(
          label: mode == GameMode.endless
              ? '$shotsRemaining ammo remaining'
              : '$shotsRemaining moves remaining',
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: capsuleColor,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: borderColor, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: isLowAmmo
                      ? const Color(0x55FF1744)
                      : const Color(0x44000000),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  mode == GameMode.endless ? 'Ammo' : 'Moves',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: isLowAmmo
                        ? const Color(0xFFFF8A80)
                        : PrimalColors.textSecondary,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isLowAmmo
                          ? Icons.warning_amber_rounded
                          : Icons.bolt_rounded,
                      size: 18,
                      color: textColor,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '$shotsRemaining',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: textColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(width: 8),

        // Circular Glass Settings Button (48x48dp mobile touch target)
        Semantics(
          button: true,
          label: 'Settings',
          child: Tooltip(
            message: 'Settings',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onSettings,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: PrimalColors.glassPanel,
                    border:
                        Border.all(color: PrimalColors.glassBorder, width: 1.5),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x44000000),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.settings_rounded,
                      size: 24,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
