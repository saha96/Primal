/// Pure Dart leaderboard model and structures.
/// Zero Flutter / UI dependencies.
enum LeaderboardType {
  levels,
  continuum,
}

/// A single entry in the leaderboard (either a top solver or the player)
class LeaderboardEntry {
  final int rank;
  final String username;
  final String countryCode;
  final String countryFlag;
  final String avatarGlyph;
  final int primaryScore; // Stage number (levels) or High Score (continuum)
  final int
      secondaryScore; // Total stars (levels) or Waves survived (continuum)
  final String title;
  final bool isPlayer;

  const LeaderboardEntry({
    required this.rank,
    required this.username,
    required this.countryCode,
    required this.countryFlag,
    required this.avatarGlyph,
    required this.primaryScore,
    required this.secondaryScore,
    required this.title,
    this.isPlayer = false,
  });

  LeaderboardEntry copyWith({
    int? rank,
    String? username,
    String? countryCode,
    String? countryFlag,
    String? avatarGlyph,
    int? primaryScore,
    int? secondaryScore,
    String? title,
    bool? isPlayer,
  }) {
    return LeaderboardEntry(
      rank: rank ?? this.rank,
      username: username ?? this.username,
      countryCode: countryCode ?? this.countryCode,
      countryFlag: countryFlag ?? this.countryFlag,
      avatarGlyph: avatarGlyph ?? this.avatarGlyph,
      primaryScore: primaryScore ?? this.primaryScore,
      secondaryScore: secondaryScore ?? this.secondaryScore,
      title: title ?? this.title,
      isPlayer: isPlayer ?? this.isPlayer,
    );
  }
}

/// Comprehensive leaderboard response containing Top 10 roster,
/// player standing, tier, and community statistics.
class LeaderboardResult {
  final LeaderboardType type;
  final List<LeaderboardEntry> top10;
  final LeaderboardEntry playerEntry;
  final bool isPlayerInTop10;
  final int totalSolvers;
  final double percentile; // e.g. 4.2 for Top 4.2%
  final String tierName;

  const LeaderboardResult({
    required this.type,
    required this.top10,
    required this.playerEntry,
    required this.isPlayerInTop10,
    required this.totalSolvers,
    required this.percentile,
    required this.tierName,
  });
}
