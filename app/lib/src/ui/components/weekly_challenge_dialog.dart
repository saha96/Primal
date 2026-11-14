import 'package:flutter/material.dart';
import 'package:primal_core/primal_core.dart';
import '../../storage/player_profile.dart';
import '../../theme/primal_colors.dart';
import '../../theme/primal_typography.dart';

/// Modal dialog presenting the active Weekly Mutation Challenge.
class WeeklyChallengeDialog extends StatelessWidget {
  final PlayerProfile profile;
  final VoidCallback onStartWeeklyRun;

  const WeeklyChallengeDialog({
    super.key,
    required this.profile,
    required this.onStartWeeklyRun,
  });

  static Future<void> show(
    BuildContext context, {
    required PlayerProfile profile,
    required VoidCallback onStartWeeklyRun,
  }) {
    return showDialog(
      context: context,
      builder: (context) => WeeklyChallengeDialog(
        profile: profile,
        onStartWeeklyRun: onStartWeeklyRun,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final challenge = WeeklyChallenge.forDate(DateTime.now());
    final mutation = challenge.mutation;
    final remaining = challenge.timeRemaining();
    final bestScore = profile.weeklyBestScores[challenge.weekId] ?? 0;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 440),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: PrimalColors.surfaceDark.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: PrimalColors.neonAmber.withValues(alpha: 0.6),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: PrimalColors.neonAmber.withValues(alpha: 0.25),
              blurRadius: 24,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: PrimalColors.neonAmber.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: PrimalColors.neonAmber),
                  ),
                  child: Text(
                    mutation.badge,
                    style: PrimalTypography.caption.copyWith(
                      color: PrimalColors.neonAmber,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    challenge.weekId,
                    style: PrimalTypography.caption.copyWith(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white70),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Mutation Icon & Title
            const Icon(Icons.bolt, color: PrimalColors.neonAmber, size: 48),
            const SizedBox(height: 8),
            Text(
              mutation.title,
              style: PrimalTypography.headline1.copyWith(
                fontSize: 22,
                color: Colors.white,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 10),

            // Description Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white12),
              ),
              child: Text(
                mutation.description,
                textAlign: TextAlign.center,
                style: PrimalTypography.body.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  height: 1.4,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Stats: Best Score & Time Remaining
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'YOUR BEST',
                          style: TextStyle(
                            color: Colors.white38,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$bestScore pts',
                          style: PrimalTypography.bodyBold.copyWith(
                            color: PrimalColors.neonCyan,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'RESET IN',
                          style: TextStyle(
                            color: Colors.white38,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${remaining.inDays}d ${remaining.inHours % 24}h',
                          style: PrimalTypography.bodyBold.copyWith(
                            color: Colors.white70,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Start CTA Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  onStartWeeklyRun();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: PrimalColors.neonAmber,
                  foregroundColor: Colors.black,
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.play_arrow_rounded,
                        color: Colors.black, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'START WEEKLY RUN',
                      style: PrimalTypography.button.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
