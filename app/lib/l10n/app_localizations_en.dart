// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Primal: Factor Chain';

  @override
  String get modeLevels => 'Levels';

  @override
  String get modeDaily => 'Daily';

  @override
  String get modeEndless => 'Endless';

  @override
  String stageLabel(int stage) {
    return 'STAGE $stage';
  }

  @override
  String dailyTitle(String date) {
    return 'DAILY UTC $date';
  }

  @override
  String get endlessTitle => 'ENDLESS PRESSURE';

  @override
  String get scoreLabel => 'SCORE';

  @override
  String get shotsLabel => 'SHOTS';

  @override
  String get chainLabel => 'CHAIN';

  @override
  String get overdriveActive => '⚡ OVERDRIVE (TIMER FROZEN)';

  @override
  String rowPressureCountdown(int shots) {
    return 'Row incoming in $shots shots';
  }

  @override
  String get armedShot => 'ARMED SHOT';

  @override
  String get nextQueue => 'NEXT QUEUE';

  @override
  String get stageCleared => 'STAGE CLEARED';

  @override
  String get dailyCleared => 'DAILY CLEARED';

  @override
  String get boardResolved => 'Board completely resolved!';

  @override
  String get budgetExhausted => 'BUDGET EXHAUSTED';

  @override
  String get endlessGameOver => 'PRESSURE OVERWHELM';

  @override
  String get endlessDefeatDesc =>
      'A tile crossed the deadline. Aim for higher domino cascades to freeze the timer!';

  @override
  String get tryAgain => 'TRY AGAIN';

  @override
  String get replay => 'REPLAY';

  @override
  String get nextStage => 'NEXT STAGE';

  @override
  String get shareResult => 'SHARE REPLAY';

  @override
  String get copiedToClipboard => 'Share text copied to clipboard!';

  @override
  String get settingsTitle => 'SETTINGS & ACCESSIBILITY';

  @override
  String get settingsDesc =>
      'Customize presentation, sensory feedback, and language.';

  @override
  String get mathMode => 'Math Mode';

  @override
  String get mathModeDesc => 'Overlay exact integer values over factor rings';

  @override
  String get colorblindMode => 'Colorblind Mode';

  @override
  String get colorblindModeDesc => 'Show distinct geometric glyphs per prime';

  @override
  String get reducedMotion => 'Reduced Motion';

  @override
  String get reducedMotionDesc =>
      'Skip cascade pacing and animations for fast play';

  @override
  String get soundEffects => 'Sound Effects';

  @override
  String get soundEffectsDesc => 'Acoustic tone feedback on shots and pops';

  @override
  String get hapticFeedback => 'Haptic Feedback';

  @override
  String get hapticFeedbackDesc => 'Tactile vibrations for chain reactions';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageDesc =>
      'Switch interface language between English and Persian';

  @override
  String get onboarding1 =>
      'Tap the matching color to ignite the domino reaction!';

  @override
  String get onboarding2 => 'Domino chain: 1 shot clears 4 waves!';

  @override
  String get onboarding3 => 'Pick the strategic tile for a longer chain.';

  @override
  String get onboarding4 => 'Plan your sequence using the queue preview.';

  @override
  String get onboarding5 => 'Multi-hit tiles: divide factors one by one.';

  @override
  String get stayTunedTitle => 'Stay tuned for new stages in upcoming updates!';

  @override
  String get stayTunedDesc =>
      'You have conquered all 150 cosmic stages!\nNext realms and challenges beyond infinity are coming soon.';

  @override
  String get sagaMapTitle => 'Journey to Infinite Primes';

  @override
  String get sagaMapSubtitle => 'SAGA MAP · 150 STAGES';

  @override
  String vaultMilestone(int stage) {
    return 'Stage $stage Vault Milestone';
  }

  @override
  String get homeLabel => 'Home';
}
