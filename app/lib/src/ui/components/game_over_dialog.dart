import 'package:flutter/material.dart';
import 'package:primal_core/primal_core.dart';
import '../../theme/primal_typography.dart';
import 'tactile_3d_button.dart';

/// Game Over dialog displayed when shot budget is exhausted with tiles remaining.
/// Features a cosmic defeat crest, tactical advice, and tactile 3D retry action.
class GameOverDialog extends StatelessWidget {
  final int stage;
  final GameMode mode;
  final int score;
  final VoidCallback onRetry;
  final VoidCallback? onExit;

  const GameOverDialog({
    super.key,
    required this.stage,
    this.mode = GameMode.levels,
    this.score = 0,
    required this.onRetry,
    this.onExit,
  });

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  @override
  Widget build(BuildContext context) {
    final isContinuum = mode == GameMode.endless;
    final title = isContinuum ? 'THRESHOLD BREACHED' : 'BUDGET EXHAUSTED';
    final advice = isContinuum
        ? 'Final Score: ${_formatNumber(score)} pts\nTiles crossed the bottom line! Chain 2+ wave cascades to freeze and push back incoming rows!'
        : 'No shots remaining for Stage $stage.\nTrigger larger cascades to divide multiple neighbor blocks!';
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 380),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: const Color(0x66FF1744),
            width: 1.5,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55FF1744),
              blurRadius: 28,
              offset: Offset(0, 8),
            ),
            BoxShadow(
              color: Color(0xD2000000),
              blurRadius: 40,
              offset: Offset(0, 16),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Defeat Emblem with Pulsing Crimson Glow
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: const RadialGradient(
                    colors: [
                      Color(0x66FF1744),
                      Color(0x11FF1744),
                    ],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFFF1744),
                    width: 2.0,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x55FF1744),
                      blurRadius: 16,
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.heart_broken_rounded,
                    color: Color(0xFFFF5252),
                    size: 38,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                  color: Color(0xFFFF8A80),
                ),
              ),
              const SizedBox(height: 8),

              // Subtitle & Tactical Advice
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0x221E293B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0x33FF1744)),
                ),
                child: Text(
                  advice,
                  textAlign: TextAlign.center,
                  style: PrimalTypography.bodyMedium.copyWith(
                    color: const Color(0xFFCBD5E1),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Tactile 3D Action Button (Try Again)
              Tactile3DButton(
                label: 'TRY AGAIN',
                icon: Icons.refresh_rounded,
                style: TactileButtonStyle.crimson,
                isFullWidth: true,
                height: 52,
                fontSize: 15,
                onPressed: onRetry,
              ),

              if (onExit != null) ...[
                const SizedBox(height: 10),
                TextButton(
                  onPressed: onExit,
                  child: const Text(
                    'EXIT TO MENU',
                    style: TextStyle(
                      color: Colors.white60,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
