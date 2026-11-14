import 'package:flutter/foundation.dart';
import 'package:primal_core/primal_core.dart';

/// Lightweight, offline-first telemetry service tracking game funnels and KPIs
/// without requesting android.permission.INTERNET or leaking user data.
abstract class TelemetryService {
  void logLevelStart(int stage, GameMode mode);
  void logLevelComplete({
    required int stage,
    required int score,
    required int shotsUsed,
    required int maxChain,
  });
  void logLevelFail({
    required int stage,
    required String reason,
    required int movesRemaining,
  });
  void logMisfire(int x, int y, int attemptedPrime);
  void logBoosterUsed(String boosterName);
  void logSecondChanceAccepted(String method);
}

class LocalTelemetryService implements TelemetryService {
  const LocalTelemetryService();

  @override
  void logLevelStart(int stage, GameMode mode) {
    if (kDebugMode) {
      debugPrint('[Telemetry] level_start: stage=$stage, mode=$mode');
    }
  }

  @override
  void logLevelComplete({
    required int stage,
    required int score,
    required int shotsUsed,
    required int maxChain,
  }) {
    if (kDebugMode) {
      debugPrint(
        '[Telemetry] level_complete: stage=$stage, score=$score, '
        'shotsUsed=$shotsUsed, maxChain=$maxChain',
      );
    }
  }

  @override
  void logLevelFail({
    required int stage,
    required String reason,
    required int movesRemaining,
  }) {
    if (kDebugMode) {
      debugPrint(
        '[Telemetry] level_fail: stage=$stage, reason=$reason, '
        'movesRemaining=$movesRemaining',
      );
    }
  }

  @override
  void logMisfire(int x, int y, int attemptedPrime) {
    if (kDebugMode) {
      debugPrint('[Telemetry] misfire at ($x, $y) with prime=$attemptedPrime');
    }
  }

  @override
  void logBoosterUsed(String boosterName) {
    if (kDebugMode) {
      debugPrint('[Telemetry] booster_used: $boosterName');
    }
  }

  @override
  void logSecondChanceAccepted(String method) {
    if (kDebugMode) {
      debugPrint('[Telemetry] second_chance_accepted: method=$method');
    }
  }
}
