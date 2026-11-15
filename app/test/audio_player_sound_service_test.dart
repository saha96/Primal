import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:primal_app/src/audio/sound_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    const globalChannel = MethodChannel('xyz.luan/audioplayers.global');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(globalChannel, (call) async => 1);

    const playerChannel = MethodChannel('xyz.luan/audioplayers');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(playerChannel, (call) async => 1);
  });

  tearDownAll(() {
    const globalChannel = MethodChannel('xyz.luan/audioplayers.global');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(globalChannel, null);

    const playerChannel = MethodChannel('xyz.luan/audioplayers');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(playerChannel, null);
  });

  group('AudioPlayerSoundService Tests', () {
    test('Can instantiate and trigger sounds without throwing', () {
      final sound = AudioPlayerSoundService(enabled: true, poolSize: 2);
      expect(() => sound.onShotFired(0), returnsNormally);
      expect(() => sound.onTileDivided(1), returnsNormally);
      expect(() => sound.onCrystalPopped(0, 1), returnsNormally);
      expect(() => sound.onCrystalPopped(1, 2), returnsNormally);
      expect(() => sound.onCrystalPopped(2, 3), returnsNormally);
      expect(() => sound.onCrystalPopped(3, 1), returnsNormally);
      expect(() => sound.onCrystalPopped(4, 1), returnsNormally);
      expect(() => sound.onChordWave([0, 1, 2], 2.0), returnsNormally);
      expect(() => sound.onSoftThunk(), returnsNormally);
      expect(() => sound.onVictory(), returnsNormally);
      expect(() => sound.onGameOver(), returnsNormally);
      expect(() => sound.onFeverOverdriveStarted(), returnsNormally);
      expect(() => sound.onPityAssistGranted(), returnsNormally);
      expect(() => sound.onMascotCheer(), returnsNormally);
      expect(() => sound.onWeeklyChallengeComplete(), returnsNormally);
      expect(() => sound.onUiClick(), returnsNormally);
      expect(() => sound.dispose(), returnsNormally);
    });

    test('Respects disabled state', () {
      final sound = AudioPlayerSoundService(enabled: false, poolSize: 1);
      expect(sound.active, isFalse);
      expect(() => sound.onShotFired(0), returnsNormally);
      expect(() => sound.onVictory(), returnsNormally);
      sound.dispose();
    });

    test('Dynamic isEnabled callback controls playback state', () {
      bool dynamicSound = false;
      final sound =
          AudioPlayerSoundService(isEnabled: () => dynamicSound, poolSize: 1);
      expect(sound.active, isFalse);
      dynamicSound = true;
      expect(sound.active, isTrue);
      sound.dispose();
    });
  });
}
