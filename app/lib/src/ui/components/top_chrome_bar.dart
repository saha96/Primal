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
        return overdriveActive ? '⚡ Overdrive' : 'Endless';
      case GameMode.weekly:
        return '⚡ Weekly';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SizedBox(
            width: constraints.maxWidth,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: SizedBox(
                width: 620,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // ─────────────────────────────────────────────────────────
                    // LEFT: 3D Bubbly Primal Logo
                    // ─────────────────────────────────────────────────────────
                    _buildLogo(),

                    // ─────────────────────────────────────────────────────────
                    // CENTER: Level Pill with 3-Star Rating & Progress Bar
                    // ─────────────────────────────────────────────────────────
                    _buildLevelPill(context),

                    // ─────────────────────────────────────────────────────────
                    // RIGHT: Moves Pill & Circular Glass Pause Button
                    // ─────────────────────────────────────────────────────────
                    _buildMovesAndPause(context),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLogo() {
    return GestureDetector(
      onTap: onHome,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xE60A1028), // High-contrast deep navy glass
          borderRadius: BorderRadius.circular(22),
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
              width: 24,
              height: 24,
            ),
            const SizedBox(width: 6),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Text(
                  'Primal',
                  style: TextStyle(
                    fontSize: 22,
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
    );
  }

  Widget _buildLevelPill(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpenModeSelector,
        borderRadius: BorderRadius.circular(24),
        child: Container(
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
                      fontSize: 14,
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
                              size: 11, color: Colors.white),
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
                    size: 18,
                    color: PrimalColors.accent,
                  ),
                  const SizedBox(width: 4),
                  // 3 Stars (2 filled, 1 empty or dynamic based on stage score)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 18, color: PrimalColors.starFilled),
                      const SizedBox(width: 1),
                      const Icon(Icons.star_rounded,
                          size: 18, color: PrimalColors.starFilled),
                      const SizedBox(width: 1),
                      Icon(
                        Icons.star_rounded,
                        size: 18,
                        color: score >= 500
                            ? PrimalColors.starFilled
                            : PrimalColors.starEmpty,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 4),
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
    );
  }

  Widget _buildMovesAndPause(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Moves Capsule
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: PrimalColors.glassPanel,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: PrimalColors.glassBorder, width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x44000000),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'Moves',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: PrimalColors.textSecondary,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.bolt_rounded,
                    size: 16,
                    color: Color(0xFFFFD54F),
                  ),
                  const SizedBox(width: 2),
                  Text(
                    '$shotsRemaining',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFFFD54F),
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(width: 10),

        // Circular Glass Settings Button
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onSettings,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: PrimalColors.glassPanel,
                border: Border.all(color: PrimalColors.glassBorder, width: 1.5),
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
                  size: 22,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
