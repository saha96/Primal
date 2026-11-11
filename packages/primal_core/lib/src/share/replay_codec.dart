import 'dart:typed_data';
import '../model/action.dart';

/// Replay representation holding the initial master seed and ordered move sequence.
class GameReplay {
  final int seed;
  final List<FireAction> moves;

  const GameReplay({required this.seed, required this.moves});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameReplay &&
          seed == other.seed &&
          moves.length == other.moves.length &&
          _movesEqual(moves, other.moves);

  @override
  int get hashCode => Object.hash(seed, Object.hashAll(moves));

  static bool _movesEqual(List<FireAction> a, List<FireAction> b) {
    for (int i = 0; i < a.length; i++) {
      if (a[i].x != b[i].x || a[i].y != b[i].y) return false;
    }
    return true;
  }
}

/// Compact Base32 Replay Codec for sharing and verifying game solutions offline.
class ReplayCodec {
  static const String _alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

  /// Encodes a replay into a hyphenated Base32 string
  static String encode(GameReplay replay) {
    final builder = BytesBuilder();

    // 1. Master Seed (4 bytes, big-endian)
    final seedBytes = ByteData(4)..setUint32(0, replay.seed & 0xFFFFFFFF);
    builder.add(seedBytes.buffer.asUint8List());

    // 2. Move Count (1 byte)
    final moveCount = replay.moves.length;
    builder.addByte(moveCount & 0xFF);

    // 3. Packed 6-bit cell moves (y * 6 + x)
    int bitBuffer = 0;
    int bitCount = 0;

    for (final move in replay.moves) {
      final cellIndex = (move.y * 6 + move.x) & 0x3F;
      bitBuffer = (bitBuffer << 6) | cellIndex;
      bitCount += 6;

      while (bitCount >= 8) {
        final byte = (bitBuffer >> (bitCount - 8)) & 0xFF;
        builder.addByte(byte);
        bitCount -= 8;
      }
    }

    if (bitCount > 0) {
      final byte = (bitBuffer << (8 - bitCount)) & 0xFF;
      builder.addByte(byte);
    }

    // 4. Convert bytes to Base32
    final bytes = builder.toBytes();
    final rawBase32 = _bytesToBase32(bytes);

    // Format with hyphens every 4 characters (e.g. K7QM-2X9D-4F2A)
    final formatted = StringBuffer();
    for (int i = 0; i < rawBase32.length; i++) {
      if (i > 0 && i % 4 == 0) {
        formatted.write('-');
      }
      formatted.write(rawBase32[i]);
    }

    return formatted.toString();
  }

  /// Decodes a hyphenated Base32 string into a GameReplay
  static GameReplay decode(String encoded) {
    final cleaned =
        encoded.toUpperCase().replaceAll('-', '').replaceAll(' ', '');
    final bytes = _base32ToBytes(cleaned);

    if (bytes.length < 5) {
      throw const FormatException('Invalid replay data: too short');
    }

    final byteData = ByteData.sublistView(bytes);
    final seed = byteData.getUint32(0);
    final moveCount = bytes[4];

    // Unpack 6-bit moves
    final moves = <FireAction>[];
    int bitBuffer = 0;
    int bitCount = 0;
    int byteOffset = 5;

    for (int i = 0; i < moveCount; i++) {
      while (bitCount < 6) {
        if (byteOffset >= bytes.length) {
          throw const FormatException('Unexpected end of replay byte stream');
        }
        bitBuffer = (bitBuffer << 8) | bytes[byteOffset++];
        bitCount += 8;
      }

      final cellIndex = (bitBuffer >> (bitCount - 6)) & 0x3F;
      bitCount -= 6;

      final x = cellIndex % 6;
      final y = cellIndex ~/ 6;
      moves.add(FireAction(x, y));
    }

    return GameReplay(seed: seed, moves: moves);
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
