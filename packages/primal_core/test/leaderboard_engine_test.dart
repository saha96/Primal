import 'package:primal_core/primal_core.dart';
import 'package:test/test.dart';

void main() {
  group('LeaderboardEngine Core Algorithm Tests', () {
    test('default rosters have exactly 10 sorted entries', () {
      expect(LeaderboardEngine.defaultLevelsTop10.length, equals(10));
      expect(LeaderboardEngine.defaultContinuumTop10.length, equals(10));

      for (int i = 0; i < 9; i++) {
        final a = LeaderboardEngine.defaultLevelsTop10[i];
        final b = LeaderboardEngine.defaultLevelsTop10[i + 1];
        expect(a.rank, equals(i + 1));
        expect(a.primaryScore, greaterThanOrEqualTo(b.primaryScore));
      }

      for (int i = 0; i < 9; i++) {
        final a = LeaderboardEngine.defaultContinuumTop10[i];
        final b = LeaderboardEngine.defaultContinuumTop10[i + 1];
        expect(a.rank, equals(i + 1));
        expect(a.primaryScore, greaterThanOrEqualTo(b.primaryScore));
      }
    });

    test('Levels mode: rank progresses monotonically from casual to Top 10',
        () {
      final rankStage1 =
          LeaderboardEngine.estimateLevelsRank(stage: 1, stars: 0);
      final rankStage10 =
          LeaderboardEngine.estimateLevelsRank(stage: 10, stars: 25);
      final rankStage30 =
          LeaderboardEngine.estimateLevelsRank(stage: 30, stars: 80);
      final rankStage60 =
          LeaderboardEngine.estimateLevelsRank(stage: 60, stars: 170);
      final rankStage90 =
          LeaderboardEngine.estimateLevelsRank(stage: 90, stars: 250);

      expect(rankStage1, greaterThan(rankStage10));
      expect(rankStage10, greaterThan(rankStage30));
      expect(rankStage30, greaterThan(rankStage60));
      expect(rankStage60, greaterThan(rankStage90));

      expect(
          rankStage1, lessThanOrEqualTo(LeaderboardEngine.totalActiveSolvers));
      expect(rankStage90,
          greaterThan(10)); // close to Top 10, but below Archimedes9

      // Extra stars give bonus standing
      final rankStage30FewStars =
          LeaderboardEngine.estimateLevelsRank(stage: 30, stars: 30);
      expect(rankStage30,
          lessThan(rankStage30FewStars)); // 80 stars ranks higher than 30 stars
    });

    test('Levels mode: exceeding thresholds breaks into Top 10 and #1', () {
      // Archimedes9 has Stage 92, 265 stars. Stage 93 beats him!
      final rankStage93 =
          LeaderboardEngine.estimateLevelsRank(stage: 93, stars: 270);
      expect(rankStage93, equals(10));

      // Stage 115 beats QuantumBeast (114) -> Rank 4
      final rankStage115 =
          LeaderboardEngine.estimateLevelsRank(stage: 115, stars: 340);
      expect(rankStage115, equals(4));

      // Stage 130 beats NovaPrime (125) -> Rank 1 World Champion
      final rankChampion =
          LeaderboardEngine.estimateLevelsRank(stage: 130, stars: 390);
      expect(rankChampion, equals(1));
    });

    test('Continuum mode: rank progresses monotonically with score', () {
      final rank0 = LeaderboardEngine.estimateContinuumRank(score: 0);
      final rank5k = LeaderboardEngine.estimateContinuumRank(score: 5000);
      final rank25k = LeaderboardEngine.estimateContinuumRank(score: 25000);
      final rank60k = LeaderboardEngine.estimateContinuumRank(score: 60000);
      final rank85k = LeaderboardEngine.estimateContinuumRank(score: 85000);

      expect(rank0, greaterThan(rank5k));
      expect(rank5k, greaterThan(rank25k));
      expect(rank25k, greaterThan(rank60k));
      expect(rank60k, greaterThan(rank85k));
      expect(rank85k, greaterThan(10));

      // Over 89,500 enters Top 10
      final rankTop10 = LeaderboardEngine.estimateContinuumRank(score: 90000);
      expect(rankTop10, equals(10));

      // Over 200,000 takes #1 World Record
      final rankRecord = LeaderboardEngine.estimateContinuumRank(score: 210000);
      expect(rankRecord, equals(1));
    });

    test('getLeaderboard builds valid result for outside and inside Top 10',
        () {
      // Outside Top 10
      final outsideRes = LeaderboardEngine.getLeaderboard(
        type: LeaderboardType.levels,
        playerPrimary: 15,
        playerSecondary: 40,
        playerName: 'CosmicTraveler',
      );
      expect(outsideRes.isPlayerInTop10, isFalse);
      expect(outsideRes.top10.length, equals(10));
      expect(outsideRes.top10.any((e) => e.isPlayer), isFalse);
      expect(outsideRes.playerEntry.isPlayer, isTrue);
      expect(outsideRes.playerEntry.rank, greaterThan(10));
      expect(outsideRes.totalSolvers, equals(84250));
      expect(outsideRes.percentile, greaterThan(0.0));

      // Inside Top 10
      final insideRes = LeaderboardEngine.getLeaderboard(
        type: LeaderboardType.continuum,
        playerPrimary: 170000,
        playerSecondary: 37,
        playerName: 'ElitePrime',
      );
      expect(insideRes.isPlayerInTop10, isTrue);
      expect(insideRes.top10.length, equals(10));
      expect(insideRes.top10.any((e) => e.isPlayer), isTrue);
      final playerInList = insideRes.top10.firstWhere((e) => e.isPlayer);
      expect(playerInList.rank,
          equals(3)); // Beats Euler7 (162.8k) but behind QuantumBeast (176.2k)
      expect(insideRes.tierName, equals('Archon'));
    });
  });
}
