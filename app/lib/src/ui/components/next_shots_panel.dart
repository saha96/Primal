import 'package:flutter/material.dart';
import 'package:primal_core/primal_core.dart';
import '../../theme/primal_colors.dart';
import '../rendering/shot_orb_painter.dart';

/// Next Shots Panel: Frosted glass panel displaying the vertical queue
/// of upcoming prime shot marble orbs.
class NextShotsPanel extends StatelessWidget {
  final List<int> shotQueue;
  final bool colorblindMode;
  final bool isVertical;

  const NextShotsPanel({
    super.key,
    required this.shotQueue,
    this.colorblindMode = false,
    this.isVertical = true,
  });

  @override
  Widget build(BuildContext context) {
    final hasShot = shotQueue.isNotEmpty;
    final armedPrimeIdx = hasShot ? shotQueue.first : null;
    final armedPrimeVal = hasShot ? PrimePool.getPrime(shotQueue.first) : null;

    final queuedIndices = shotQueue.length > 1
        ? shotQueue.sublist(1, shotQueue.length.clamp(1, 4))
        : <int>[];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: PrimalColors.glassPanel,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: PrimalColors.glassBorder,
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: isVertical
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Next Shots',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                    color: PrimalColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                // Armed Active Shot (Top)
                if (hasShot)
                  SizedBox(
                    width: 52,
                    height: 52,
                    child: CustomPaint(
                      painter: ShotOrbPainter(
                        primeIndex: armedPrimeIdx!,
                        primeValue: armedPrimeVal!,
                        isArmed: true,
                        colorblindMode: colorblindMode,
                      ),
                    ),
                  )
                else
                  _emptyOrb(52),
                const SizedBox(height: 12),
                // Upcoming Queue Orbs (Below)
                for (final primeIdx in queuedIndices) ...[
                  SizedBox(
                    width: 42,
                    height: 42,
                    child: CustomPaint(
                      painter: ShotOrbPainter(
                        primeIndex: primeIdx,
                        primeValue: PrimePool.getPrime(primeIdx),
                        isArmed: false,
                        colorblindMode: colorblindMode,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Next Shots:',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: PrimalColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                if (hasShot)
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: CustomPaint(
                      painter: ShotOrbPainter(
                        primeIndex: armedPrimeIdx!,
                        primeValue: armedPrimeVal!,
                        isArmed: true,
                        colorblindMode: colorblindMode,
                      ),
                    ),
                  )
                else
                  _emptyOrb(44),
                const SizedBox(width: 8),
                for (final primeIdx in queuedIndices) ...[
                  SizedBox(
                    width: 34,
                    height: 34,
                    child: CustomPaint(
                      painter: ShotOrbPainter(
                        primeIndex: primeIdx,
                        primeValue: PrimePool.getPrime(primeIdx),
                        isArmed: false,
                        colorblindMode: colorblindMode,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
    );
  }

  Widget _emptyOrb(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: PrimalColors.glassBorder.withAlpha(80)),
      ),
      child: const Center(
        child: Text('—', style: TextStyle(color: PrimalColors.textMuted)),
      ),
    );
  }
}
