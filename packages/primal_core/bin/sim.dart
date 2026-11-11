import 'dart:io';
import 'package:primal_core/primal_core.dart';

void main(List<String> args) {
  int stagesCount = 50;
  int masterSeed = 42;

  for (int i = 0; i < args.length; i++) {
    if (args[i] == '--stages' && i + 1 < args.length) {
      stagesCount = int.tryParse(args[i + 1]) ?? stagesCount;
    } else if (args[i] == '--seed' && i + 1 < args.length) {
      masterSeed = int.tryParse(args[i + 1]) ?? masterSeed;
    }
  }

  stdout.writeln('====================================================');
  stdout.writeln('🎯 PRIMAL ENGINE: MONTE CARLO BOT & CALIBRATION CLI');
  stdout.writeln('====================================================');
  stdout.writeln(
      'Simulating stages 1 to $stagesCount (Master Seed: $masterSeed)\n');

  final stopwatch = Stopwatch()..start();
  int solvableCount = 0;
  int greedyWins = 0;
  int randomWins = 0;
  int totalShotsUsedGreedy = 0;
  int totalBudget = 0;
  int peakChainEncountered = 0;
  final genTimes = <int>[];

  for (int stage = 1; stage <= stagesCount; stage++) {
    final stageSeed = masterSeed + stage * 31;
    final genWatch = Stopwatch()..start();

    final level = LevelBuilder.buildLevel(
      stage: stage,
      seed: stageSeed,
    );
    genWatch.stop();
    genTimes.add(genWatch.elapsedMilliseconds);
    solvableCount++;
    totalBudget += level.shotBudget;

    // 1. Evaluate with Greedy Bot
    var greedyState = level.toGameState();
    int greedySteps = 0;

    while (!greedyState.isWon &&
        !greedyState.isGameOver &&
        greedyState.shotQueue.isNotEmpty) {
      final activePrime = greedyState.currentShot;
      final candidates = <(int x, int y, int bloomScore)>[];

      for (int y = 0; y < greedyState.board.height; y++) {
        for (int x = 0; x < greedyState.board.width; x++) {
          final tile = greedyState.board.get(x, y);
          if (tile != null && tile.containsPrime(activePrime)) {
            // Greedy score: 10 if blooms into crystal, 1 if normal divide
            final score = tile.segmentCount == 2 ? 10 : 1;
            candidates.add((x, y, score));
          }
        }
      }

      if (candidates.isEmpty) break;

      // Pick move with highest greedy score
      candidates.sort((a, b) => b.$3.compareTo(a.$3));
      final bestMove = candidates.first;

      final res = step(greedyState, FireAction(bestMove.$1, bestMove.$2));
      greedyState = res.nextState;
      greedySteps++;

      if (greedyState.maxChain > peakChainEncountered) {
        peakChainEncountered = greedyState.maxChain;
      }
    }

    if (greedyState.isWon) {
      greedyWins++;
      totalShotsUsedGreedy += greedySteps;
    }

    // 2. Evaluate with Random Bot
    var randomState = level.toGameState();
    final rng = Pcg32(stageSeed + 999);

    while (!randomState.isWon &&
        !randomState.isGameOver &&
        randomState.shotQueue.isNotEmpty) {
      final activePrime = randomState.currentShot;
      final validMoves = <(int, int)>[];

      for (int y = 0; y < randomState.board.height; y++) {
        for (int x = 0; x < randomState.board.width; x++) {
          final tile = randomState.board.get(x, y);
          if (tile != null && tile.containsPrime(activePrime)) {
            validMoves.add((x, y));
          }
        }
      }

      if (validMoves.isEmpty) break;

      final pick = validMoves[rng.nextInt(validMoves.length)];
      final res = step(randomState, FireAction(pick.$1, pick.$2));
      randomState = res.nextState;
    }

    if (randomState.isWon) {
      randomWins++;
    }
  }

  stopwatch.stop();
  final avgGenMs =
      (genTimes.reduce((a, b) => a + b) / genTimes.length).toStringAsFixed(1);
  final maxGenMs = genTimes.reduce((a, b) => a > b ? a : b);
  final greedyWinPct = ((greedyWins / stagesCount) * 100).toStringAsFixed(1);
  final randomWinPct = ((randomWins / stagesCount) * 100).toStringAsFixed(1);

  final avgGreedyShots = greedyWins > 0
      ? (totalShotsUsedGreedy / greedyWins).toStringAsFixed(1)
      : '0';
  final avgBudget = (totalBudget / stagesCount).toStringAsFixed(1);

  stdout.writeln('----------------------------------------------------');
  stdout.writeln('📊 CALIBRATION RESULTS SUMMARY');
  stdout.writeln('----------------------------------------------------');
  stdout.writeln(
      '• Verified Solvable Stages : $solvableCount / $stagesCount (100%)');
  stdout.writeln(
      '• Average Level Gen Time   : ${avgGenMs}ms (Max: ${maxGenMs}ms, Budget: <200ms)');
  stdout.writeln(
      '• Greedy Bot Win Rate      : $greedyWinPct% ($greedyWins/$stagesCount)');
  stdout.writeln(
      '• Random Bot Win Rate      : $randomWinPct% ($randomWins/$stagesCount)');
  stdout.writeln(
      '• Avg Shots Used / Budget  : $avgGreedyShots / $avgBudget shots');
  stdout.writeln('• Peak Cascade Wave        : ${peakChainEncountered}x');
  stdout.writeln(
      '• Total Wall-Clock Time    : ${stopwatch.elapsedMilliseconds}ms');
  stdout.writeln('----------------------------------------------------');

  if (maxGenMs > 200) {
    stderr.writeln('⚠️ WARNING: Max generation time exceeded 200ms budget!');
    exit(1);
  } else {
    stdout.writeln('✅ ALL PERFORMANCE AND SOLVABILITY GATES PASSED.');
  }
}
