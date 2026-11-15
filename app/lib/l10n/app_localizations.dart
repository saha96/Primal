import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fa')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Primal: Factor Chain'**
  String get appTitle;

  /// No description provided for @modeLevels.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get modeLevels;

  /// No description provided for @modeDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get modeDaily;

  /// No description provided for @modeEndless.
  ///
  /// In en, this message translates to:
  /// **'Endless'**
  String get modeEndless;

  /// No description provided for @stageLabel.
  ///
  /// In en, this message translates to:
  /// **'STAGE {stage}'**
  String stageLabel(int stage);

  /// No description provided for @dailyTitle.
  ///
  /// In en, this message translates to:
  /// **'DAILY UTC {date}'**
  String dailyTitle(String date);

  /// No description provided for @endlessTitle.
  ///
  /// In en, this message translates to:
  /// **'ENDLESS PRESSURE'**
  String get endlessTitle;

  /// No description provided for @scoreLabel.
  ///
  /// In en, this message translates to:
  /// **'SCORE'**
  String get scoreLabel;

  /// No description provided for @shotsLabel.
  ///
  /// In en, this message translates to:
  /// **'SHOTS'**
  String get shotsLabel;

  /// No description provided for @chainLabel.
  ///
  /// In en, this message translates to:
  /// **'CHAIN'**
  String get chainLabel;

  /// No description provided for @overdriveActive.
  ///
  /// In en, this message translates to:
  /// **'⚡ OVERDRIVE (TIMER FROZEN)'**
  String get overdriveActive;

  /// No description provided for @rowPressureCountdown.
  ///
  /// In en, this message translates to:
  /// **'Row incoming in {shots} shots'**
  String rowPressureCountdown(int shots);

  /// No description provided for @armedShot.
  ///
  /// In en, this message translates to:
  /// **'ARMED SHOT'**
  String get armedShot;

  /// No description provided for @nextQueue.
  ///
  /// In en, this message translates to:
  /// **'NEXT QUEUE'**
  String get nextQueue;

  /// No description provided for @stageCleared.
  ///
  /// In en, this message translates to:
  /// **'STAGE CLEARED'**
  String get stageCleared;

  /// No description provided for @dailyCleared.
  ///
  /// In en, this message translates to:
  /// **'DAILY CLEARED'**
  String get dailyCleared;

  /// No description provided for @boardResolved.
  ///
  /// In en, this message translates to:
  /// **'Board completely resolved!'**
  String get boardResolved;

  /// No description provided for @budgetExhausted.
  ///
  /// In en, this message translates to:
  /// **'BUDGET EXHAUSTED'**
  String get budgetExhausted;

  /// No description provided for @endlessGameOver.
  ///
  /// In en, this message translates to:
  /// **'PRESSURE OVERWHELM'**
  String get endlessGameOver;

  /// No description provided for @endlessDefeatDesc.
  ///
  /// In en, this message translates to:
  /// **'A tile crossed the deadline. Aim for higher domino cascades to freeze the timer!'**
  String get endlessDefeatDesc;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'TRY AGAIN'**
  String get tryAgain;

  /// No description provided for @replay.
  ///
  /// In en, this message translates to:
  /// **'REPLAY'**
  String get replay;

  /// No description provided for @nextStage.
  ///
  /// In en, this message translates to:
  /// **'NEXT STAGE'**
  String get nextStage;

  /// No description provided for @shareResult.
  ///
  /// In en, this message translates to:
  /// **'SHARE REPLAY'**
  String get shareResult;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Share text copied to clipboard!'**
  String get copiedToClipboard;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'SETTINGS & ACCESSIBILITY'**
  String get settingsTitle;

  /// No description provided for @settingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Customize presentation, sensory feedback, and language.'**
  String get settingsDesc;

  /// No description provided for @mathMode.
  ///
  /// In en, this message translates to:
  /// **'Math Mode'**
  String get mathMode;

  /// No description provided for @mathModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Overlay exact integer values over factor rings'**
  String get mathModeDesc;

  /// No description provided for @colorblindMode.
  ///
  /// In en, this message translates to:
  /// **'Colorblind Mode'**
  String get colorblindMode;

  /// No description provided for @colorblindModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Show distinct geometric glyphs per prime'**
  String get colorblindModeDesc;

  /// No description provided for @reducedMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduced Motion'**
  String get reducedMotion;

  /// No description provided for @reducedMotionDesc.
  ///
  /// In en, this message translates to:
  /// **'Skip cascade pacing and animations for fast play'**
  String get reducedMotionDesc;

  /// No description provided for @soundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound Effects'**
  String get soundEffects;

  /// No description provided for @soundEffectsDesc.
  ///
  /// In en, this message translates to:
  /// **'Acoustic tone feedback on shots and pops'**
  String get soundEffectsDesc;

  /// No description provided for @hapticFeedback.
  ///
  /// In en, this message translates to:
  /// **'Haptic Feedback'**
  String get hapticFeedback;

  /// No description provided for @hapticFeedbackDesc.
  ///
  /// In en, this message translates to:
  /// **'Tactile vibrations for chain reactions'**
  String get hapticFeedbackDesc;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageDesc.
  ///
  /// In en, this message translates to:
  /// **'Switch interface language between English and Persian'**
  String get languageDesc;

  /// No description provided for @onboarding1.
  ///
  /// In en, this message translates to:
  /// **'Tap the matching color to ignite the domino reaction!'**
  String get onboarding1;

  /// No description provided for @onboarding2.
  ///
  /// In en, this message translates to:
  /// **'Domino chain: 1 shot clears 4 waves!'**
  String get onboarding2;

  /// No description provided for @onboarding3.
  ///
  /// In en, this message translates to:
  /// **'Pick the strategic tile for a longer chain.'**
  String get onboarding3;

  /// No description provided for @onboarding4.
  ///
  /// In en, this message translates to:
  /// **'Plan your sequence using the queue preview.'**
  String get onboarding4;

  /// No description provided for @onboarding5.
  ///
  /// In en, this message translates to:
  /// **'Multi-hit tiles: divide factors one by one.'**
  String get onboarding5;

  /// No description provided for @stayTunedTitle.
  ///
  /// In en, this message translates to:
  /// **'Stay tuned for new stages in upcoming updates!'**
  String get stayTunedTitle;

  /// No description provided for @stayTunedDesc.
  ///
  /// In en, this message translates to:
  /// **'You have conquered all 150 cosmic stages!\nNext realms and challenges beyond infinity are coming soon.'**
  String get stayTunedDesc;

  /// No description provided for @sagaMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Journey to Infinite Primes'**
  String get sagaMapTitle;

  /// No description provided for @sagaMapSubtitle.
  ///
  /// In en, this message translates to:
  /// **'SAGA MAP · 150 STAGES'**
  String get sagaMapSubtitle;

  /// No description provided for @vaultMilestone.
  ///
  /// In en, this message translates to:
  /// **'Stage {stage} Vault Milestone'**
  String vaultMilestone(int stage);

  /// No description provided for @homeLabel.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
