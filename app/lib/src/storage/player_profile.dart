import 'package:flutter/foundation.dart';
import 'package:primal_core/primal_core.dart';

/// Player profile data managing persistent coins, levels, stars, codex discoveries, and streak.
/// Pure Dart/Flutter zero-dependency implementation.
class PlayerProfile extends ChangeNotifier {
  static PlayerProfile? _instance;
  static PlayerProfile get current => _instance ??= PlayerProfile();

  int coins;
  int lives;
  int unlockedStage;
  final Map<int, int> stageStars; // stage -> stars (1, 2, or 3)
  int winStreak;
  int hammers;
  final Set<int> discoveredCodexValues;
  final Set<int> claimedCodexRewards;

  PlayerProfile({
    this.coins = 150,
    this.lives = 5,
    this.unlockedStage = 1,
    Map<int, int>? stageStars,
    this.winStreak = 0,
    this.hammers = 3,
    Set<int>? discoveredCodexValues,
    Set<int>? claimedCodexRewards,
  })  : stageStars = stageStars ?? {},
        discoveredCodexValues = discoveredCodexValues ?? {2, 3, 5, 7, 6, 10},
        claimedCodexRewards = claimedCodexRewards ?? {} {
    _instance = this;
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

    return PlayerProfile(
      coins: data['coins'] as int? ?? 150,
      lives: data['lives'] as int? ?? 5,
      unlockedStage: data['unlockedStage'] as int? ?? 1,
      stageStars: stars,
      winStreak: data['winStreak'] as int? ?? 0,
      hammers: data['hammers'] as int? ?? 3,
      discoveredCodexValues: discovered,
      claimedCodexRewards: claimed,
    );
  }

  /// Save profile changes (in-memory and extensible)
  void save() {
    notifyListeners();
  }

  /// Records a stage victory, updates stars, unlocked stage, and win-streak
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
    save();
  }

  /// Records a loss or restart, resetting streak
  void recordLoss() {
    winStreak = 0;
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
