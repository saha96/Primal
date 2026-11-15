import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:primal_app/src/storage/player_profile.dart';
import 'package:primal_app/src/theme/primal_theme.dart';
import 'package:primal_app/src/ui/components/leaderboard_dialog.dart';

void main() {
  group('LeaderboardDialog Widget Tests', () {
    testWidgets(
        'renders Top 10 and pinned player standing card when outside Top 10',
        (tester) async {
      final profile = PlayerProfile(
        unlockedStage: 15,
        stageStars: {1: 3, 2: 3, 3: 3},
        continuumHighScore: 12000,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PrimalTheme.darkTheme,
          home: Scaffold(
            body: LeaderboardDialog(profile: profile),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Header and community solver stats
      expect(find.text('Leaderboard'), findsOneWidget);
      expect(find.text('84,250 Solvers'), findsOneWidget);

      // Top bots present
      expect(find.text('NovaPrime'), findsOneWidget);
      expect(find.text('Euler7'), findsOneWidget);

      // Since stage 15 is outside Top 10, the distinct pinned card is shown
      expect(find.text('YOUR GLOBAL STANDING'), findsOneWidget);
      expect(find.text('You'), findsOneWidget);
    });

    testWidgets('switching to Continuum tab updates stats and score metrics',
        (tester) async {
      final profile = PlayerProfile(
        unlockedStage: 20,
        stageStars: {},
        continuumHighScore: 35000,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PrimalTheme.darkTheme,
          home: Scaffold(
            body: LeaderboardDialog(profile: profile),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap Continuum tab
      await tester.tap(find.text('♾️ Continuum'));
      await tester.pumpAndSettle();

      // Continuum metrics should appear
      expect(find.text('198,450 pts'), findsOneWidget);
      expect(find.text('Continuum Overlord'), findsOneWidget);
      expect(find.text('35,000 pts'), findsOneWidget);
    });

    testWidgets(
        'when player qualifies for Top 10, player appears directly in list',
        (tester) async {
      // Stage 120 qualifies for Top 3 in Stages mode!
      final profile = PlayerProfile(
        unlockedStage: 120,
        stageStars: {for (int i = 1; i < 120; i++) i: 3},
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PrimalTheme.darkTheme,
          home: Scaffold(
            body: LeaderboardDialog(profile: profile),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Player is in Top 10
      expect(find.text('YOU'), findsWidgets);
      // Pinned bottom section should not be shown
      expect(find.text('YOUR GLOBAL STANDING'), findsNothing);
    });
  });
}
