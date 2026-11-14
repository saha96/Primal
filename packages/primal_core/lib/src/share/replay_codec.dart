import 'dart:typed_data';
import '../model/action.dart';

/// Action type indicator for 2-bit packing in replay format v1
enum ReplayActionType { fire, hammer, hold, undo }

/// Replay representation holding the initial master seed, mode, rules version,
/// and ordered move sequence (including hold/swap and hammer actions).
class GameReplay {
  static const int currentVersion = 1;

  final int seed;
  final int modeIndex; // GameMode index
  final int rulesVersion;
  final List<GameAction> actions;

  int get version => currentVersion;
  List<GameAction> get moves => actions;

  const GameReplay({
    required this.seed,
    this.modeIndex = 0,
    this.rulesVersion = 1,
    List<GameAction>? actions,
    List<GameAction>? moves,
  }) : actions = actions ?? moves ?? const [];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameReplay &&
          seed == other.seed &&
          modeIndex == other.modeIndex &&
          rulesVersion == other.rulesVersion &&
          actions.length == other.actions.length &&
          _actionsEqual(actions, other.actions);

  @override
  int get hashCode =>
      Object.hash(seed, modeIndex, rulesVersion, Object.hashAll(actions));

  static bool _actionsEqual(List<GameAction> a, List<GameAction> b) {
    for (int i = 0; i < a.length; i++) {
      if (a[i].runtimeType != b[i].runtimeType) return false;
      if (a[i] is FireAction && b[i] is FireAction) {
        final fa = a[i] as FireAction;
        final fb = b[i] as FireAction;
        if (fa.x != fb.x || fa.y != fb.y) return false;
      } else if (a[i] is HammerAction && b[i] is HammerAction) {
        final ha = a[i] as HammerAction;
        final hb = b[i] as HammerAction;
        if (ha.x != hb.x || ha.y != hb.y) return false;
      } else if (a[i] is HoldAction && b[i] is HoldAction) {
        // HoldAction has no fields
      } else if (a[i] is UndoAction && b[i] is UndoAction) {
        // UndoAction has no fields
      } else {
        return false;
      }
    }
    return true;
  }
}

/// Compact Base32 Replay Codec for sharing and verifying game solutions offline.
///
/// Format v1:
///   [1 byte: format version]
///   [4 bytes: master seed, big-endian]
///   [1 byte: GameMode index]
///   [2 bytes: rules version]
///   [2 bytes: action count (big-endian)]
///   [N x 2 bytes per action: 2 bits type, 7 bits x, 7 bits y]
class ReplayCodec {
  static const String _alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
  static const int _maxBoardDim = 12;

  /// Encodes a replay into a hyphenated Base32 string
  static String encode(GameReplay replay) {
    if (replay.version != GameReplay.currentVersion) {
      throw FormatException(
        'Unsupported replay version: ${replay.version}, expected ${GameReplay.currentVersion}',
      );
    }
    if (replay.actions.length > 0xFFFF) {
      throw FormatException(
        'Replay too long: ${replay.actions.length} actions (max 65535)',
      );
    }

    final builder = BytesBuilder();

    // 1. Format version (1 byte)
    builder.addByte(GameReplay.currentVersion);

    // 2. Master Seed (4 bytes, big-endian)
    final seedBytes = ByteData(4)..setUint32(0, replay.seed & 0xFFFFFFFF);
    builder.add(seedBytes.buffer.asUint8List());

    // 3. Mode index (1 byte)
    builder.addByte(replay.modeIndex & 0xFF);

    // 4. Rules version (2 bytes, big-endian)
    builder.addByte((replay.rulesVersion >> 8) & 0xFF);
    builder.addByte(replay.rulesVersion & 0xFF);

    // 5. Action count (2 bytes, big-endian)
    final actionCount = replay.actions.length;
    builder.addByte((actionCount >> 8) & 0xFF);
    builder.addByte(actionCount & 0xFF);

    // 6. Packed actions (2 bytes each: 2 bits type, 7 bits x, 7 bits y)
    for (final action in replay.actions) {
      if (action is FireAction) {
        _validateCoord(action.x, action.y);
        _writeAction(builder, ReplayActionType.fire, action.x, action.y);
      } else if (action is HammerAction) {
        _validateCoord(action.x, action.y);
        _writeAction(builder, ReplayActionType.hammer, action.x, action.y);
      } else if (action is HoldAction) {
        _writeAction(builder, ReplayActionType.hold, 0, 0);
      } else if (action is UndoAction) {
        _writeAction(builder, ReplayActionType.undo, 0, 0);
      } else {
        throw FormatException('Unknown action type: ${action.runtimeType}');
      }
    }

    // 7. Convert bytes to Base32
    final bytes = builder.toBytes();
    final rawBase32 = _bytesToBase32(bytes);

    final formatted = StringBuffer();
    for (int i = 0; i < rawBase32.length; i++) {
      if (i > 0 && i % 4 == 0) {
        formatted.write('-');
      }
      formatted.write(rawBase32[i]);
    }

    return formatted.toString();
  }

  static void _validateCoord(int x, int y) {
    if (x < 0 || x >= _maxBoardDim || y < 0 || y >= _maxBoardDim) {
      throw FormatException('Invalid coordinate ($x, $y) in replay action');
    }
  }

  static void _writeAction(
    BytesBuilder builder,
    ReplayActionType type,
    int x,
    int y,
  ) {
    final packed = (type.index << 14) | ((x & 0x7F) << 7) | (y & 0x7F);
    builder.addByte((packed >> 8) & 0xFF);
    builder.addByte(packed & 0xFF);
  }

  /// Decodes a hyphenated Base32 string into a GameReplay
  static GameReplay decode(String encoded) {
    final cleaned =
        encoded.toUpperCase().replaceAll('-', '').replaceAll(' ', '');
    final bytes = _base32ToBytes(cleaned);

    if (bytes.length < 9) {
      throw const FormatException('Invalid replay data: too short');
    }

    final byteData = ByteData.sublistView(bytes);
    final version = byteData.getUint8(0);
    if (version != GameReplay.currentVersion) {
      throw FormatException(
        'Unsupported replay version: $version, expected ${GameReplay.currentVersion}',
      );
    }

    final seed = byteData.getUint32(1);
    final modeIndex = byteData.getUint8(5);
    final rulesVersion = byteData.getUint16(6);
    final actionCount = byteData.getUint16(8);

    int offset = 10;
    final actions = <GameAction>[];

    for (int i = 0; i < actionCount; i++) {
      if (offset + 2 > bytes.length) {
        throw const FormatException('Unexpected end of replay byte stream');
      }
      final firstByte = bytes[offset++];
      final secondByte = bytes[offset++];
      final packed = (firstByte << 8) | secondByte;

      final typeIndex = (packed >> 14) & 0x03;
      final x = (packed >> 7) & 0x7F;
      final y = packed & 0x7F;

      switch (ReplayActionType.values[typeIndex]) {
        case ReplayActionType.fire:
          actions.add(FireAction(x, y));
        case ReplayActionType.hammer:
          actions.add(HammerAction(x, y));
        case ReplayActionType.hold:
          actions.add(const HoldAction());
        case ReplayActionType.undo:
          actions.add(const UndoAction());
      }
    }

    return GameReplay(
      seed: seed,
      modeIndex: modeIndex,
      rulesVersion: rulesVersion,
      actions: List.unmodifiable(actions),
    );
  }

  static String _bytesToBase32(Uint8List bytes) {
    final buffer = StringBuffer();
    int current = 0;
    int bits = 0;

    for (final byte in bytes) {
      current = (current << 8) | byte;
      bits += 8;
      while (bits >= 5) {
        final index = (current >> (bits - 5)) & 0x1F;
        buffer.write(_alphabet[index]);
        bits -= 5;
      }
    }

    if (bits > 0) {
      final index = (current << (5 - bits)) & 0x1F;
      buffer.write(_alphabet[index]);
    }

    return buffer.toString();
  }

  static Uint8List _base32ToBytes(String base32) {
    final builder = BytesBuilder();
    int current = 0;
    int bits = 0;

    for (int i = 0; i < base32.length; i++) {
      final char = base32[i];
      final val = _alphabet.indexOf(char);
      if (val < 0) {
        throw FormatException('Invalid Base32 character: $char');
      }

      current = (current << 5) | val;
      bits += 5;

      if (bits >= 8) {
        final byte = (current >> (bits - 8)) & 0xFF;
        builder.addByte(byte);
        bits -= 8;
      }
    }

    return builder.toBytes();
  }
}
