import 'package:flutter/material.dart';
import 'package:primal_core/primal_core.dart';
import '../../storage/player_profile.dart';
import '../../theme/primal_colors.dart';

/// Modal dialog presenting the simulated Global Leaderboard:
/// - Top 10 Hall of Fame (Bots + Player when qualified)
/// - Segmented switch between Stages (Levels) and Continuum (Endless High Score)
/// - Total active community solvers counter
/// - Distinct pinned bottom card displaying player standing when outside Top 10
class LeaderboardDialog extends StatefulWidget {
  final PlayerProfile profile;

  const LeaderboardDialog({super.key, required this.profile});

  static Future<void> show(BuildContext context, PlayerProfile profile) {
    return showDialog(
      context: context,
      builder: (context) => LeaderboardDialog(profile: profile),
    );
  }

  @override
  State<LeaderboardDialog> createState() => _LeaderboardDialogState();
}

class _LeaderboardDialogState extends State<LeaderboardDialog> {
  late final PlayerProfile _profile;
  LeaderboardType _selectedType = LeaderboardType.levels;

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

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  @override
  Widget build(BuildContext context) {
    final playerPrimary = _selectedType == LeaderboardType.levels
        ? _profile.unlockedStage
        : _profile.continuumHighScore;

    final playerSecondary = _selectedType == LeaderboardType.levels
        ? _profile.totalStars
        : (_profile.continuumHighScore ~/ 4500).clamp(1, 99);

    final result = LeaderboardEngine.getLeaderboard(
      type: _selectedType,
      playerPrimary: playerPrimary,
      playerSecondary: playerSecondary,
      playerName: 'You',
      playerCountryCode: 'IR',
      playerCountryFlag: '🇮🇷',
      playerAvatarGlyph: '🌟',
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 680),
        decoration: BoxDecoration(
          color: PrimalColors.surfaceDark.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: PrimalColors.neonCyan.withValues(alpha: 0.5),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: PrimalColors.neonCyan.withValues(alpha: 0.2),
              blurRadius: 26,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          children: [
            // 1. Top Header Bar
            _buildHeader(result),

            // 2. Mode Selector Pill Tabs (Stages vs Continuum)
            _buildModeTabs(),

            const SizedBox(height: 10),

            // 3. Scrollable Top 10 Roster
            Expanded(
              child: ListView.separated(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                itemCount: result.top10.length,
                separatorBuilder: (_, __) => const SizedBox(height: 7),
                itemBuilder: (context, index) {
                  final entry = result.top10[index];
                  return _buildLeaderboardRow(entry, index + 1);
                },
              ),
            ),

            // 4. Distinct Pinned Bottom Card (When player is outside Top 10)
            if (!result.isPlayerInTop10) _buildPinnedPlayerCard(result),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(LeaderboardResult result) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 12, 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Glowing Trophy Icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD54F), Color(0xFFFF8F00)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFD54F).withValues(alpha: 0.4),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),

              // Title and Subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Leaderboard',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Season 1 • Global Solvers',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),

              // Close Button
              IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white70),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Community Stats & Tier Pills
          Row(
            children: [
              // Total Active Solvers
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.public_rounded,
                          size: 14, color: PrimalColors.neonCyan),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '${_formatNumber(result.totalSolvers)} Solvers',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Player Tier / Standing
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD54F).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFFFFD54F).withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.stars_rounded,
                          size: 14, color: Color(0xFFFFD54F)),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Top ${result.percentile}% · ${result.tierName}',
                          style: const TextStyle(
                            color: Color(0xFFFFD54F),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModeTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        height: 38,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: _buildTabPill(
                title: '🗺️ Stages',
                type: LeaderboardType.levels,
              ),
            ),
            Expanded(
              child: _buildTabPill(
                title: '♾️ Continuum',
                type: LeaderboardType.continuum,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabPill({
    required String title,
    required LeaderboardType type,
  }) {
    final isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () {
        if (!isSelected) {
          setState(() {
            _selectedType = type;
          });
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: isSelected
              ? const LinearGradient(
                  colors: [PrimalColors.neonCyan, Color(0xFF00B0FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: PrimalColors.neonCyan.withValues(alpha: 0.35),
                    blurRadius: 8,
                  ),
                ]
              : null,
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white70,
            fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildLeaderboardRow(LeaderboardEntry entry, int displayRank) {
    final isPodium = displayRank <= 3;
    final isPlayer = entry.isPlayer;

    Color rankColor = Colors.white70;
    Widget? rankIcon;

    if (displayRank == 1) {
      rankColor = const Color(0xFFFFD54F);
      rankIcon = const Text('👑', style: TextStyle(fontSize: 14));
    } else if (displayRank == 2) {
      rankColor = const Color(0xFFCFD8DC);
      rankIcon = const Text('🥈', style: TextStyle(fontSize: 14));
    } else if (displayRank == 3) {
      rankColor = const Color(0xFFFFAB91);
      rankIcon = const Text('🥉', style: TextStyle(fontSize: 14));
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isPlayer
            ? PrimalColors.neonCyan.withValues(alpha: 0.15)
            : Colors.white.withValues(alpha: isPodium ? 0.08 : 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isPlayer
              ? PrimalColors.neonCyan.withValues(alpha: 0.8)
              : isPodium
                  ? rankColor.withValues(alpha: 0.4)
                  : Colors.white.withValues(alpha: 0.08),
          width: isPlayer ? 1.6 : 1.0,
        ),
        boxShadow: isPlayer
            ? [
                BoxShadow(
                  color: PrimalColors.neonCyan.withValues(alpha: 0.25),
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          // Rank Badge
          SizedBox(
            width: 32,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (rankIcon != null) ...[
                  rankIcon,
                ] else ...[
                  Text(
                    '#$displayRank',
                    style: TextStyle(
                      color: rankColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Avatar with Country Flag
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: isPlayer
                        ? [PrimalColors.neonCyan, const Color(0xFF00B0FF)]
                        : [
                            const Color(0xFF38436B),
                            const Color(0xFF1E284A),
                          ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: isPlayer
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  entry.avatarGlyph,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              Positioned(
                bottom: -2,
                right: -4,
                child: Text(
                  entry.countryFlag,
                  style: const TextStyle(fontSize: 10),
                ),
              ),
            ],
          ),
          const SizedBox(width: 10),

          // Username & Tier Chip
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        entry.username,
                        style: TextStyle(
                          color:
                              isPlayer ? PrimalColors.neonCyan : Colors.white,
                          fontWeight:
                              isPlayer ? FontWeight.w900 : FontWeight.bold,
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isPlayer) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: PrimalColors.neonCyan,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'YOU',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  entry.title,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.55),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Primary & Secondary Scores
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _selectedType == LeaderboardType.levels
                    ? 'Stage ${entry.primaryScore}'
                    : '${_formatNumber(entry.primaryScore)} pts',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _selectedType == LeaderboardType.levels
                    ? '${entry.secondaryScore} ⭐'
                    : 'Wave ${entry.secondaryScore}',
                style: const TextStyle(
                  color: Color(0xFFFFD54F),
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPinnedPlayerCard(LeaderboardResult result) {
    final entry = result.playerEntry;
    final lastTop10 = result.top10.last;

    final gapText = _selectedType == LeaderboardType.levels
        ? (lastTop10.primaryScore - entry.primaryScore > 0
            ? '${lastTop10.primaryScore - entry.primaryScore} stages to Top 10'
            : 'Close to Top 10!')
        : (lastTop10.primaryScore - entry.primaryScore > 0
            ? '${_formatNumber(lastTop10.primaryScore - entry.primaryScore)} pts to Top 10'
            : 'Close to Top 10!');

    return Container(
      decoration: BoxDecoration(
        color: PrimalColors.surfaceElevated,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        border: Border(
          top: BorderSide(
            color: PrimalColors.neonCyan.withValues(alpha: 0.4),
            width: 1.5,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Section Label
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'YOUR GLOBAL STANDING',
                style: TextStyle(
                  color: PrimalColors.neonCyan,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
              Text(
                gapText,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Pinned Player Card Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  PrimalColors.neonCyan.withValues(alpha: 0.18),
                  const Color(0xFF00B0FF).withValues(alpha: 0.08),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: PrimalColors.neonCyan.withValues(alpha: 0.7),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                // Estimated Global Rank Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: PrimalColors.neonCyan.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    '#${_formatNumber(entry.rank)}',
                    style: const TextStyle(
                      color: PrimalColors.neonCyan,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Avatar
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [
                            PrimalColors.neonCyan,
                            Color(0xFF00B0FF),
                          ],
                        ),
                        border: Border.all(color: Colors.white, width: 1),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        entry.avatarGlyph,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                    Positioned(
                      bottom: -2,
                      right: -3,
                      child: Text(
                        entry.countryFlag,
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 10),

                // Player name & Percentile
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'You',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: PrimalColors.neonCyan,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'YOU',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Top ${result.percentile}% · ${result.tierName}',
                        style: const TextStyle(
                          color: Color(0xFFFFD54F),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                // Current Progress
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _selectedType == LeaderboardType.levels
                          ? 'Stage ${entry.primaryScore}'
                          : '${_formatNumber(entry.primaryScore)} pts',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _selectedType == LeaderboardType.levels
                          ? '${entry.secondaryScore} ⭐'
                          : 'Wave ${entry.secondaryScore}',
                      style: const TextStyle(
                        color: Color(0xFFFFD54F),
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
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
}
