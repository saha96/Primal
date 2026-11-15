import 'package:flutter/foundation.dart';
import 'package:primal_core/primal_core.dart';
import 'profile_storage.dart';
import 'season_pass.dart';

/// Player profile data managing persistent coins, levels, stars, codex discoveries,
/// streak, Season Pass stardust, themes, and weekly challenge scores.
/// Pure Dart/Flutter zero-dependency implementation.
class PlayerProfile extends ChangeNotifier {
  static PlayerProfile? _instance;
  static PlayerProfile get current => _instance ??= PlayerProfile();

  static void setInstance(PlayerProfile profile) {
    _instance = profile;
  }

  int coins;
  int lives;
  int unlockedStage;
  final Map<int, int> stageStars; // stage -> stars (1, 2, or 3)
  int winStreak;
  int hammers;
  final Set<int> discoveredCodexValues;
  final Set<int> claimedCodexRewards;

  // Phase 3: Season Pass & Themes
  int seasonStardust;
  final Set<int> claimedFreeTiers;
  final Set<int> claimedSkyTiers;
  bool isSkyPassUnlocked;
  String activeCosmeticTheme;

  // Phase 3: Weekly Mutation Challenges
  final Map<String, int> weeklyBestScores; // weekId -> score

  // Leaderboard / Mode High Scores
  int continuumHighScore;

  PlayerProfile({
    this.coins = 150,
    this.lives = 5,
    this.unlockedStage = 1,
    Map<int, int>? stageStars,
    this.winStreak = 0,
    this.hammers = 3,
    Set<int>? discoveredCodexValues,
    Set<int>? claimedCodexRewards,
    this.seasonStardust = 0,
    Set<int>? claimedFreeTiers,
    Set<int>? claimedSkyTiers,
    this.isSkyPassUnlocked = false,
    this.activeCosmeticTheme = 'standard',
    Map<String, int>? weeklyBestScores,
    this.continuumHighScore = 0,
  })  : stageStars = stageStars ?? {},
        discoveredCodexValues = discoveredCodexValues ?? {2, 3, 5, 7, 6, 10},
        claimedCodexRewards = claimedCodexRewards ?? {},
        claimedFreeTiers = claimedFreeTiers ?? {},
        claimedSkyTiers = claimedSkyTiers ?? {},
        weeklyBestScores = weeklyBestScores ?? {} {
    _instance ??= this;
  }

  /// Serialize profile to JSON map
  Map<String, dynamic> toJson() => {
        'coins': coins,
        'lives': lives,
        'unlockedStage': unlockedStage,
        'stageStars': stageStars.map((k, v) => MapEntry(k.toString(), v)),
        'winStreak': winStreak,
        'hammers': hammers,
        'discoveredCodex': discoveredCodexValues.toList(),
        'claimedRewards': claimedCodexRewards.toList(),
        'seasonStardust': seasonStardust,
        'claimedFreeTiers': claimedFreeTiers.toList(),
        'claimedSkyTiers': claimedSkyTiers.toList(),
        'isSkyPassUnlocked': isSkyPassUnlocked,
        'activeCosmeticTheme': activeCosmeticTheme,
        'weeklyBestScores': weeklyBestScores,
        'continuumHighScore': continuumHighScore,
      };

  /// Restore profile from JSON map
  factory PlayerProfile.fromJson(Map<String, dynamic> data) {
    final stars = <int, int>{};
    if (data['stageStars'] is Map) {
      (data['stageStars'] as Map).forEach((k, v) {
        stars[int.tryParse(k.toString()) ?? 1] = v as int;
      });
    }
    final discovered = (data['discoveredCodex'] as List<dynamic>?)
            ?.map((e) => e as int)
            .toSet() ??
        {2, 3, 5, 7, 6, 10};
    final claimed = (data['claimedRewards'] as List<dynamic>?)
            ?.map((e) => e as int)
            .toSet() ??
        {};
    final freeTiers = (data['claimedFreeTiers'] as List<dynamic>?)
            ?.map((e) => e as int)
            .toSet() ??
        {};
    final skyTiers = (data['claimedSkyTiers'] as List<dynamic>?)
            ?.map((e) => e as int)
            .toSet() ??
        {};
    final weeklyScores = <String, int>{};
    if (data['weeklyBestScores'] is Map) {
      (data['weeklyBestScores'] as Map).forEach((k, v) {
        weeklyScores[k.toString()] = v as int;
      });
    }

    return PlayerProfile(
      coins: data['coins'] as int? ?? 150,
      lives: data['lives'] as int? ?? 5,
      unlockedStage: data['unlockedStage'] as int? ?? 1,
      stageStars: stars,
      winStreak: data['winStreak'] as int? ?? 0,
      hammers: data['hammers'] as int? ?? 3,
      discoveredCodexValues: discovered,
      claimedCodexRewards: claimed,
      seasonStardust: data['seasonStardust'] as int? ?? 0,
      claimedFreeTiers: freeTiers,
      claimedSkyTiers: skyTiers,
      isSkyPassUnlocked: data['isSkyPassUnlocked'] as bool? ?? false,
      activeCosmeticTheme: data['activeCosmeticTheme'] as String? ?? 'standard',
      weeklyBestScores: weeklyScores,
      continuumHighScore: data['continuumHighScore'] as int? ?? 0,
    );
  }

  /// Loads persistent profile from local storage, or creates default
  static Future<PlayerProfile> init() async {
    final loaded = await ProfileStorage.load();
    _instance = loaded;
    return loaded;
  }

  /// Save profile changes to persistent storage asynchronously.
  Future<void> save() async {
    notifyListeners();
    await ProfileStorage.save(this);
  }

  /// Records a stage victory, updates stars, unlocked stage, win-streak, and Stardust
  void recordWin({required int stage, required int stars}) {
    final currentBest = stageStars[stage] ?? 0;
    if (stars > currentBest) {
      stageStars[stage] = stars;
    }
    if (stage >= unlockedStage) {
      unlockedStage = stage + 1;
    }
    winStreak += 1;
    // Win streak bonus reward: +25 coins per streak win
    coins += 25 + (winStreak * 10);
    // Award Stardust for Season Pass (+15 per stage win)
    seasonStardust += 15 + (stars * 5);
    notifyListeners();
    save();
  }

  /// Records a loss or restart, resetting streak
  void recordLoss() {
    winStreak = 0;
    notifyListeners();
    save();
  }

  /// Adds Season Pass Stardust (✦)
  void addStardust(int amount) {
    seasonStardust += amount;
    save();
  }

  /// Unlocks the Sky Pass track using coins
  bool unlockSkyPass({int cost = 500}) {
    if (coins >= cost && !isSkyPassUnlocked) {
      coins -= cost;
      isSkyPassUnlocked = true;
      save();
      return true;
    }
    return false;
  }

  /// Claims reward for a Season Pass tier
  bool claimTierReward(int tier, {required bool isSkyTrack}) {
    final currentUnlockedTier = SeasonPass.currentTier(seasonStardust);
    if (tier > currentUnlockedTier) return false;

    final tierDef = SeasonPass.tiers.firstWhere((t) => t.tier == tier);

    if (isSkyTrack) {
      if (!isSkyPassUnlocked || claimedSkyTiers.contains(tier)) return false;
      if (tierDef.skyCosmeticTheme != null) {
        activeCosmeticTheme = tierDef.skyCosmeticTheme!;
      }
      if (tierDef.skyRewardCoins > 0) {
        coins += tierDef.skyRewardCoins;
      }
      if (tierDef.skyRewardHammers > 0) {
        hammers += tierDef.skyRewardHammers;
      }
      claimedSkyTiers.add(tier);
      save();
      return true;
    } else {
      if (claimedFreeTiers.contains(tier)) return false;
      if (tierDef.freeRewardCoins > 0) {
        coins += tierDef.freeRewardCoins;
      }
      if (tierDef.freeRewardHammers > 0) {
        hammers += tierDef.freeRewardHammers;
      }
      claimedFreeTiers.add(tier);
      save();
      return true;
    }
  }

  /// Sets active cosmetic theme
  void setActiveTheme(String theme) {
    activeCosmeticTheme = theme;
    save();
  }

  /// Records high score in a weekly mutation run and awards bonus Stardust
  void recordWeeklyScore(String weekId, int score) {
    final currentBest = weeklyBestScores[weekId] ?? 0;
    if (score > currentBest) {
      weeklyBestScores[weekId] = score;
    }
    // Award stardust for participating in weekly challenge
    addStardust(25 + (score ~/ 100));
    save();
  }

  /// Add newly discovered composite number to the Prime Codex
  void discoverNumber(int value) {
    if (!discoveredCodexValues.contains(value)) {
      discoveredCodexValues.add(value);
      save();
    }
  }

  /// Claim coin reward for a discovered codex rune
  bool claimCodexReward(int value) {
    if (discoveredCodexValues.contains(value) &&
        !claimedCodexRewards.contains(value)) {
      final entry = PrimeCodex.findByValue(value);
      final reward = entry?.rewardCoins ?? 50;
      coins += reward;
      claimedCodexRewards.add(value);
      save();
      return true;
    }
    return false;
  }

  int get totalStars => stageStars.values.fold(0, (sum, s) => sum + s);

  /// Clears all saved player progress and resets to initial defaults
  Future<void> clearData() async {
    coins = 150;
    lives = 5;
    unlockedStage = 1;
    stageStars.clear();
    winStreak = 0;
    hammers = 3;
    discoveredCodexValues.clear();
    discoveredCodexValues.addAll({2, 3, 5, 7, 6, 10});
    claimedCodexRewards.clear();
    seasonStardust = 0;
    claimedFreeTiers.clear();
    claimedSkyTiers.clear();
    isSkyPassUnlocked = false;
    activeCosmeticTheme = 'standard';
    weeklyBestScores.clear();
    continuumHighScore = 0;
    await save();
  }

  /// Records high score in Continuum mode
  void recordContinuumScore(int score) {
    if (score > continuumHighScore) {
      continuumHighScore = score;
      save();
    }
  }

  void addCoins(int amount) {
    coins += amount;
    save();
  }

  bool spendCoins(int amount) {
    if (coins >= amount) {
      coins -= amount;
      save();
      return true;
    }
    return false;
  }

  void addHammer(int amount) {
    hammers += amount;
    save();
  }
}
