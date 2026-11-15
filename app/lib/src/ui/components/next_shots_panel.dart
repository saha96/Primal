import 'package:flutter/material.dart';
import 'package:primal_core/primal_core.dart';
import '../../theme/primal_colors.dart';
import '../rendering/shot_orb_painter.dart';

/// Next Shots Panel: Frosted glass panel displaying the vertical queue
/// of upcoming prime shot marble orbs, plus the tactical HOLD/SWAP pocket.
class NextShotsPanel extends StatelessWidget {
  final List<int> shotQueue;
  final int? heldPrime;
  final VoidCallback? onHoldTap;
  final bool colorblindMode;
  final bool isVertical;
  final int? shotsRemaining;

  const NextShotsPanel({
    super.key,
    required this.shotQueue,
    this.heldPrime,
    this.onHoldTap,
    this.colorblindMode = false,
    this.isVertical = true,
    this.shotsRemaining,
  });

  @override
  Widget build(BuildContext context) {
    final hasShot = shotQueue.isNotEmpty;
    final armedPrimeIdx = hasShot ? shotQueue.first : null;
    final armedPrimeVal = hasShot
        ? (PrimePool.isWildcard(shotQueue.first)
            ? 0
            : PrimePool.getPrime(shotQueue.first))
        : null;

    final queuedIndices = shotQueue.length > 1
        ? shotQueue.sublist(1, shotQueue.length.clamp(1, 4))
        : <int>[];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
                if (shotsRemaining != null) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: shotsRemaining! <= 3
                          ? PrimalColors.error.withValues(alpha: 0.35)
                          : PrimalColors.accent.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: shotsRemaining! <= 3
                            ? PrimalColors.error
                            : PrimalColors.accent,
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.gps_fixed_rounded,
                            size: 11, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          '$shotsRemaining Left',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                // Armed Active Shot (Top)
                if (hasShot)
                  SizedBox(
                    width: 50,
                    height: 50,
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
                  _emptyOrb(50),
                const SizedBox(height: 10),
                // Upcoming Queue Orbs (Below)
                for (final primeIdx in queuedIndices) ...[
                  SizedBox(
                    width: 38,
                    height: 38,
                    child: CustomPaint(
                      painter: ShotOrbPainter(
                        primeIndex: primeIdx,
                        primeValue: PrimePool.isWildcard(primeIdx)
                            ? 0
                            : PrimePool.getPrime(primeIdx),
                        isArmed: false,
                        colorblindMode: colorblindMode,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 6),
                const Divider(color: Color(0x33FFFFFF), height: 12),
                // Hold / Swap Pocket
                _buildHoldPocket(),
              ],
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (shotsRemaining != null) ...[
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: shotsRemaining! <= 3
                          ? const Color(0x66FF5252)
                          : const Color(0x4000E5FF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: shotsRemaining! <= 3
                            ? const Color(0xFFFF5252)
                            : const Color(0xFF00E5FF),
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.gps_fixed_rounded,
                            size: 10, color: Colors.white),
                        const SizedBox(width: 3),
                        Text(
                          '$shotsRemaining',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                const Text(
                  'Next:',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: PrimalColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 6),
                if (hasShot)
                  SizedBox(
                    width: 36,
                    height: 36,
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
                  _emptyOrb(36),
                const SizedBox(width: 6),
                for (final primeIdx in queuedIndices) ...[
                  SizedBox(
                    width: 30,
                    height: 30,
                    child: CustomPaint(
                      painter: ShotOrbPainter(
                        primeIndex: primeIdx,
                        primeValue: PrimePool.isWildcard(primeIdx)
                            ? 0
                            : PrimePool.getPrime(primeIdx),
                        isArmed: false,
                        colorblindMode: colorblindMode,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                const SizedBox(width: 8),
                _buildHoldPocket(compact: true),
              ],
            ),
    );
  }

  Widget _buildHoldPocket({bool compact = false}) {
    final hasHeld = heldPrime != null;
    return Semantics(
      button: true,
      label: hasHeld ? 'Swap held prime shot' : 'Hold prime shot',
      child: Tooltip(
        message: hasHeld ? 'Tap to swap shot' : 'Tap to hold shot',
        child: GestureDetector(
          onTap: onHoldTap,
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: compact ? 48 : 52,
                height: compact ? 48 : 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hasHeld
                      ? const Color(0x33B388FF)
                      : const Color(0x1AFFFFFF),
                  border: Border.all(
                    color: hasHeld
                        ? const Color(0xFFB388FF)
                        : const Color(0x4DFFFFFF),
                    width: 1.5,
                  ),
                  boxShadow: hasHeld
                      ? const [
                          BoxShadow(
                            color: Color(0x4DB388FF),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
                child: hasHeld
                    ? Center(
                        child: SizedBox(
                          width: compact ? 32 : 36,
                          height: compact ? 32 : 36,
                          child: CustomPaint(
                            painter: ShotOrbPainter(
                              primeIndex: heldPrime!,
                              primeValue: PrimePool.isWildcard(heldPrime!)
                                  ? 0
                                  : PrimePool.getPrime(heldPrime!),
                              isArmed: false,
                              colorblindMode: colorblindMode,
                            ),
                          ),
                        ),
                      )
                    : Icon(
                        Icons.swap_vert_rounded,
                        color: const Color(0xB3FFFFFF),
                        size: compact ? 22 : 24,
                      ),
              ),
              if (!compact) ...[
                const SizedBox(height: 4),
                Text(
                  hasHeld ? 'SWAP' : 'HOLD',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: Color(0xFFB388FF),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyOrb(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0x22FFFFFF),
        border: Border.all(color: const Color(0x44FFFFFF), width: 1.5),
      ),
      child: const Center(
        child: Text(
          '—',
          style: TextStyle(
            color: Color(0x88FFFFFF),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
