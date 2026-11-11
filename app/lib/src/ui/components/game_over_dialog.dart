import 'package:flutter/material.dart';
import '../../theme/primal_colors.dart';
import '../../theme/primal_typography.dart';

/// Game Over dialog displayed when shot budget is exhausted with tiles remaining.
class GameOverDialog extends StatelessWidget {
  final int stage;
  final VoidCallback onRetry;

  const GameOverDialog({
    super.key,
    required this.stage,
    required this.onRetry,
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
                color: PrimalColors.error.withAlpha(40),
                shape: BoxShape.circle,
                border: Border.all(color: PrimalColors.error, width: 2),
              ),
              child: const Icon(
                Icons.close_rounded,
                color: PrimalColors.error,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            const Text('BUDGET EXHAUSTED',
                style: PrimalTypography.displayMedium),
            const SizedBox(height: 6),
            Text(
              'No shots remaining. Aim for higher domino cascades to conserve shots!',
              textAlign: TextAlign.center,
              style: PrimalTypography.bodyMedium
                  .copyWith(color: PrimalColors.textMuted),
            ),
            const SizedBox(height: 24),

            // Action
            SizedBox(
              width: double.infinity,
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
                onPressed: onRetry,
                child: const Text(
                  'TRY AGAIN',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
