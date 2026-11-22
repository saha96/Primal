import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/primal_colors.dart';

/// Overhauled Bottom Action Bar adhering to the 3D Fantasy Casual Game aesthetic:
/// - Left: "Your Score" capsule with 3D gold star ⭐ & formatted tabular score
/// - Center: Prominent circular frosted glass action buttons (Hammer Booster, Undo, Hint, Settings)
/// - Right: Juicy magenta-to-violet "Continue ▶" CTA button
class BottomActionBar extends StatelessWidget {
  final int score;
  final int undoCount;
  final bool canUndo;
  final int hintCount;
  final int hammerCount;
  final bool isHammerArmed;
  final bool isWon;
  final bool isGameOver;
  final int shotsRemaining;
  final VoidCallback onHammer;
  final VoidCallback onUndo;
  final VoidCallback onHint;
  final VoidCallback onSettings;
  final VoidCallback? onHome;
  final VoidCallback? onCodex;
  final VoidCallback? onSeasonPass;
  final VoidCallback? onWeeklyChallenge;
  final VoidCallback onContinue;

  const BottomActionBar({
    super.key,
    required this.score,
    this.undoCount = 1,
    this.canUndo = true,
    this.hintCount = 3,
    this.hammerCount = 3,
    this.isHammerArmed = false,
    this.isWon = false,
    this.isGameOver = false,
    this.shotsRemaining = 1,
    required this.onHammer,
    required this.onUndo,
    required this.onHint,
    required this.onSettings,
    this.onHome,
    this.onCodex,
    this.onSeasonPass,
    this.onWeeklyChallenge,
    required this.onContinue,
  });

  String _formatScore(int val) {
    return NumberFormat.decimalPattern().format(val);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 380;
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ─────────────────────────────────────────────────────────
              // LEFT: "Your Score" Capsule
              // ─────────────────────────────────────────────────────────
              _buildScoreCapsule(compact: isNarrow),

              // ─────────────────────────────────────────────────────────
              // CENTER: Action Buttons (Hammer, Undo, Hint)
              // ─────────────────────────────────────────────────────────
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _buildActionButtons(compact: isNarrow),
                  ),
                ),
              ),

              // ─────────────────────────────────────────────────────────
              // RIGHT: Home Button or Continue CTA
              // ─────────────────────────────────────────────────────────
              _buildRightButton(compact: isNarrow),
            ],
          );
        },
      ),
    );
  }

  Widget _buildScoreCapsule({bool compact = false}) {
    return Container(
      constraints: BoxConstraints(minHeight: compact ? 42 : 48),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: const Color(0xE60E1538), // High-contrast deep navy glass
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x66B388FF), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x44000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0x33FFB300),
              boxShadow: [
                BoxShadow(
                  color: Color(0x80FFB300),
                  blurRadius: 6,
                ),
              ],
            ),
            child: const Icon(
              Icons.star_rounded,
              size: 22,
              color: Color(0xFFFFCA28),
            ),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Your Score',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: PrimalColors.textSecondary,
                ),
              ),
              Text(
                _formatScore(score),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons({bool compact = false}) {
    final btnSize = compact ? 42.0 : 48.0;
    final spacing = compact ? 6.0 : 8.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Divine Sledgehammer Booster Button
        _circularActionButton(
          icon: Icons.gavel_rounded,
          label: 'Hammer',
          badgeText: '$hammerCount',
          onTap:
              (shotsRemaining > 0 && !isGameOver && !isWon) ? onHammer : null,
          enabled: (hammerCount > 0 || isHammerArmed) &&
              shotsRemaining > 0 &&
              !isGameOver &&
              !isWon,
          isArmed: isHammerArmed,
          size: btnSize,
        ),
        SizedBox(width: spacing),
        // Undo Button
        _circularActionButton(
          icon: Icons.undo_rounded,
          label: 'Undo',
          badgeText: '$undoCount',
          onTap: (canUndo && shotsRemaining > 0 && !isGameOver && !isWon)
              ? onUndo
              : null,
          enabled: canUndo && shotsRemaining > 0 && !isGameOver && !isWon,
          size: btnSize,
        ),
        SizedBox(width: spacing),
        // Hint Button
        _circularActionButton(
          icon: Icons.lightbulb_rounded,
          label: 'Hint',
          badgeText: '$hintCount',
          onTap: onHint,
          enabled: true,
          size: btnSize,
        ),
        if (onCodex != null && !compact) ...[
          SizedBox(width: spacing),
          _circularActionButton(
            icon: Icons.auto_stories_rounded,
            label: 'Codex',
            badgeText: null,
            onTap: onCodex,
            enabled: true,
            size: btnSize,
          ),
        ],
      ],
    );
  }

  Widget _buildRightButton({bool compact = false}) {
    if (isWon) {
      return _buildContinueButton();
    }
    final btnSize = compact ? 42.0 : 48.0;
    return Semantics(
      button: true,
      label: 'Main Menu',
      child: Tooltip(
        message: 'Main Menu',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onHome ?? onSettings,
            borderRadius: BorderRadius.circular(btnSize / 2),
            child: Container(
              width: btnSize,
              height: btnSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xE60E1538),
                border: Border.all(color: const Color(0x66B388FF), width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x44000000),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.home_rounded,
                  size: compact ? 20 : 24,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _circularActionButton({
    required IconData icon,
    required String label,
    required String? badgeText,
    required VoidCallback? onTap,
    required bool enabled,
    bool isArmed = false,
    required double size,
  }) {
    final semanticDesc =
        badgeText != null ? '$label ($badgeText remaining)' : label;

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticDesc,
      child: Tooltip(
        message: semanticDesc,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(size / 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isArmed
                            ? const Color(0xFFE65100)
                            : (enabled
                                ? const Color(0xE60E1538)
                                : const Color(0x660E1538)),
                        border: Border.all(
                          color: isArmed
                              ? const Color(0xFFFFD54F)
                              : (enabled
                                  ? const Color(0x80B388FF)
                                  : const Color(0x33B388FF)),
                          width: isArmed ? 2.5 : 1.8,
                        ),
                        boxShadow: [
                          if (isArmed)
                            const BoxShadow(
                              color: Color(0x99FFD54F),
                              blurRadius: 10,
                              spreadRadius: 2,
                            )
                          else if (enabled)
                            const BoxShadow(
                              color: Color(0x44000000),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          icon,
                          size: size * 0.52,
                          color:
                              enabled ? Colors.white : PrimalColors.textMuted,
                        ),
                      ),
                    ),
                    // Yellow badge count at top right
                    if (badgeText != null)
                      Positioned(
                        top: -3,
                        right: -3,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFFFD54F),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x80FFB300),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              badgeText,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF261E00),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: isArmed
                        ? const Color(0xFFFFD54F)
                        : (enabled
                            ? const Color(0xFFE0E0FF)
                            : PrimalColors.textMuted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContinueButton() {
    return Semantics(
      button: true,
      label: 'Continue to next stage',
      child: Tooltip(
        message: 'Continue',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onContinue,
            borderRadius: BorderRadius.circular(26),
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFE01A8A), // Vivid Magenta
                    Color(0xFF7928CA), // Deep Electric Violet
                  ],
                ),
                border: Border.all(
                  color: const Color(0xFFFFA6DF),
                  width: 1.8,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x80E01A8A),
                    blurRadius: 14,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.3,
                      shadows: [
                        Shadow(
                          color: Color(0x80000000),
                          blurRadius: 4,
                          offset: Offset(0, 1.5),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    Icons.play_arrow_rounded,
                    size: 20,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
