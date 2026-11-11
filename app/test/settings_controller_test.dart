import 'package:flutter_test/flutter_test.dart';
import 'package:primal_app/src/state/settings_controller.dart';

void main() {
  group('SettingsController Tests', () {
    test('Default values are correct', () {
      final settings = SettingsController();

      expect(settings.mathMode, isFalse);
      expect(settings.colorblindMode, isFalse);
      expect(settings.reducedMotion, isFalse);
      expect(settings.soundEnabled, isTrue);
      expect(settings.hapticsEnabled, isTrue);
    });

    test('Toggles update values and notify listeners', () {
      final settings = SettingsController();
      int notifyCount = 0;
      settings.addListener(() => notifyCount++);

      settings.toggleMathMode();
      expect(settings.mathMode, isTrue);
      expect(notifyCount, equals(1));

      settings.toggleColorblindMode();
      expect(settings.colorblindMode, isTrue);
      expect(notifyCount, equals(2));

      settings.toggleReducedMotion();
      expect(settings.reducedMotion, isTrue);
      expect(notifyCount, equals(3));

      settings.toggleSound();
      expect(settings.soundEnabled, isFalse);
      expect(notifyCount, equals(4));

      settings.toggleHaptics();
      expect(settings.hapticsEnabled, isFalse);
      expect(notifyCount, equals(5));
    });
  });
}
