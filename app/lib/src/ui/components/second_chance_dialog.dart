import 'package:flutter/material.dart';
import '../../theme/primal_colors.dart';

/// High-converting Out-of-Moves Second Chance Dialog
/// Offers players +5 Extra Moves via rewarded video simulation or in-game coins
/// to keep their cascade alive and maintain emotional momentum.
class SecondChanceDialog extends StatelessWidget {
  final int playerCoins;
  final VoidCallback onWatchAd;
  final VoidCallback onUseCoins;
  final VoidCallback onGiveUp;

  const SecondChanceDialog({
    super.key,
    required this.playerCoins,
    required this.onWatchAd,
    required this.onUseCoins,
    required this.onGiveUp,
  });

  @override
  Widget build(BuildContext context) {
    final canAffordCoins = playerCoins >= 100;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xF00A1028),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0xFFB388FF), width: 2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x99000000),
              blurRadius: 32,
              offset: Offset(0, 12),
            ),
            BoxShadow(
              color: Color(0x33B388FF),
              blurRadius: 20,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Floating 3D Sparkle Header Icon
            Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFFFFD54F), Color(0xFFFF8F00)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x80FFB300),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: const Icon(
                Icons.flash_on_rounded,
                size: 38,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            const Text(
              'Out of Moves!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),

            const Text(
              'Don\'t give up now! Keep your cascade alive with 5 extra moves.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: PrimalColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),

            // Option 1: Watch Short Ad (Free)
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                  onWatchAd();
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00E676), Color(0xFF00B0FF)],
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x6600E676),
                        blurRadius: 14,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.play_circle_filled_rounded,
                            color: Colors.white, size: 24),
                        SizedBox(width: 8),
                        Text(
                          '+5 Moves (Free Revive)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Option 2: Use Coins
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: canAffordCoins
                    ? () {
                        Navigator.of(context).pop();
                        onUseCoins();
                      }
                    : null,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: canAffordCoins
                        ? const Color(0x33FFD54F)
                        : const Color(0x11FFFFFF),
                    border: Border.all(
                      color: canAffordCoins
                          ? const Color(0xFFFFD54F)
                          : const Color(0x33FFFFFF),
                      width: 1.5,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.monetization_on_rounded,
                            color: Color(0xFFFFD54F), size: 22),
                        const SizedBox(width: 8),
                        Text(
                          '+5 Moves (100 Coins)',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: canAffordCoins
                                ? Colors.white
                                : PrimalColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Give Up Button
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onGiveUp();
              },
              child: const Text(
                'No Thanks, End Game',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: PrimalColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
