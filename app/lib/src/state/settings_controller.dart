import 'package:flutter/material.dart';
import '../storage/profile_storage.dart';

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

  Future<void> load() async {
    final data = await ProfileStorage.loadSettings();
    if (data != null) {
      _mathMode = data['mathMode'] as bool? ?? _mathMode;
      _colorblindMode = data['colorblindMode'] as bool? ?? _colorblindMode;
      _reducedMotion = data['reducedMotion'] as bool? ?? _reducedMotion;
      _soundEnabled = data['soundEnabled'] as bool? ?? _soundEnabled;
      _hapticsEnabled = data['hapticsEnabled'] as bool? ?? _hapticsEnabled;
      final lang = data['languageCode'] as String?;
      if (lang != null && (lang == 'en' || lang == 'fa')) {
        _locale = Locale(lang);
      }
      notifyListeners();
    }
  }

  void _save() {
    ProfileStorage.saveSettings({
      'mathMode': _mathMode,
      'colorblindMode': _colorblindMode,
      'reducedMotion': _reducedMotion,
      'soundEnabled': _soundEnabled,
      'hapticsEnabled': _hapticsEnabled,
      'languageCode': _locale.languageCode,
    });
  }

  void toggleMathMode() {
    _mathMode = !_mathMode;
    notifyListeners();
    _save();
  }

  void toggleColorblindMode() {
    _colorblindMode = !_colorblindMode;
    notifyListeners();
    _save();
  }

  void toggleReducedMotion() {
    _reducedMotion = !_reducedMotion;
    notifyListeners();
    _save();
  }

  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    notifyListeners();
    _save();
  }

  void toggleHaptics() {
    _hapticsEnabled = !_hapticsEnabled;
    notifyListeners();
    _save();
  }

  void setLocale(Locale locale) {
    _locale = locale;
    notifyListeners();
    _save();
  }

  void toggleLocale() {
    _locale =
        _locale.languageCode == 'en' ? const Locale('fa') : const Locale('en');
    notifyListeners();
    _save();
  }
}
