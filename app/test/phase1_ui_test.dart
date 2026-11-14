import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:primal_app/src/ui/components/bottom_action_bar.dart';
import 'package:primal_app/src/ui/components/next_shots_panel.dart';
import 'package:primal_app/src/ui/components/saga_map_dialog.dart';
import 'package:primal_app/src/ui/components/second_chance_dialog.dart';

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

    testWidgets('SagaMapDialog renders 2D journey path and header stats',
        (tester) async {
      int? selectedStage;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SagaMapDialog(
              currentStage: 3,
              maxUnlockedStage: 5,
              totalStars: 42,
              coins: 300,
              lives: 5,
              onSelectStage: (s) => selectedStage = s,
              onClaimStarChest: () {},
            ),
          ),
        ),
      );

      expect(find.text('42'), findsOneWidget); // Stars
      expect(find.text('300'), findsOneWidget); // Coins
      expect(find.text('5'), findsWidgets); // Lives + Level 5 node

      await tester.tap(find.text('1').first);
      await tester.pumpAndSettle();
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
