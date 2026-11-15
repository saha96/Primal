import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:primal_app/src/state/settings_controller.dart';
import 'package:primal_app/src/storage/player_profile.dart';
import 'package:primal_app/src/ui/components/bottom_action_bar.dart';
import 'package:primal_app/src/ui/components/next_shots_panel.dart';
import 'package:primal_app/src/ui/components/second_chance_dialog.dart';
import 'package:primal_app/src/ui/screens/stage_select_screen.dart';

void main() {
  group('Phase 1 UI & Component Tests', () {
    testWidgets('SecondChanceDialog renders offers and invokes callbacks',
        (tester) async {
      bool adClicked = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SecondChanceDialog(
              playerCoins: 150,
              onWatchAd: () => adClicked = true,
              onUseCoins: () {},
              onGiveUp: () {},
            ),
          ),
        ),
      );

      expect(find.text('Out of Moves!'), findsOneWidget);
      expect(find.text('+5 Moves (Free Revive)'), findsOneWidget);
      expect(find.text('+5 Moves (100 Coins)'), findsOneWidget);

      await tester.tap(find.text('+5 Moves (Free Revive)'));
      await tester.pumpAndSettle();
      expect(adClicked, isTrue);
    });

    testWidgets(
        'StageSelectScreen renders journey path, header stats, and launches stage',
        (tester) async {
      int? selectedStage;
      final profile = PlayerProfile(
        unlockedStage: 1,
        stageStars: {1: 3},
      );
      final settings = SettingsController();

      await tester.pumpWidget(
        MaterialApp(
          home: StageSelectScreen(
            settings: settings,
            profile: profile,
            onLaunchStage: (s) => selectedStage = s,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Journey to Infinite Primes'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);

      await tester.tap(find.text('1').first);
      await tester.pump();
      expect(selectedStage, 1);
    });

    testWidgets('NextShotsPanel renders HOLD pocket and triggers swap callback',
        (tester) async {
      bool holdTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NextShotsPanel(
              shotQueue: const [0, 1, 2],
              heldPrime: null,
              onHoldTap: () => holdTapped = true,
              isVertical: true,
            ),
          ),
        ),
      );

      expect(find.text('Next Shots'), findsOneWidget);
      expect(find.text('HOLD'), findsOneWidget);

      await tester.tap(find.text('HOLD'));
      await tester.pumpAndSettle();
      expect(holdTapped, isTrue);
    });

    testWidgets('BottomActionBar renders Hammer button and reacts to arming',
        (tester) async {
      bool hammerTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BottomActionBar(
              score: 1250,
              undoCount: 1,
              canUndo: true,
              hintCount: 3,
              hammerCount: 2,
              isHammerArmed: false,
              onHammer: () => hammerTapped = true,
              onUndo: () {},
              onHint: () {},
              onSettings: () {},
              onContinue: () {},
            ),
          ),
        ),
      );

      expect(find.text('Hammer'), findsOneWidget);
      expect(find.text('2'), findsOneWidget); // Hammer badge count

      await tester.tap(find.text('Hammer'));
      await tester.pumpAndSettle();
      expect(hammerTapped, isTrue);
    });
  });
}
