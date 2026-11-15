import 'package:flutter/material.dart';
import '../../storage/player_profile.dart';
import '../../storage/season_pass.dart';
import '../../theme/primal_colors.dart';
import '../../theme/primal_typography.dart';

/// Modal dialog displaying the 30-Tier "Sky Journey" Season Pass progression track.
class SeasonPassDialog extends StatefulWidget {
  final PlayerProfile profile;

  const SeasonPassDialog({super.key, required this.profile});

  static Future<void> show(BuildContext context, PlayerProfile profile) {
    return showDialog(
      context: context,
      builder: (context) => SeasonPassDialog(profile: profile),
    );
  }

  @override
  State<SeasonPassDialog> createState() => _SeasonPassDialogState();
}

class _SeasonPassDialogState extends State<SeasonPassDialog> {
  late final PlayerProfile _profile;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _profile.addListener(_onProfileChanged);
  }

  @override
  void dispose() {
    _profile.removeListener(_onProfileChanged);
    super.dispose();
  }

  void _onProfileChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final currentTier = SeasonPass.currentTier(_profile.seasonStardust);
    final progress = SeasonPass.progressToNextTier(_profile.seasonStardust);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 620),
        decoration: BoxDecoration(
          color: PrimalColors.surfaceDark.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: PrimalColors.neonCyan.withValues(alpha: 0.5),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: PrimalColors.neonCyan.withValues(alpha: 0.2),
              blurRadius: 24,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          children: [
            // Header Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.4),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(18)),
              ),
              child: Row(
                children: [
                  const Text('✦',
                      style: TextStyle(
                          color: PrimalColors.neonCyan, fontSize: 20)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SKY JOURNEY: SEASON PASS',
                          style: PrimalTypography.headline3.copyWith(
                            fontSize: 15,
                            color: Colors.white,
                            letterSpacing: 1.1,
                          ),
                        ),
                        Text(
                          'Tier $currentTier / 30  •  ${_profile.seasonStardust} ✦ Stardust',
                          style: PrimalTypography.caption.copyWith(
                            color: PrimalColors.neonCyan,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD54F).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFFFD54F).withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.monetization_on_rounded,
                            size: 15, color: Color(0xFFFFCA28)),
                        const SizedBox(width: 4),
                        Text(
                          '${_profile.coins}',
                          style: const TextStyle(
                            color: Color(0xFFFFD54F),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Stardust Progress Bar & Unlock Banner
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: currentTier >= 30 ? 1.0 : progress,
                      minHeight: 8,
                      backgroundColor: Colors.white10,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        PrimalColors.neonCyan,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Unlock Sky Pass Button / Active Badge
                  if (!_profile.isSkyPassUnlocked)
                    InkWell(
                      onTap: () {
                        if (_profile.unlockSkyPass(cost: 500)) {
                          setState(() {});
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('✨ Sky Pass Track Unlocked!'),
                              backgroundColor: PrimalColors.neonAmber,
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Need 500 coins to unlock Sky Pass!'),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                        }
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF8F00), Color(0xFFFFB300)],
                          ),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.amber.withValues(alpha: 0.3),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.stars,
                                color: Colors.black, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'Unlock Sky Pass (500 🪙)',
                              style: PrimalTypography.button.copyWith(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: Colors.amber.withValues(alpha: 0.6)),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.verified,
                                color: Colors.amber, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              '✨ SKY PASS ACTIVE (Theme: ${_profile.activeCosmeticTheme.toUpperCase()})',
                              style: PrimalTypography.caption.copyWith(
                                color: Colors.amber,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Scrollable Tier List
            Expanded(
              child: ListView.builder(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                itemCount: SeasonPass.tiers.length,
                itemBuilder: (context, index) {
                  final tier = SeasonPass.tiers[index];
                  final isUnlocked = currentTier >= tier.tier;
                  final isFreeClaimed =
                      _profile.claimedFreeTiers.contains(tier.tier);
                  final isSkyClaimed =
                      _profile.claimedSkyTiers.contains(tier.tier);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isUnlocked
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.white.withValues(alpha: 0.02),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isUnlocked
                            ? PrimalColors.neonCyan.withValues(alpha: 0.3)
                            : Colors.white10,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Tier Badge
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isUnlocked
                                ? PrimalColors.neonCyan.withValues(alpha: 0.2)
                                : Colors.white.withValues(alpha: 0.05),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isUnlocked
                                  ? PrimalColors.neonCyan
                                  : Colors.white24,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${tier.tier}',
                            style: PrimalTypography.bodyBold.copyWith(
                              color: isUnlocked ? Colors.white : Colors.white38,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Rewards Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Free Track Row
                              Row(
                                children: [
                                  const Text('FREE: ',
                                      style: TextStyle(
                                          color: Colors.white54,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold)),
                                  Expanded(
                                    child: Text(
                                      tier.freeRewardName,
                                      style: PrimalTypography.caption.copyWith(
                                        color: Colors.white,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  _buildClaimButton(
                                    isUnlocked: isUnlocked,
                                    isClaimed: isFreeClaimed,
                                    label: 'Claim',
                                    color: PrimalColors.neonCyan,
                                    onPressed: () {
                                      setState(() {
                                        _profile.claimTierReward(tier.tier,
                                            isSkyTrack: false);
                                      });
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              // Sky Track Row
                              Row(
                                children: [
                                  const Text('SKY: ',
                                      style: TextStyle(
                                          color: Colors.amber,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold)),
                                  Expanded(
                                    child: Text(
                                      tier.skyRewardName,
                                      style: PrimalTypography.caption.copyWith(
                                        color: Colors.amberAccent,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  _buildClaimButton(
                                    isUnlocked: isUnlocked &&
                                        _profile.isSkyPassUnlocked,
                                    isClaimed: isSkyClaimed,
                                    label: _profile.isSkyPassUnlocked
                                        ? 'Claim'
                                        : 'Locked',
                                    color: Colors.amber,
                                    onPressed: () {
                                      setState(() {
                                        _profile.claimTierReward(tier.tier,
                                            isSkyTrack: true);
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClaimButton({
    required bool isUnlocked,
    required bool isClaimed,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    if (isClaimed) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Text(
          'CLAIMED',
          style: TextStyle(
              color: Colors.white38, fontSize: 9, fontWeight: FontWeight.bold),
        ),
      );
    }

    return ElevatedButton(
      onPressed: isUnlocked ? onPressed : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.25),
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side:
              BorderSide(color: isUnlocked ? color : Colors.white12, width: 1),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
