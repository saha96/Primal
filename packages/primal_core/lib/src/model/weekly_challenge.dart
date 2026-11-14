import 'package:meta/meta.dart';
import '../prng/splitmix64.dart';

/// Themed gameplay modifiers active during Weekly Mutation Challenges.
enum WeeklyMutation {
  /// Prime 7 spawns at 3x frequency; 7-pops clear their entire row.
  prime7Rush,

  /// Every burst hits adjacent neighbors with double factor reduction.
  echoChamber,

  /// 30% of spawned composite tiles have Ice Shields; breaking them grants 3x score.
  glacialFrost,

  /// Fever meter charges at double speed (0.30 per wave) and grants 8 moves.
  overdriveFrenzy,
}

extension WeeklyMutationExt on WeeklyMutation {
  String get title {
    switch (this) {
      case WeeklyMutation.prime7Rush:
        return 'Prime 7 Rush';
      case WeeklyMutation.echoChamber:
        return 'Echo Chamber';
      case WeeklyMutation.glacialFrost:
        return 'Glacial Frost';
      case WeeklyMutation.overdriveFrenzy:
        return 'Overdrive Frenzy';
    }
  }

  String get badge {
    switch (this) {
      case WeeklyMutation.prime7Rush:
        return '⚡ 7-RUSH';
      case WeeklyMutation.echoChamber:
        return '🔊 ECHO';
      case WeeklyMutation.glacialFrost:
        return '❄ FROST';
      case WeeklyMutation.overdriveFrenzy:
        return '🔥 FRENZY';
    }
  }

  String get description {
    switch (this) {
      case WeeklyMutation.prime7Rush:
        return 'Prime 7 appears with 3x frequency, and 7-bursts vaporize their entire horizontal row!';
      case WeeklyMutation.echoChamber:
        return 'Every exploding crystal deals double ripple damage, stripping up to 2 matching factors!';
      case WeeklyMutation.glacialFrost:
        return 'Frost shields encase 30% of composite tiles. Shatter the shields for 3x bonus score!';
      case WeeklyMutation.overdriveFrenzy:
        return 'Fever Overdrive charges at double rate and unleashes 8 hyper-speed scoring moves!';
    }
  }
}

/// Deterministic, calendar-anchored weekly mutation challenge.
@immutable
class WeeklyChallenge {
  final int year;
  final int weekNumber;
  final WeeklyMutation mutation;
  final int seed;

  const WeeklyChallenge({
    required this.year,
    required this.weekNumber,
    required this.mutation,
    required this.seed,
  });

  /// Identifier string for leaderboard tracking (e.g., "2026-W46")
  String get weekId => '$year-W${weekNumber.toString().padLeft(2, '0')}';

  /// Derives the weekly challenge deterministically from an ISO-8601 calendar date.
  factory WeeklyChallenge.forDate(DateTime date) {
    final utc = date.toUtc();
    final week = _isoWeekNumber(utc);
    final year = utc.year;

    final mutationIndex = week % WeeklyMutation.values.length;
    final mutation = WeeklyMutation.values[mutationIndex];

    // Seed derivation via SplitMix64
    final sm = SplitMix64(year * 1000 + week);
    final seed = sm.nextUint32() & 0x7FFFFFFF;

    return WeeklyChallenge(
      year: year,
      weekNumber: week,
      mutation: mutation,
      seed: seed,
    );
  }

  /// Calculates duration remaining until next Monday 00:00 UTC.
  Duration timeRemaining([DateTime? now]) {
    final current = (now ?? DateTime.now()).toUtc();
    final daysUntilNextMonday = ((DateTime.monday - current.weekday) % 7);
    final targetDays = daysUntilNextMonday == 0 ? 7 : daysUntilNextMonday;
    final nextMonday = DateTime.utc(
      current.year,
      current.month,
      current.day + targetDays,
    );
    return nextMonday.difference(current);
  }

  /// Calculates ISO-8601 week number (1 to 53)
  static int _isoWeekNumber(DateTime date) {
    final dayOfYear = int.parse(
          DateTime(date.year, date.month, date.day)
              .difference(DateTime(date.year, 1, 1))
              .inDays
              .toString(),
        ) +
        1;

    final wDay = date.weekday; // 1 (Mon) to 7 (Sun)
    final week = ((dayOfYear - wDay + 10) / 7).floor();
    if (week < 1) return 52;
    if (week > 52) {
      final dec31 = DateTime(date.year, 12, 31).weekday;
      if (dec31 < 4) return 1;
    }
    return week;
  }
}
