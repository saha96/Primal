import 'package:flutter/material.dart';
import '../../theme/primal_colors.dart';

/// Overhauled Bottom Action Bar adhering to the 3D Fantasy Casual Game aesthetic:
/// - Left: "Your Score" capsule with 3D gold star ⭐ & formatted tabular score
/// - Center: Prominent circular frosted glass action buttons with high-contrast count badges (Undo, Hint, Settings)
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SizedBox(
            width: constraints.maxWidth,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: SizedBox(
                width: 540,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // ─────────────────────────────────────────────────────────
                    // LEFT: "Your Score" Capsule
                    // ─────────────────────────────────────────────────────────
                    _buildScoreCapsule(),

                    // ─────────────────────────────────────────────────────────
                    // CENTER: Prominent Circular Action Buttons (Undo, Hint, Settings)
                    // ─────────────────────────────────────────────────────────
                    _buildActionButtons(),

                    // ─────────────────────────────────────────────────────────
                    // RIGHT: Juicy "Continue ▶" CTA Button
                    // ─────────────────────────────────────────────────────────
                    _buildContinueButton(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildScoreCapsule() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xE60E1538), // High-contrast deep navy glass
        borderRadius: BorderRadius.circular(22),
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
          // 3D Star Icon
          Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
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
                  fontSize: 16,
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

  Widget _buildActionButtons() {
    const btnSize = 48.0;
    const spacing = 10.0;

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
        const SizedBox(width: spacing),
        // Hint Button
        _circularActionButton(
          icon: Icons.lightbulb_rounded,
          label: 'Hint',
          badgeText: '$hintCount',
          onTap: onHint,
          enabled: true,
          size: btnSize,
        ),
        const SizedBox(width: spacing),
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
                        ? const Color(0xE60E1538)
                        : const Color(0x660E1538),
                    border: Border.all(
                      color: enabled
                          ? const Color(0x80B388FF)
                          : const Color(0x33B388FF),
                      width: 1.8,
                    ),
                    boxShadow: [
                      if (enabled)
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
            color: enabled ? const Color(0xFFE0E0FF) : PrimalColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildContinueButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onContinue,
        borderRadius: BorderRadius.circular(26),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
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
    );
  }
}
