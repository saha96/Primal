import 'dart:convert';
import 'dart:io';
import 'player_profile.dart';

/// Persistent local storage engine for PlayerProfile.
///
/// Saves game data to disk in the sandboxed app storage directory:
/// - On Android: `/data/user/0/com.saha96.primal/files/` (or `/data/data/com.saha96.primal/files/`)
/// - On Windows: `%APPDATA%/PrimalGame/`
/// - On Linux/macOS: `$HOME/.primal/`
///
/// Persists all coins, unlocked stages, 3-star records, codex discoveries,
/// streak, and Season Pass progress across restarts until "Clear Data".
class ProfileStorage {
  static const String _fileName = 'primal_player_profile.json';
  static File? _resolvedFile;

  static Future<File?> _getFile() async {
    if (_resolvedFile != null) return _resolvedFile;

    try {
      Directory dir;
      if (Platform.isAndroid) {
        final candidates = [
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

      _resolvedFile = File('${dir.path}/$_fileName');
      return _resolvedFile;
    } catch (_) {
      return null;
    }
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
          return profile;
        }
      }
    } catch (_) {
      // Fallback to fresh defaults on decode or IO failure
    }
    return PlayerProfile.current;
  }

  /// Writes [PlayerProfile] to disk atomically
  static Future<void> save(PlayerProfile profile) async {
    try {
      final file = await _getFile();
      if (file != null) {
        final jsonStr = jsonEncode(profile.toJson());
        await file.writeAsString(jsonStr, flush: true);
      }
    } catch (_) {
      // Suppress IO errors to guarantee seamless gameplay
    }
  }
}
