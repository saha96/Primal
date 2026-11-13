import 'package:flutter/material.dart';
import '../../theme/primal_colors.dart';
import '../../theme/primal_typography.dart';

/// Cascade Score Card: Displays live chain reaction cascade breakdown,
/// wave-by-wave points, chord multipliers, and total score.
class CascadeScoreCard extends StatelessWidget {
  final int waveCount;
  final List<({int wave, int primeIndex, int points})> waveHistory;
  final double chordMultiplier;
  final int totalChainScore;
  final int currentScore;

  const CascadeScoreCard({
    super.key,
    required this.waveCount,
    this.waveHistory = const [],
    this.chordMultiplier = 1.0,
    required this.totalChainScore,
    required this.currentScore,
  });

  @override
  Widget build(BuildContext context) {
    final hasCascade = waveCount >= 2;
    final displayTitle =
        hasCascade ? '$waveCount-Wave\nCascade!' : 'Chain\nCombo';

    return Container(
      width: 204,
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
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Celebratory Title Banner
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.star_rounded,
                  size: 20, color: Color(0xFFFFD54F)),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  displayTitle,
                  textAlign: TextAlign.center,
                  style: PrimalTypography.cascadeBanner.copyWith(
                    fontSize: hasCascade ? 18 : 16,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.star_rounded,
                  size: 20, color: Color(0xFFFFD54F)),
            ],
          ),
          const SizedBox(height: 14),

          // Inner Breakdown Container
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0x66080E24),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0x338CB4FF)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (waveHistory.isNotEmpty) ...[
                  for (final item in waveHistory.take(4)) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3.0),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color:
                                  PrimalColors.getPrimeColor(item.primeIndex),
                              boxShadow: [
                                BoxShadow(
                                  color: PrimalColors.getPrimeColor(
                                          item.primeIndex)
                                      .withAlpha(180),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Wave ${item.wave}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: PrimalColors.textSecondary,
                              ),
                            ),
                          ),
                          Text(
                            '+${item.points}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: PrimalColors.textPrimary,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ] else ...[
                  _defaultMetricRow(
                    label: 'Target Primes',
                    value: 'Match',
                    color: PrimalColors.accent,
                  ),
                  const SizedBox(height: 4),
                  _defaultMetricRow(
                    label: 'Cascade Goal',
                    value: 'Chain',
                    color: const Color(0xFFFFB703),
                  ),
                ],

                const SizedBox(height: 8),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Chord Bonus',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: PrimalColors.textMuted,
                        ),
                      ),
                    ),
                    Text(
                      '×${chordMultiplier.toStringAsFixed(1)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF00E5FF),
                      ),
                    ),
                  ],
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(color: Color(0x338CB4FF), height: 1),
                ),

                // Total Chain Points Row
                Row(
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: PrimalColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.star_rounded,
                        size: 18, color: Color(0xFFFFCA28)),
                    const SizedBox(width: 4),
                    Text(
                      '${hasCascade ? totalChainScore : currentScore}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFFFD54F),
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _defaultMetricRow({
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style:
              const TextStyle(fontSize: 11, color: PrimalColors.textSecondary),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}
