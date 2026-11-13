import 'package:flutter/material.dart';
import '../../theme/primal_colors.dart';

/// Overhauled Bottom Action Bar adhering to the 3D Fantasy Casual Game aesthetic:
/// - Left: "Your Score" capsule with 3D gold star ⭐ & formatted tabular score
/// - Center: Circular frosted glass action buttons with circular count badges (Undo, Hint, Settings)
/// - Right: Juicy magenta-to-violet "Continue ▶" CTA button
class BottomActionBar extends StatelessWidget {
  final int score;
  final int undoCount;
  final bool canUndo;
  final int hintCount;
  final VoidCallback onUndo;
  final VoidCallback onHint;
  final VoidCallback onSettings;
  final VoidCallback onContinue;

  const BottomActionBar({
    super.key,
    required this.score,
    this.undoCount = 1,
    this.canUndo = true,
    this.hintCount = 3,
    required this.onUndo,
    required this.onHint,
    required this.onSettings,
    required this.onContinue,
  });

  String _formatScore(int val) {
    if (val < 1000) return '$val';
    final str = '$val';
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        buffer.write(',');
      }
    }
    return buffer.toString().split('').reversed.join('');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 580;

          return FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: SizedBox(
              width: constraints.maxWidth < 500 ? 500 : constraints.maxWidth,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // ─────────────────────────────────────────────────────────────
                  // LEFT: "Your Score" Capsule
                  // ─────────────────────────────────────────────────────────────
                  _buildScoreCapsule(isCompact),

                  // ─────────────────────────────────────────────────────────────
                  // CENTER: Circular Badged Action Buttons (Undo, Hint, Settings)
                  // ─────────────────────────────────────────────────────────────
                  _buildActionButtons(isCompact),

                  // ─────────────────────────────────────────────────────────────
                  // RIGHT: Juicy "Continue ▶" CTA Button
                  // ─────────────────────────────────────────────────────────────
                  _buildContinueButton(isCompact),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildScoreCapsule(bool isCompact) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 10 : 14,
        vertical: isCompact ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: PrimalColors.glassPanel,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: PrimalColors.glassBorder, width: 1.5),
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
          // 3D Star Icon
          Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x80FFB300),
                  blurRadius: 6,
                ),
              ],
            ),
            child: Icon(
              Icons.star_rounded,
              size: isCompact ? 22 : 26,
              color: const Color(0xFFFFCA28),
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
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: PrimalColors.textSecondary,
                ),
              ),
              Text(
                _formatScore(score),
                style: TextStyle(
                  fontSize: isCompact ? 16 : 18,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(bool isCompact) {
    final btnSize = isCompact ? 40.0 : 46.0;
    final spacing = isCompact ? 6.0 : 10.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Undo Button
        _circularActionButton(
          icon: Icons.undo_rounded,
          label: 'Undo',
          badgeText: '$undoCount',
          onTap: canUndo ? onUndo : null,
          enabled: canUndo,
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
        SizedBox(width: spacing),
        // Settings Button
        _circularActionButton(
          icon: Icons.settings_rounded,
          label: 'Settings',
          badgeText: null,
          onTap: onSettings,
          enabled: true,
          size: btnSize,
        ),
      ],
    );
  }

  Widget _circularActionButton({
    required IconData icon,
    required String label,
    required String? badgeText,
    required VoidCallback? onTap,
    required bool enabled,
    required double size,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(size / 2),
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: enabled
                        ? PrimalColors.glassPanel
                        : PrimalColors.glassPanel.withAlpha(50),
                    border: Border.all(
                      color: enabled
                          ? PrimalColors.glassBorder
                          : PrimalColors.glassBorder.withAlpha(50),
                      width: 1.5,
                    ),
                    boxShadow: [
                      if (enabled)
                        const BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      icon,
                      size: size * 0.48,
                      color: enabled ? Colors.white : PrimalColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
            // Yellow badge count at top right
            if (badgeText != null)
              Positioned(
                top: -3,
                right: -3,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: PrimalColors.badgeYellow,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x66FFB300),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      badgeText,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: PrimalColors.badgeText,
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
            fontWeight: FontWeight.w600,
            color:
                enabled ? PrimalColors.textSecondary : PrimalColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildContinueButton(bool isCompact) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onContinue,
        borderRadius: BorderRadius.circular(28),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 14 : 20,
            vertical: isCompact ? 10 : 12,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                PrimalColors.ctaGradientStart,
                PrimalColors.ctaGradientEnd,
              ],
            ),
            border: Border.all(
              color: Colors.white.withAlpha(220),
              width: 1.8,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x80E01A8A),
                blurRadius: 16,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Continue',
                style: TextStyle(
                  fontSize: isCompact ? 14 : 16,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.play_arrow_rounded,
                size: isCompact ? 18 : 22,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
