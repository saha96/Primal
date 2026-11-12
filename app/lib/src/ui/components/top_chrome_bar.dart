import 'package:flutter/material.dart';
import 'package:primal_core/primal_core.dart';
import '../../theme/primal_colors.dart';
import '../../theme/primal_typography.dart';

/// Persistent Top Chrome Bar maintaining fixed height (64dp) to prevent layout shifts.
/// Following design-system rule: "Chrome stays still — status text never resizes layout".
class TopChromeBar extends StatelessWidget {
  final GameMode mode;
  final int stage;
  final int score;
  final int shotsRemaining;
  final int shotsUntilRow;
  final int maxChain;
  final bool overdriveActive;
  final bool canUndo;
  final ValueChanged<GameMode> onModeChanged;
  final VoidCallback onUndo;
  final VoidCallback onSettings;
  final VoidCallback onRestart;

  const TopChromeBar({
    super.key,
    required this.mode,
    required this.stage,
    required this.score,
    required this.shotsRemaining,
    required this.shotsUntilRow,
    required this.maxChain,
    required this.overdriveActive,
    required this.canUndo,
    required this.onModeChanged,
    required this.onUndo,
    required this.onSettings,
    required this.onRestart,
  });

  String _modeLabel() {
    switch (mode) {
      case GameMode.levels:
        return 'STAGE $stage';
      case GameMode.daily:
        return 'DAILY UTC';
      case GameMode.endless:
        return 'ENDLESS';
    }
  }

  Color _modePillColor() {
    switch (mode) {
      case GameMode.levels:
        return PrimalColors.accent;
      case GameMode.daily:
        return const Color(0xFFFFB300); // Gold
      case GameMode.endless:
        return overdriveActive
            ? const Color(0xFFFF1744)
            : const Color(0xFF00E676);
    }
  }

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
          // Mode indicator popup button
          PopupMenuButton<GameMode>(
            initialValue: mode,
            onSelected: onModeChanged,
            color: PrimalColors.surfaceElevated,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: PrimalColors.surfaceCardBorder),
            ),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: GameMode.levels,
                child: Row(
                  children: [
                    Icon(Icons.stairs_rounded,
                        size: 18, color: PrimalColors.accent),
                    SizedBox(width: 8),
                    Text('Level Progression',
                        style: TextStyle(color: PrimalColors.textPrimary)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: GameMode.daily,
                child: Row(
                  children: [
                    Icon(Icons.today_rounded,
                        size: 18, color: Color(0xFFFFB300)),
                    SizedBox(width: 8),
                    Text('Daily Challenge',
                        style: TextStyle(color: PrimalColors.textPrimary)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: GameMode.endless,
                child: Row(
                  children: [
                    Icon(Icons.all_inclusive_rounded,
                        size: 18, color: Color(0xFF00E676)),
                    SizedBox(width: 8),
                    Text('Endless Survival',
                        style: TextStyle(color: PrimalColors.textPrimary)),
                  ],
                ),
              ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: PrimalColors.surfaceHighlight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _modePillColor().withAlpha(120)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _modeLabel(),
                    style: PrimalTypography.caption.copyWith(
                      color: _modePillColor(),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_drop_down,
                      size: 16, color: _modePillColor()),
                ],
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
          const SizedBox(width: 14),

          if (mode == GameMode.endless)
            _StatMetric(
              label: overdriveActive ? 'OVERDRIVE' : 'PRESSURE',
              value: overdriveActive ? 'FROZEN' : '$shotsUntilRow',
              valueColor: overdriveActive
                  ? PrimalColors.error
                  : (shotsUntilRow <= 2
                      ? PrimalColors.warning
                      : PrimalColors.textPrimary),
            )
          else
            _StatMetric(
              label: 'SHOTS',
              value: '$shotsRemaining',
              valueColor: shotsRemaining <= 3
                  ? PrimalColors.warning
                  : PrimalColors.textPrimary,
            ),
          const SizedBox(width: 14),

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
