import 'package:flutter/foundation.dart';

/// Manages persistent user preferences and accessibility settings.
class SettingsController extends ChangeNotifier {
  bool _mathMode = false;
  bool _colorblindMode = false;
  bool _reducedMotion = false;
  bool _soundEnabled = true;
  bool _hapticsEnabled = true;

  bool get mathMode => _mathMode;
  bool get colorblindMode => _colorblindMode;
  bool get reducedMotion => _reducedMotion;
  bool get soundEnabled => _soundEnabled;
  bool get hapticsEnabled => _hapticsEnabled;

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
}
