import 'package:flutter/material.dart';
import 'package:primal_core/primal_core.dart';
import '../../theme/primal_colors.dart';
import '../../theme/primal_typography.dart';
import '../rendering/shot_orb_painter.dart';

/// Ergonomic Bottom Shot Launcher Bar
/// Shows currently armed ammo orb plus preview of the next 2 queued shots.
class ShotLauncherBar extends StatelessWidget {
  final List<int> shotQueue;
  final bool colorblindMode;

  const ShotLauncherBar({
    super.key,
    required this.shotQueue,
    this.colorblindMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasShot = shotQueue.isNotEmpty;
    final armedPrimeIdx = hasShot ? shotQueue.first : null;
    final armedPrimeValue =
        hasShot ? PrimePool.getPrime(shotQueue.first) : null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: PrimalColors.surfaceElevated,
        border: Border(
          top: BorderSide(color: PrimalColors.surfaceCardBorder),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Active Ammo Section
            Semantics(
              label: hasShot
                  ? 'Armed shot value $armedPrimeValue'
                  : 'No shot armed',
              child: Tooltip(
                message:
                    hasShot ? 'Armed Shot: $armedPrimeValue' : 'No shot armed',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('ARMED SHOT', style: PrimalTypography.caption),
                    const SizedBox(height: 6),
                    if (hasShot)
                      SizedBox(
                        width: 48,
                        height: 48,
                        child: CustomPaint(
                          painter: ShotOrbPainter(
                            primeIndex: armedPrimeIdx!,
                            primeValue: armedPrimeValue!,
                            isArmed: true,
                            colorblindMode: colorblindMode,
                          ),
                        ),
                      )
                    else
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: PrimalColors.surfaceCardBorder),
                        ),
                        child: const Center(
                          child: Text('—',
                              style: TextStyle(color: PrimalColors.textMuted)),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(width: 24),

            // Next Queue Section
            Expanded(
              child: Semantics(
                label: 'Upcoming shots queue preview',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('NEXT QUEUE', style: PrimalTypography.caption),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (int i = 1;
                            i <= 2 && i < shotQueue.length;
                            i++) ...[
                          SizedBox(
                            width: 34,
                            height: 34,
                            child: CustomPaint(
                              painter: ShotOrbPainter(
                                primeIndex: shotQueue[i],
                                primeValue: PrimePool.getPrime(shotQueue[i]),
                                isArmed: false,
                                colorblindMode: colorblindMode,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        if (shotQueue.length <= 1)
                          const Text(
                            'Empty',
                            style: TextStyle(
                              fontSize: 12,
                              color: PrimalColors.textMuted,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                      ],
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
