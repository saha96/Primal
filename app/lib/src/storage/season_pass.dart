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
  final int skyRewardCoins;
  final int skyRewardHammers;
  final String?
      skyCosmeticTheme; // Theme key e.g. 'prism', 'obsidian', 'solar', 'astral'

  const SeasonPassTier({
    required this.tier,
    required this.requiredStardust,
    required this.freeRewardName,
    this.freeRewardCoins = 0,
    this.freeRewardHammers = 0,
    required this.skyRewardName,
    this.skyRewardCoins = 0,
    this.skyRewardHammers = 0,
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
    int freeCoins = 0;
    int freeHammers = 0;
    String skyName;
    int skyCoins = 0;
    int skyHammers = 0;
    String? theme;

    switch (tier) {
      case 1:
        freeName = '100 Coins';
        freeCoins = 100;
        skyName = '✦ Starlight Prism Theme';
        theme = 'prism';
        skyCoins = 200;
        break;
      case 2:
        freeName = '1 Sledgehammer';
        freeHammers = 1;
        skyName = '250 Coins';
        skyCoins = 250;
        break;
      case 5:
        freeName = '1 Wildcard Orb';
        freeCoins = 250;
        skyName = '500 Coins + 2 Hammers';
        skyCoins = 500;
        skyHammers = 2;
        break;
      case 10:
        freeName = '500 Coins';
        freeCoins = 500;
        skyName = '🌌 Obsidian Neon Theme';
        theme = 'obsidian';
        skyCoins = 500;
        break;
      case 20:
        freeName = '3 Sledgehammers';
        freeHammers = 3;
        skyName = '☀️ Solar Flare Theme';
        theme = 'solar';
        skyCoins = 750;
        break;
      case 30:
        freeName = '1,500 Coins & Celestial Badge';
        freeCoins = 1500;
        skyName = '✨ Astral Singularity Theme';
        theme = 'astral';
        skyCoins = 3000;
        break;
      default:
        freeCoins = 50 + (tier * 15);
        freeName = '$freeCoins Coins';
        skyCoins = freeCoins * 2;
        skyName = '$skyCoins Coins';
        break;
    }

    return SeasonPassTier(
      tier: tier,
      requiredStardust: stardust,
      freeRewardName: freeName,
      freeRewardCoins: freeCoins,
      freeRewardHammers: freeHammers,
      skyRewardName: skyName,
      skyRewardCoins: skyCoins,
      skyRewardHammers: skyHammers,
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
