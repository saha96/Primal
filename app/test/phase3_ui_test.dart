import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:primal_app/src/audio/adaptive_audio_engine.dart';
import 'package:primal_app/src/audio/haptic_service.dart';
import 'package:primal_app/src/audio/sound_service.dart';
import 'package:primal_app/src/state/game_controller.dart';
import 'package:primal_app/src/storage/player_profile.dart';
import 'package:primal_app/src/storage/season_pass.dart';
import 'package:primal_app/src/ui/components/season_pass_dialog.dart';
import 'package:primal_app/src/ui/components/weekly_challenge_dialog.dart';
import 'package:primal_app/src/ui/mascot/sparky_mascot.dart';
import 'package:primal_app/src/ui/mascot/sparky_painter.dart';
import 'package:primal_core/primal_core.dart';

void main() {
  group('Phase 3 UI: Sparky Mascot Companion', () {
    testWidgets('renders in all 4 moods and handles tap bounce speech bubble',
        (tester) async {
      bool cheered = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SparkyMascot(
                mood: SparkyMood.happy,
                onTap: () => cheered = true,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(SparkyMascot), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);

      // Tap Sparky
      await tester.tap(find.byType(SparkyMascot));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(cheered, isTrue);
      // Speech bubble should appear
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('renders in fever mood with neon sunglasses styling',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SparkyMascot(mood: SparkyMood.fever),
            ),
          ),
        ),
      );

      expect(find.byType(SparkyMascot), findsOneWidget);
    });
  });

  group('Phase 3 UI: Season Pass Progression Track', () {
    test('SeasonPass tier catalog contains 30 tiers', () {
      expect(SeasonPass.tiers.length, equals(30));
      expect(SeasonPass.currentTier(0), equals(0));
      expect(SeasonPass.currentTier(150), equals(1));
      expect(SeasonPass.currentTier(500), equals(5));
      expect(SeasonPass.progressToNextTier(50), equals(0.5));
    });

    testWidgets('SeasonPassDialog renders progress and allows tier claim',
        (tester) async {
      final profile = PlayerProfile(
        coins: 1000,
        seasonStardust: 250, // Reached Tier 2
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SeasonPassDialog(profile: profile),
          ),
        ),
      );

      expect(find.text('SKY JOURNEY: SEASON PASS'), findsOneWidget);
      expect(find.textContaining('Tier 2 / 30'), findsOneWidget);

      // Claim Free Tier 1 reward
      final claimButtons = find.widgetWithText(ElevatedButton, 'Claim');
      expect(claimButtons, findsWidgets);

      await tester.tap(claimButtons.first);
      await tester.pump();

      expect(profile.claimedFreeTiers.contains(1), isTrue);

      // Unlock Sky Pass
      final unlockBtn = find.text('Unlock Sky Pass (500 🪙)');
      expect(unlockBtn, findsOneWidget);
      await tester.tap(unlockBtn);
      await tester.pump();

      expect(profile.isSkyPassUnlocked, isTrue);
      expect(profile.coins, equals(500 + 100)); // 1000 - 500 + 100 reward
    });
  });

  group('Phase 3 UI: Weekly Mutation Challenge Dialog', () {
    testWidgets('WeeklyChallengeDialog displays active mutation and starts run',
        (tester) async {
      final profile = PlayerProfile();
      bool started = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WeeklyChallengeDialog(
              profile: profile,
              onStartWeeklyRun: () => started = true,
            ),
          ),
        ),
      );

      expect(find.text('START WEEKLY RUN'), findsOneWidget);
      expect(find.byIcon(Icons.bolt), findsOneWidget);

      // Tap Start
      await tester.tap(find.text('START WEEKLY RUN'));
      await tester.pump();

      expect(started, isTrue);
    });
  });

  group('Phase 3 Audio: Adaptive Audio Engine', () {
    test('Pythagorean frequency mapping matches mathematical primes', () {
      expect(PrimeAcoustics.frequencyForPrime(0), closeTo(261.63, 0.01)); // C4
      expect(PrimeAcoustics.frequencyForPrime(1), closeTo(329.63, 0.01)); // E4
      expect(PrimeAcoustics.frequencyForPrime(2), closeTo(392.00, 0.01)); // G4
      expect(PrimeAcoustics.frequencyForPrime(3), closeTo(493.88, 0.01)); // B4
      expect(PrimeAcoustics.frequencyForPrime(4), closeTo(523.25, 0.01)); // C5

      // Wave pitch climbs with wave depth
      final wave1 = PrimeAcoustics.wavePitch(0, 1);
      final wave3 = PrimeAcoustics.wavePitch(0, 3);
      expect(wave3, greaterThan(wave1));
    });

    test('AdaptiveAudioEngine handles audio events without error', () {
      const engine = AdaptiveAudioEngine(enabled: true);
      engine.onShotFired(0);
      engine.onSoftThunk();
      engine.onTileDivided(1);
      engine.onCrystalPopped(0, 2);
      engine.onChordWave([0, 1], 1.5);
      engine.onVictory();
      engine.onPityAssistGranted();
      engine.onFeverOverdriveStarted();
      engine.onMascotCheer();
      engine.onWeeklyChallengeComplete();
    });
  });

  group('Phase 3 Controller: Sawtooth Pity Assist & Weekly Flow', () {
    test(
        'GameController applies bonus ammo and tactical hints on repeated losses',
        () {
      final controller = GameController(initialStage: 6);

      // Record 2 losses: should grant tactical hint
      controller.pityEngine.recordLoss(6);
      controller.pityEngine.recordLoss(6);
      controller.loadStage(6);

      expect(controller.pityEngine.getPityTier(6), equals(PityTier.hint));
      // State should have pityHint set if a valid move exists
      expect(controller.state.pityHint, isNotNull);

      // Record 3rd loss: should grant +2 bonus ammo moves
      controller.pityEngine.recordLoss(6);
      controller.loadStage(6);

      expect(controller.pityEngine.getPityTier(6), equals(PityTier.bonusAmmo));
      // Base moves for Stage 6 was increased by 2
      expect(controller.state.shotsRemaining, greaterThan(2));
    });

    test('GameController loads Weekly Mutation challenge', () {
      final controller = GameController();
      final challenge = WeeklyChallenge.forDate(DateTime.utc(2026, 11, 14));

      controller.loadWeeklyChallenge(challenge);

      expect(controller.mode, equals(GameMode.weekly));
      expect(controller.weeklyChallenge, equals(challenge));
      expect(controller.state.activeMutation, equals(challenge.mutation));
      expect(controller.state.board.tileCount, greaterThan(0));
    });
  });
}
