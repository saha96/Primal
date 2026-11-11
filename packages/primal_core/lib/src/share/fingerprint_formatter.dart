/// Generates an opt-in visual Fingerprint of a peak chain on the 6x8 board.
///
/// Color scale by wave depth:
/// - 🟦 : Wave 1
/// - 🟩 : Waves 2–3
/// - 🟨 : Waves 4–5
/// - 🟧 : Waves 6–7
/// - 🟥 : Waves 8+
/// - ⬛ : Unaffected / empty cell
class FingerprintFormatter {
  static const String emptyBlock = '⬛';
  static const String wave1Block = '🟦';
  static const String wave23Block = '🟩';
  static const String wave45Block = '🟨';
  static const String wave67Block = '🟧';
  static const String wave8PlusBlock = '🟥';

  /// Generates the 6x8 emoji grid from a map of (x, y) coordinates to wave depth
  static String format({
    int width = 6,
    int height = 8,
    required Map<(int x, int y), int> popWaves,
  }) {
    final buffer = StringBuffer();

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final wave = popWaves[(x, y)];
        if (wave == null || wave <= 0) {
          buffer.write(emptyBlock);
        } else if (wave == 1) {
          buffer.write(wave1Block);
        } else if (wave <= 3) {
          buffer.write(wave23Block);
        } else if (wave <= 5) {
          buffer.write(wave45Block);
        } else if (wave <= 7) {
          buffer.write(wave67Block);
        } else {
          buffer.write(wave8PlusBlock);
        }
      }
      if (y < height - 1) {
        buffer.writeln();
      }
    }

    return buffer.toString();
  }
}
