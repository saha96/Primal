import 'package:flutter/foundation.dart';

/// A single tier in the "Sky Journey" 30-day Season Pass progression track.
@immutable
class SeasonPassTier {
  final int tier; // 1 to 30
  final int requiredStardust; // Stardust threshold to unlock this tier
  final String freeRewardName;
  final int freeRewardCoins;
  final int freeRewardHammers;
  final String skyRewardName;
  final String?
      skyCosmeticTheme; // Theme key e.g. 'prism', 'obsidian', 'solar', 'astral'

  const SeasonPassTier({
    required this.tier,
    required this.requiredStardust,
    required this.freeRewardName,
    this.freeRewardCoins = 0,
    this.freeRewardHammers = 0,
    required this.skyRewardName,
    this.skyCosmeticTheme,
  });
}

/// Catalog of all 30 Tiers of the Sky Journey Season Pass.
class SeasonPass {
  static const int totalTiers = 30;
  static const int stardustPerTier = 100;

  static final List<SeasonPassTier> tiers = List.generate(totalTiers, (i) {
    final tier = i + 1;
    final stardust = tier * stardustPerTier;

    String freeName;
    int coins = 0;
    int hammers = 0;
    String skyName;
    String? theme;

    switch (tier) {
      case 1:
        freeName = '100 Coins';
        coins = 100;
        skyName = '✦ Starlight Prism Theme';
        theme = 'prism';
        break;
      case 2:
        freeName = '1 Sledgehammer';
        hammers = 1;
        skyName = '250 Coins';
        break;
      case 5:
        freeName = '1 Wildcard Orb';
        skyName = '500 Coins + 2 Hammers';
        hammers = 2;
        break;
      case 10:
        freeName = '500 Coins';
        coins = 500;
        skyName = '🌌 Obsidian Neon Theme';
        theme = 'obsidian';
        break;
      case 20:
        freeName = '3 Sledgehammers';
        hammers = 3;
        skyName = '☀️ Solar Flare Theme';
        theme = 'solar';
        break;
      case 30:
        freeName = '1,500 Coins & Celestial Badge';
        coins = 1500;
        skyName = '✨ Astral Singularity Theme';
        theme = 'astral';
        break;
      default:
        coins = 50 + (tier * 15);
        freeName = '$coins Coins';
        skyName = '${coins * 2} Coins';
        break;
    }

    return SeasonPassTier(
      tier: tier,
      requiredStardust: stardust,
      freeRewardName: freeName,
      freeRewardCoins: coins,
      freeRewardHammers: hammers,
      skyRewardName: skyName,
      skyCosmeticTheme: theme,
    );
  });

  /// Computes the active tier (0 to 30) achieved with [stardust]
  static int currentTier(int stardust) {
    final tier = stardust ~/ stardustPerTier;
    return tier.clamp(0, totalTiers);
  }

  /// Returns fractional progress (0.0 to 1.0) towards the next tier
  static double progressToNextTier(int stardust) {
    if (stardust >= totalTiers * stardustPerTier) return 1.0;
    final currentLevelStardust = stardust % stardustPerTier;
    return (currentLevelStardust / stardustPerTier).clamp(0.0, 1.0);
  }
}
