import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:primal_core/primal_core.dart';
import '../../storage/player_profile.dart';
import '../../theme/primal_colors.dart';
import '../rendering/tile_painter.dart';

/// Modal dialog presenting the Prime Codex discovery book & lore
class CodexDialog extends StatefulWidget {
  final PlayerProfile profile;
  final VoidCallback onClose;

  const CodexDialog({
    super.key,
    required this.profile,
    required this.onClose,
  });

  @override
  State<CodexDialog> createState() => _CodexDialogState();
}

class _CodexDialogState extends State<CodexDialog> {
  @override
  void initState() {
    super.initState();
    widget.profile.addListener(_onProfileChanged);
  }

  @override
  void dispose() {
    widget.profile.removeListener(_onProfileChanged);
    super.dispose();
  }

  void _onProfileChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final discoveredCount = widget.profile.discoveredCodexValues.length;
    final totalCount = PrimeCodex.entries.length;

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 540,
          height: 640,
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          decoration: BoxDecoration(
            color: const Color(0xFF0F1535).withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: PrimalColors.primaryCyan.withValues(alpha: 0.4),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.7),
                blurRadius: 36,
                offset: const Offset(0, 16),
              ),
              BoxShadow(
                color: PrimalColors.primaryCyan.withValues(alpha: 0.15),
                blurRadius: 28,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Column(
                children: [
                  // Header
                  _buildHeader(discoveredCount, totalCount),
                  const Divider(color: Color(0xFF232D5B), height: 1),
                  // Entries List
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: PrimeCodex.entries.length,
                      itemBuilder: (context, index) {
                        final entry = PrimeCodex.entries[index];
                        final isDiscovered = widget
                            .profile.discoveredCodexValues
                            .contains(entry.value);
                        final isClaimed = widget.profile.claimedCodexRewards
                            .contains(entry.value);

                        return _buildCodexCard(entry, isDiscovered, isClaimed);
                      },
                    ),
                  ),
                  const Divider(color: Color(0xFF232D5B), height: 1),
                  // Bottom Bar
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF232D5B),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                        ),
                        onPressed: widget.onClose,
                        child: const Text(
                          'Close Codex',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(int discovered, int total) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF141C48), Color(0xFF10163A)],
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: PrimalColors.solarGold.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: PrimalColors.solarGold.withValues(alpha: 0.4),
              ),
            ),
            child: const Icon(
              Icons.auto_stories,
              color: PrimalColors.solarGold,
              size: 26,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'THE PRIME CODEX',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Mathematical Factorizations & Lore',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD54F).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFFFD54F).withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.monetization_on_rounded,
                    size: 16, color: Color(0xFFFFCA28)),
                const SizedBox(width: 4),
                Text(
                  '${widget.profile.coins}',
                  style: const TextStyle(
                    color: Color(0xFFFFD54F),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: PrimalColors.primaryCyan.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: PrimalColors.primaryCyan.withValues(alpha: 0.5),
              ),
            ),
            child: Text(
              '$discovered / $total',
              style: const TextStyle(
                color: PrimalColors.primaryCyan,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCodexCard(CodexEntry entry, bool isDiscovered, bool isClaimed) {
    if (!isDiscovered) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF13193C).withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.3),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.lock_outline,
                  color: Color(0xFF6B7280),
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Undiscovered Rune',
                    style: TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Contains ${entry.primeIndices.length} Prime Factors',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final dummyTile = Tile(entry.primeIndices);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF18224E),
            const Color(0xFF121A3D).withValues(alpha: 0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: PrimalColors.primaryCyan.withValues(alpha: 0.35),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Custom Pip Tile Preview
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFF0E132D),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: PrimalColors.primaryCyan.withValues(alpha: 0.4),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: PrimalColors.primaryCyan.withValues(alpha: 0.2),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: CustomPaint(
                    size: const Size(56, 56),
                    painter: TilePainter(
                      tile: dummyTile,
                      mathMode: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          entry.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color:
                                PrimalColors.solarGold.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color:
                                  PrimalColors.solarGold.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            entry.formula,
                            style: const TextStyle(
                              color: PrimalColors.solarGold,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Value: ${entry.value}',
                      style: const TextStyle(
                        color: PrimalColors.primaryCyan,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '"${entry.lore}"',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 12,
              fontStyle: FontStyle.italic,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (!isClaimed)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PrimalColors.solarGold,
                    foregroundColor: Colors.black,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    setState(() {
                      widget.profile.claimCodexReward(entry.value);
                    });
                  },
                  icon: const Icon(Icons.stars, size: 16),
                  label: Text(
                    'Claim +${entry.rewardCoins}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                )
              else
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.green.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check, size: 14, color: Colors.greenAccent),
                      SizedBox(width: 4),
                      Text(
                        'Claimed',
                        style: TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
