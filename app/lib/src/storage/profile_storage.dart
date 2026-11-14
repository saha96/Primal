import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'player_profile.dart';

/// Lightweight async mutex to serialize file I/O operations and prevent race conditions.
class _AsyncLock {
  Future<void>? _lastOp;

  Future<T> synchronized<T>(Future<T> Function() computation) async {
    final previous = _lastOp;
    final completer = Completer<void>();
    _lastOp = completer.future;

    if (previous != null) {
      try {
        await previous;
      } catch (_) {}
    }

    try {
      return await computation();
    } finally {
      completer.complete();
    }
  }
}

/// Persistent local storage engine for PlayerProfile and Settings.
///
/// Saves game data to disk in the sandboxed app storage directory:
/// - On Android: `/data/user/0/io.github.primalgame.factorchain/files/`
///   (with automatic migration from legacy `/data/user/0/com.saha96.primal/files/`)
/// - On Windows: `%APPDATA%/PrimalGame/`
/// - On Linux/macOS: `$HOME/.primal/`
///
/// Persists all coins, unlocked stages, 3-star records, codex discoveries,
/// streak, and Season Pass progress across restarts until "Clear Data".
class ProfileStorage {
  static const String _fileName = 'primal_player_profile.json';
  static const String _settingsFileName = 'primal_settings.json';
  static File? _resolvedFile;
  static File? _resolvedSettingsFile;
  static final _AsyncLock _lock = _AsyncLock();

  static Future<Directory?> _getStorageDir() async {
    try {
      Directory dir;
      if (Platform.isAndroid) {
        final candidates = [
          Directory('/data/user/0/io.github.primalgame.factorchain/files'),
          Directory('/data/data/io.github.primalgame.factorchain/files'),
          Directory('/data/user/0/com.saha96.primal/files'),
          Directory('/data/data/com.saha96.primal/files'),
        ];
        dir = candidates.firstWhere(
          (d) => d.existsSync(),
          orElse: () => candidates.first,
        );
        if (!dir.existsSync()) {
          dir.createSync(recursive: true);
        }
      } else if (Platform.isWindows) {
        final appData = Platform.environment['APPDATA'] ?? '.';
        dir = Directory('$appData/PrimalGame');
        if (!dir.existsSync()) {
          dir.createSync(recursive: true);
        }
      } else {
        final home = Platform.environment['HOME'] ?? '.';
        dir = Directory('$home/.primal');
        if (!dir.existsSync()) {
          dir.createSync(recursive: true);
        }
      }
      return dir;
    } catch (_) {
      return null;
    }
  }

  static Future<File?> _getFile() async {
    if (_resolvedFile != null) return _resolvedFile;
    final dir = await _getStorageDir();
    if (dir == null) return null;
    _resolvedFile = File('${dir.path}/$_fileName');
    return _resolvedFile;
  }

  static Future<File?> _getSettingsFile() async {
    if (_resolvedSettingsFile != null) return _resolvedSettingsFile;
    final dir = await _getStorageDir();
    if (dir == null) return null;
    _resolvedSettingsFile = File('${dir.path}/$_settingsFileName');
    return _resolvedSettingsFile;
  }

  /// Loads player profile from disk into [PlayerProfile.current]
  static Future<PlayerProfile> load() async {
    try {
      final file = await _getFile();
      if (file != null && await file.exists()) {
        final content = await file.readAsString();
        if (content.isNotEmpty) {
          final data = jsonDecode(content) as Map<String, dynamic>;
          final profile = PlayerProfile.fromJson(data);
          PlayerProfile.setInstance(profile);
          return profile;
        }
      }
    } catch (e) {
      debugPrint('ProfileStorage load error: $e');
    }
    return PlayerProfile.current;
  }

  /// Writes [PlayerProfile] to disk atomically using a temporary file + rename.
  static Future<void> save(PlayerProfile profile) async {
    return _lock.synchronized(() async {
      try {
        final file = await _getFile();
        if (file == null) return;

        final jsonStr = jsonEncode(profile.toJson());
        final tempFile = File('${file.path}.tmp');
        await tempFile.writeAsString(jsonStr, flush: true);
        if (await tempFile.exists()) {
          if (await file.exists()) {
            await file.delete();
          }
          await tempFile.rename(file.path);
        }
      } catch (e) {
        debugPrint('ProfileStorage save error: $e');
      }
    });
  }

  /// Loads persisted settings from disk
  static Future<Map<String, dynamic>?> loadSettings() async {
    try {
      final file = await _getSettingsFile();
      if (file != null && await file.exists()) {
        final content = await file.readAsString();
        if (content.isNotEmpty) {
          return jsonDecode(content) as Map<String, dynamic>;
        }
      }
    } catch (e) {
      debugPrint('ProfileStorage loadSettings error: $e');
    }
    return null;
  }

  /// Saves settings to disk atomically
  static Future<void> saveSettings(Map<String, dynamic> data) async {
    return _lock.synchronized(() async {
      try {
        final file = await _getSettingsFile();
        if (file == null) return;

        final jsonStr = jsonEncode(data);
        final tempFile = File('${file.path}.tmp');
        await tempFile.writeAsString(jsonStr, flush: true);
        if (await tempFile.exists()) {
          if (await file.exists()) {
            await file.delete();
          }
          await tempFile.rename(file.path);
        }
      } catch (e) {
        debugPrint('ProfileStorage saveSettings error: $e');
      }
    });
  }

  /// Clears all stored data
  static Future<void> clear() async {
    return _lock.synchronized(() async {
      try {
        final file = await _getFile();
        if (file != null && await file.exists()) {
          await file.delete();
        }
        final settingsFile = await _getSettingsFile();
        if (settingsFile != null && await settingsFile.exists()) {
          await settingsFile.delete();
        }
      } catch (e) {
        debugPrint('ProfileStorage clear error: $e');
      }
    });
  }
}
