import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:primal_app/src/state/game_controller.dart';
import 'package:primal_app/src/storage/player_profile.dart';
import 'package:primal_app/src/theme/primal_theme.dart';
import 'package:primal_app/src/ui/components/bottom_action_bar.dart';
import 'package:primal_app/src/ui/components/cascade_replay_dialog.dart';
import 'package:primal_app/src/ui/components/codex_dialog.dart';
import 'package:primal_app/src/ui/components/top_chrome_bar.dart';
import 'package:primal_app/src/ui/screens/primal_game_screen.dart';
import 'package:primal_core/primal_core.dart';

void main() {
  group('Phase 2 UI & Component Tests', () {
    testWidgets(
        'CodexDialog renders discovered entries and allows claiming rewards',
        (tester) async {
      final profile = PlayerProfile(
        coins: 100,
        discoveredCodexValues: {2, 3, 12}, // 12 is discovered!
        claimedCodexRewards: {},
      );

      bool closed = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: PrimalTheme.darkTheme,
          home: Scaffold(
            body: CodexDialog(
              profile: profile,
              onClose: () => closed = true,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('THE PRIME CODEX'), findsOneWidget);
      expect(find.text('The Origin Core'), findsOneWidget); // Value 2
      expect(find.text('2'), findsWidgets);

      // Claim reward button for 2 (+25)
      final claimButton = find.text('Claim +25').first;
      expect(claimButton, findsOneWidget);

      await tester.tap(claimButton);
      await tester.pumpAndSettle();

      // Claimed badge should now appear
      expect(find.text('Claimed'), findsOneWidget);
      expect(profile.coins, equals(125)); // 100 + 25

      // Close button
      await tester.tap(find.text('Close Codex'));
      expect(closed, isTrue);
    });

    testWidgets(
        'CascadeReplayDialog renders domino skyline and invokes callbacks',
        (tester) async {
      bool continued = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: PrimalTheme.darkTheme,
          home: Scaffold(
            body: CascadeReplayDialog(
              peakWave: 4,
              totalScore: 480,
              waveDepths: const [1, 2, 4, 3],
              onContinue: () => continued = true,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('4-WAVE CASCADE!'), findsOneWidget);
      expect(find.text('+480 PTS'), findsOneWidget);
      expect(find.text('DOMINO CHAIN BREAKDOWN'), findsOneWidget);
      expect(find.text('Share'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      expect(continued, isTrue);
    });

    testWidgets('TopChromeBar renders win streak fire badge when winStreak > 0',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PrimalTheme.darkTheme,
          home: Scaffold(
            body: TopChromeBar(
              mode: GameMode.levels,
              stage: 8,
              score: 2500,
              shotsRemaining: 15,
              shotsUntilRow: 5,
              maxChain: 3,
              winStreak: 4,
              overdriveActive: false,
              canUndo: true,
              onModeChanged: (_) {},
              onUndo: () {},
              onSettings: () {},
              onRestart: () {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should display Level 8 and fire streak badge 4
      expect(find.text('Level 8'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.byIcon(Icons.local_fire_department), findsOneWidget);
    });

    testWidgets('BottomActionBar renders Codex button and fires callback',
        (tester) async {
      bool codexTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: PrimalTheme.darkTheme,
          home: Scaffold(
            body: BottomActionBar(
              score: 1200,
              hammerCount: 2,
              onHammer: () {},
              onUndo: () {},
              onHint: () {},
              onSettings: () {},
              onCodex: () => codexTapped = true,
              onContinue: () {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final codexBtn = find.byIcon(Icons.auto_stories_rounded);
      expect(codexBtn, findsOneWidget);

      await tester.tap(codexBtn);
      expect(codexTapped, isTrue);
    });

    testWidgets(
        'PrimalGameScreen displays Neon Fever Overdrive banner during fever mode',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = GameController(initialStage: 1);
      controller.triggerFever(durationMoves: 5);

      await tester.pumpWidget(
        MaterialApp(
          theme: PrimalTheme.darkTheme,
          home: PrimalGameScreen(controller: controller),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('NEON FEVER OVERDRIVE'), findsOneWidget);
    });
  });
}
