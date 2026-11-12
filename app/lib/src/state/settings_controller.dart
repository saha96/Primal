import 'package:flutter/material.dart';

/// Manages persistent user preferences and accessibility settings.
class SettingsController extends ChangeNotifier {
  bool _mathMode = false;
  bool _colorblindMode = false;
  bool _reducedMotion = false;
  bool _soundEnabled = true;
  bool _hapticsEnabled = true;
  Locale _locale = const Locale('en');

  bool get mathMode => _mathMode;
  bool get colorblindMode => _colorblindMode;
  bool get reducedMotion => _reducedMotion;
  bool get soundEnabled => _soundEnabled;
  bool get hapticsEnabled => _hapticsEnabled;
  Locale get locale => _locale;

  void toggleMathMode() {
    _mathMode = !_mathMode;
    notifyListeners();
  }

  void toggleColorblindMode() {
    _colorblindMode = !_colorblindMode;
    notifyListeners();
  }

  void toggleReducedMotion() {
    _reducedMotion = !_reducedMotion;
    notifyListeners();
  }

  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    notifyListeners();
  }

  void toggleHaptics() {
    _hapticsEnabled = !_hapticsEnabled;
    notifyListeners();
  }

  void setLocale(Locale locale) {
    _locale = locale;
    notifyListeners();
  }

  void toggleLocale() {
    _locale =
        _locale.languageCode == 'en' ? const Locale('fa') : const Locale('en');
    notifyListeners();
  }
}
