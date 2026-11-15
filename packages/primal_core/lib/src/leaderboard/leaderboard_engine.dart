import 'dart:math' as math;
import 'leaderboard_entry.dart';

/// Pure Dart procedural ranking engine and simulated global leaderboard.
/// Models player progression against a realistic global distribution of 84,250 active solvers.
class LeaderboardEngine {
  /// Total simulated active players worldwide in Season 1
  static const int totalActiveSolvers = 84250;

  /// Top 10 Elite Solvers for Stage / Levels Mode
  static const List<LeaderboardEntry> defaultLevelsTop10 = [
    LeaderboardEntry(
      rank: 1,
      username: 'NovaPrime',
      countryCode: 'US',
      countryFlag: '🇺🇸',
      avatarGlyph: '👑',
      primaryScore: 125,
      secondaryScore: 375,
      title: 'Prime Sovereign',
    ),
    LeaderboardEntry(
      rank: 2,
      username: 'Euler7',
      countryCode: 'DE',
      countryFlag: '🇩🇪',
      avatarGlyph: '⚡',
      primaryScore: 121,
      secondaryScore: 362,
      title: 'Archon',
    ),
    LeaderboardEntry(
      rank: 3,
      username: 'Astraea',
      countryCode: 'JP',
      countryFlag: '🇯🇵',
      avatarGlyph: '🌸',
      primaryScore: 118,
      secondaryScore: 350,
      title: 'Archon',
    ),
    LeaderboardEntry(
      rank: 4,
      username: 'QuantumBeast',
      countryCode: 'CA',
      countryFlag: '🇨🇦',
      avatarGlyph: '🐺',
      primaryScore: 114,
      secondaryScore: 338,
      title: 'Grandmaster',
    ),
    LeaderboardEntry(
      rank: 5,
      username: 'RuneSeeker',
      countryCode: 'SE',
      countryFlag: '🇸🇪',
      avatarGlyph: '🔮',
      primaryScore: 110,
      secondaryScore: 325,
      title: 'Grandmaster',
    ),
    LeaderboardEntry(
      rank: 6,
      username: 'ZeroKelvin',
      countryCode: 'GB',
      countryFlag: '🇬🇧',
      avatarGlyph: '❄️',
      primaryScore: 106,
      secondaryScore: 312,
      title: 'Master',
    ),
    LeaderboardEntry(
      rank: 7,
      username: 'CosmicFalcon',
      countryCode: 'FR',
      countryFlag: '🇫🇷',
      avatarGlyph: '🦅',
      primaryScore: 102,
      secondaryScore: 301,
      title: 'Master',
    ),
    LeaderboardEntry(
      rank: 8,
      username: 'Hyperion',
      countryCode: 'KR',
      countryFlag: '🇰🇷',
      avatarGlyph: '🌟',
      primaryScore: 98,
      secondaryScore: 288,
      title: 'Master',
    ),
    LeaderboardEntry(
      rank: 9,
      username: 'Solaris',
      countryCode: 'BR',
      countryFlag: '🇧🇷',
      avatarGlyph: '☀️',
      primaryScore: 95,
      secondaryScore: 276,
      title: 'Diamond',
    ),
    LeaderboardEntry(
      rank: 10,
      username: 'Archimedes9',
      countryCode: 'IR',
      countryFlag: '🇮🇷',
      avatarGlyph: '🏛️',
      primaryScore: 92,
      secondaryScore: 265,
      title: 'Diamond',
    ),
  ];

  /// Top 10 Elite Solvers for Continuum (Endless) High Score Mode
  static const List<LeaderboardEntry> defaultContinuumTop10 = [
    LeaderboardEntry(
      rank: 1,
      username: 'NovaPrime',
      countryCode: 'US',
      countryFlag: '🇺🇸',
      avatarGlyph: '👑',
      primaryScore: 198450,
      secondaryScore: 42,
      title: 'Continuum Overlord',
    ),
    LeaderboardEntry(
      rank: 2,
      username: 'QuantumBeast',
      countryCode: 'CA',
      countryFlag: '🇨🇦',
      avatarGlyph: '🐺',
      primaryScore: 176200,
      secondaryScore: 38,
      title: 'Grandmaster',
    ),
    LeaderboardEntry(
      rank: 3,
      username: 'Euler7',
      countryCode: 'DE',
      countryFlag: '🇩🇪',
      avatarGlyph: '⚡',
      primaryScore: 162800,
      secondaryScore: 35,
      title: 'Grandmaster',
    ),
    LeaderboardEntry(
      rank: 4,
      username: 'Astraea',
      countryCode: 'JP',
      countryFlag: '🇯🇵',
      avatarGlyph: '🌸',
      primaryScore: 149300,
      secondaryScore: 32,
      title: 'Master',
    ),
    LeaderboardEntry(
      rank: 5,
      username: 'ZeroKelvin',
      countryCode: 'GB',
      countryFlag: '🇬🇧',
      avatarGlyph: '❄️',
      primaryScore: 135900,
      secondaryScore: 29,
      title: 'Master',
    ),
    LeaderboardEntry(
      rank: 6,
      username: 'RuneSeeker',
      countryCode: 'SE',
      countryFlag: '🇸🇪',
      avatarGlyph: '🔮',
      primaryScore: 124100,
      secondaryScore: 27,
      title: 'Master',
    ),
    LeaderboardEntry(
      rank: 7,
      username: 'Solaris',
      countryCode: 'BR',
      countryFlag: '🇧🇷',
      avatarGlyph: '☀️',
      primaryScore: 112600,
      secondaryScore: 24,
      title: 'Diamond',
    ),
    LeaderboardEntry(
      rank: 8,
      username: 'Hyperion',
      countryCode: 'KR',
      countryFlag: '🇰🇷',
      avatarGlyph: '🌟',
      primaryScore: 104200,
      secondaryScore: 22,
      title: 'Diamond',
    ),
    LeaderboardEntry(
      rank: 9,
      username: 'CosmicFalcon',
      countryCode: 'FR',
      countryFlag: '🇫🇷',
      avatarGlyph: '🦅',
      primaryScore: 96800,
      secondaryScore: 20,
      title: 'Diamond',
    ),
    LeaderboardEntry(
      rank: 10,
      username: 'Archimedes9',
      countryCode: 'IR',
      countryFlag: '🇮🇷',
      avatarGlyph: '🏛️',
      primaryScore: 89500,
      secondaryScore: 19,
      title: 'Platinum',
    ),
  ];

  /// Estimates the player's global ranking in Levels mode based on unlocked stage and total stars.
  /// If player outscores any of the Top 10 bots, returns 1..10.
  /// Otherwise, returns an estimated rank between 11 and totalActiveSolvers.
  static int estimateLevelsRank({
    required int stage,
    required int stars,
    List<LeaderboardEntry> top10 = defaultLevelsTop10,
  }) {
    // 1. Check if player enters Top 10
    final lastTop10 = top10.last;
    final beatsLastBot = (stage > lastTop10.primaryScore) ||
        (stage == lastTop10.primaryScore && stars >= lastTop10.secondaryScore);

    if (beatsLastBot) {
      int rank = 1;
      for (final bot in top10) {
        if (bot.primaryScore > stage ||
            (bot.primaryScore == stage && bot.secondaryScore > stars)) {
          rank++;
        }
      }
      return rank.clamp(1, 10);
    }

    // 2. Continuous estimation curve for ranks 11..totalActiveSolvers
    const int baseUnranked = 58000;
    final double targetStage = (lastTop10.primaryScore - 1).toDouble();
    final double normalizedStage = ((stage - 1) / targetStage).clamp(0.0, 1.0);

    // Star efficiency bonus (up to 12% boost in standing)
    final double starRatio =
        stage > 0 ? (stars / (stage * 3.0)).clamp(0.0, 1.0) : 0.0;
    final double starDiscount = 1.0 - (starRatio * 0.12);

    final double curve =
        math.pow(1.0 - normalizedStage, 2.4).toDouble() * starDiscount;
    final int estimated = 11 + ((baseUnranked - 11) * curve).round();

    return estimated.clamp(11, totalActiveSolvers);
  }

  /// Estimates the player's global ranking in Continuum mode based on high score.
  /// If player outscores any of the Top 10 bots, returns 1..10.
  /// Otherwise, returns an estimated rank between 11 and totalActiveSolvers.
  static int estimateContinuumRank({
    required int score,
    List<LeaderboardEntry> top10 = defaultContinuumTop10,
  }) {
    // 1. Check if player enters Top 10
    final lastTop10 = top10.last;
    if (score >= lastTop10.primaryScore) {
      int rank = 1;
      for (final bot in top10) {
        if (bot.primaryScore > score) {
          rank++;
        }
      }
      return rank.clamp(1, 10);
    }

    // 2. Continuous estimation curve for ranks 11..totalActiveSolvers
    const int baseUnranked = 64000;
    final double targetScore = lastTop10.primaryScore.toDouble();
    final double normalizedScore = (score / targetScore).clamp(0.0, 1.0);

    final double curve = math.pow(1.0 - normalizedScore, 2.6).toDouble();
    final int estimated = 11 + ((baseUnranked - 11) * curve).round();

    return estimated.clamp(11, totalActiveSolvers);
  }

  /// Resolves the competitive tier name for a given rank
  static String resolveTier(int rank) {
    if (rank <= 3) return 'Archon';
    if (rank <= 10) return 'Sovereign';
    if (rank <= 420) return 'Grandmaster';
    if (rank <= 1680) return 'Master';
    if (rank <= 4200) return 'Diamond';
    if (rank <= 12600) return 'Platinum';
    if (rank <= 25200) return 'Gold';
    if (rank <= 50500) return 'Silver';
    return 'Bronze';
  }

  /// Calculates full LeaderboardResult for UI presentation
  static LeaderboardResult getLeaderboard({
    required LeaderboardType type,
    required int playerPrimary,
    required int playerSecondary,
    String playerName = 'You',
    String playerCountryCode = 'IR',
    String playerCountryFlag = '🇮🇷',
    String playerAvatarGlyph = '🌟',
  }) {
    final baseTop10 = type == LeaderboardType.levels
        ? defaultLevelsTop10
        : defaultContinuumTop10;

    final rank = type == LeaderboardType.levels
        ? estimateLevelsRank(
            stage: playerPrimary,
            stars: playerSecondary,
            top10: baseTop10,
          )
        : estimateContinuumRank(
            score: playerPrimary,
            top10: baseTop10,
          );

    final tier = resolveTier(rank);
    final isPlayerInTop10 = rank <= 10;

    final playerEntry = LeaderboardEntry(
      rank: rank,
      username: playerName,
      countryCode: playerCountryCode,
      countryFlag: playerCountryFlag,
      avatarGlyph: playerAvatarGlyph,
      primaryScore: playerPrimary,
      secondaryScore: playerSecondary,
      title: tier,
      isPlayer: true,
    );

    final List<LeaderboardEntry> presentedTop10 = [];

    if (isPlayerInTop10) {
      // Merge player into the top 10 list and truncate to exactly 10
      final combined = <LeaderboardEntry>[...baseTop10, playerEntry];
      combined.sort((a, b) {
        if (b.primaryScore != a.primaryScore) {
          return b.primaryScore.compareTo(a.primaryScore);
        }
        return b.secondaryScore.compareTo(a.secondaryScore);
      });

      for (int i = 0; i < 10 && i < combined.length; i++) {
        presentedTop10.add(combined[i].copyWith(rank: i + 1));
      }
    } else {
      presentedTop10.addAll(baseTop10);
    }

    final percentile = (rank / totalActiveSolvers) * 100.0;

    return LeaderboardResult(
      type: type,
      top10: presentedTop10,
      playerEntry: playerEntry,
      isPlayerInTop10: isPlayerInTop10,
      totalSolvers: totalActiveSolvers,
      percentile: double.parse(percentile.toStringAsFixed(1)),
      tierName: tier,
    );
  }
}
