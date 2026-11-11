import 'package:flutter/material.dart';
import '../../theme/primal_colors.dart';
import '../../theme/primal_typography.dart';

/// Persistent Top Chrome Bar maintaining fixed height (60dp) to prevent layout shifts.
/// Following design-system rule: "Chrome stays still — status text never resizes layout".
class TopChromeBar extends StatelessWidget {
  final int stage;
  final int score;
  final int shotsRemaining;
  final int maxChain;
  final bool canUndo;
  final VoidCallback onUndo;
  final VoidCallback onSettings;
  final VoidCallback onRestart;

  const TopChromeBar({
    super.key,
    required this.stage,
    required this.score,
    required this.shotsRemaining,
    required this.maxChain,
    required this.canUndo,
    required this.onUndo,
    required this.onSettings,
    required this.onRestart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: PrimalColors.surfaceElevated,
        border: Border(
          bottom: BorderSide(color: PrimalColors.surfaceCardBorder),
        ),
      ),
      child: Row(
        children: [
          // Stage indicator pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: PrimalColors.surfaceHighlight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: PrimalColors.surfaceCardBorder),
            ),
            child: Text(
              'STAGE $stage',
              style: PrimalTypography.caption.copyWith(
                color: PrimalColors.accent,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Stat items
          _StatMetric(
            label: 'SCORE',
            value: '$score',
            valueColor: PrimalColors.textPrimary,
          ),
          const SizedBox(width: 16),
          _StatMetric(
            label: 'SHOTS',
            value: '$shotsRemaining',
            valueColor: shotsRemaining <= 3
                ? PrimalColors.warning
                : PrimalColors.textPrimary,
          ),
          const SizedBox(width: 16),
          _StatMetric(
            label: 'CHAIN',
            value: '${maxChain}x',
            valueColor: maxChain >= 4
                ? PrimalColors.accent
                : PrimalColors.textSecondary,
          ),

          const Spacer(),

          // Undo Action Button
          IconButton(
            icon: const Icon(Icons.undo_rounded, size: 20),
            color: canUndo
                ? PrimalColors.textPrimary
                : PrimalColors.textMuted.withAlpha(80),
            onPressed: canUndo ? onUndo : null,
            tooltip: 'Undo Move',
          ),

          // Restart Stage Button
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 20),
            color: PrimalColors.textSecondary,
            onPressed: onRestart,
            tooltip: 'Restart Stage',
          ),

          // Settings Action Button
          IconButton(
            icon: const Icon(Icons.tune_rounded, size: 20),
            color: PrimalColors.textSecondary,
            onPressed: onSettings,
            tooltip: 'Settings & Accessibility',
          ),
        ],
      ),
    );
  }
}

class _StatMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _StatMetric({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: PrimalTypography.caption),
        const SizedBox(height: 1),
        Text(
          value,
          style: PrimalTypography.statValue.copyWith(
            fontSize: 16,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
