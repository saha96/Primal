import 'package:flutter/material.dart';
import '../../theme/primal_colors.dart';

/// 2D Linear Saga Map & Level Journey
/// Scrollable journey across 150 levels with star ratings and Star Chest vaults.
class SagaMapDialog extends StatelessWidget {
  final int currentStage;
  final int maxUnlockedStage;
  final int totalStars;
  final int coins;
  final int lives;
  final ValueChanged<int> onSelectStage;
  final VoidCallback onClaimStarChest;

  const SagaMapDialog({
    super.key,
    required this.currentStage,
    this.maxUnlockedStage = 15,
    this.totalStars = 32,
    this.coins = 100,
    this.lives = 5,
    required this.onSelectStage,
    required this.onClaimStarChest,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 680),
        decoration: BoxDecoration(
          color: const Color(0xF20B112C),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: const Color(0xFF8CB4FF), width: 1.8),
          boxShadow: const [
            BoxShadow(
              color: Color(0x99000000),
              blurRadius: 32,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header Bar
            _buildHeader(context),

            // Saga Map Scroll Area
            Expanded(
              child: ListView.builder(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                itemCount: 50, // Display first 50 levels + vaults
                itemBuilder: (context, index) {
                  final stageNum = index + 1;
                  final isChestMilestone = stageNum % 10 == 0;

                  return Column(
                    children: [
                      _buildLevelNode(context, stageNum),
                      if (isChestMilestone) _buildStarChestNode(stageNum),
                      if (index < 49) _buildConnectingPath(index),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        color: Color(0x66111C44),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        border: Border(bottom: BorderSide(color: Color(0x338CB4FF))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              // Stars Capsule
              _headerCapsule(
                icon: Icons.star_rounded,
                iconColor: const Color(0xFFFFD54F),
                value: '$totalStars',
              ),
              const SizedBox(width: 8),
              // Coins Capsule
              _headerCapsule(
                icon: Icons.monetization_on_rounded,
                iconColor: const Color(0xFFFFCA28),
                value: '$coins',
              ),
              const SizedBox(width: 8),
              // Lives Capsule
              _headerCapsule(
                icon: Icons.favorite_rounded,
                iconColor: const Color(0xFFFF3366),
                value: '$lives',
              ),
            ],
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _headerCapsule({
    required IconData icon,
    required Color iconColor,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0x33FFFFFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x4DFFFFFF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelNode(BuildContext context, int stageNum) {
    final isUnlocked = stageNum <= maxUnlockedStage;
    final isCurrent = stageNum == currentStage;
    final stars = stageNum < currentStage ? 3 : (isCurrent ? 2 : 0);

    // Zigzag alignment: alternate left, center, right
    final alignmentIndex = (stageNum % 3);
    final alignment = alignmentIndex == 1
        ? Alignment.centerLeft
        : (alignmentIndex == 2 ? Alignment.centerRight : Alignment.center);

    return Align(
      alignment: alignment,
      child: InkWell(
        onTap: isUnlocked
            ? () {
                onSelectStage(stageNum);
                Navigator.of(context).pop();
              }
            : null,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: isCurrent
                ? const LinearGradient(
                    colors: [Color(0xFF00E5FF), Color(0xFF7928CA)],
                  )
                : (isUnlocked
                    ? const LinearGradient(
                        colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                      )
                    : const LinearGradient(
                        colors: [Color(0xFF334155), Color(0xFF1E293B)],
                      )),
            border: Border.all(
              color: isCurrent
                  ? const Color(0xFF00E5FF)
                  : (isUnlocked
                      ? const Color(0xFF93C5FD)
                      : const Color(0x4DFFFFFF)),
              width: isCurrent ? 3 : 1.8,
            ),
            boxShadow: [
              if (isCurrent)
                const BoxShadow(
                  color: Color(0x8000E5FF),
                  blurRadius: 14,
                  spreadRadius: 2,
                )
              else if (isUnlocked)
                const BoxShadow(
                  color: Color(0x44000000),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isUnlocked) ...[
                Text(
                  '$stageNum',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                // Stars row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (i) {
                    return Icon(
                      Icons.star_rounded,
                      size: 11,
                      color: i < stars
                          ? const Color(0xFFFFD54F)
                          : const Color(0x44FFFFFF),
                    );
                  }),
                ),
              ] else ...[
                const Icon(
                  Icons.lock_rounded,
                  size: 20,
                  color: Color(0x88FFFFFF),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStarChestNode(int stageNum) {
    final starsRequired = (stageNum / 10).round() * 20;
    final isClaimable = totalStars >= starsRequired;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 14),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xE6182654),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isClaimable
              ? const Color(0xFFFFD54F)
              : const Color(0x4D8CB4FF),
          width: isClaimable ? 2 : 1.2,
        ),
        boxShadow: [
          if (isClaimable)
            const BoxShadow(
              color: Color(0x80FFD54F),
              blurRadius: 14,
            ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.card_giftcard_rounded,
              color: Color(0xFFFFD54F), size: 28),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Star Vault ($starsRequired ⭐)',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const Text(
                '+250 Coins & 1 Sledgehammer',
                style: TextStyle(
                  fontSize: 11,
                  color: PrimalColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: isClaimable ? onClaimStarChest : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFB300),
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              isClaimable ? 'CLAIM' : '$totalStars/$starsRequired',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectingPath(int index) {
    return Container(
      width: 4,
      height: 24,
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0x4D8CB4FF),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
