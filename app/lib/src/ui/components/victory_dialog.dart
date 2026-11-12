import 'package:flutter/material.dart';
import '../../theme/primal_colors.dart';
import '../../theme/primal_typography.dart';

/// Level victory dialog with score recap and next stage action.
class VictoryDialog extends StatelessWidget {
  final int stage;
  final int score;
  final int maxChain;
  final VoidCallback onNextStage;
  final VoidCallback onReplay;
  final VoidCallback? onShare;

  const VictoryDialog({
    super.key,
    required this.stage,
    required this.score,
    required this.maxChain,
    required this.onNextStage,
    required this.onReplay,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: PrimalColors.success.withAlpha(40),
                shape: BoxShape.circle,
                border: Border.all(color: PrimalColors.success, width: 2),
              ),
              child: const Icon(
                Icons.check_rounded,
                color: PrimalColors.success,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            const Text('STAGE CLEARED', style: PrimalTypography.displayMedium),
            const SizedBox(height: 4),
            Text(
              'Board completely resolved!',
              style: PrimalTypography.bodyMedium
                  .copyWith(color: PrimalColors.textMuted),
            ),
            const SizedBox(height: 20),

            // Performance metrics row
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: PrimalColors.surfaceHighlight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: PrimalColors.surfaceCardBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _Metric(label: 'SCORE', value: '$score'),
                  Container(
                      width: 1,
                      height: 32,
                      color: PrimalColors.surfaceCardBorder),
                  _Metric(label: 'MAX CHAIN', value: '${maxChain}x'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Actions
            Row(
              children: [
                if (onShare != null) ...[
                  IconButton.outlined(
                    icon: const Icon(Icons.share_rounded, size: 20),
                    color: PrimalColors.accent,
                    onPressed: onShare,
                    tooltip: 'Share Replay',
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: PrimalColors.textSecondary,
                      side: const BorderSide(
                          color: PrimalColors.surfaceCardBorder),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: onReplay,
                    child: const Text('REPLAY'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PrimalColors.accent,
                      foregroundColor: Colors.black,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: onNextStage,
                    child: const Text(
                      'NEXT STAGE',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;

  const _Metric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: PrimalTypography.caption),
        const SizedBox(height: 2),
        Text(value, style: PrimalTypography.statValue.copyWith(fontSize: 20)),
      ],
    );
  }
}
