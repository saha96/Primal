/// Formats client-only Daily Puzzle results into a spoiler-free ASCII Skyline summary.
class SkylineFormatter {
  static const List<String> _bars = [
    ' ', // 0 waves (no pop)
    ' ', // Wave 1
    '▂', // Wave 2
    '▃', // Wave 3
    '▄', // Wave 4
    '▅', // Wave 5
    '▆', // Wave 6
    '▇', // Wave 7
    '█', // Wave 8+
  ];

  /// Generates the official Daily Puzzle share text
  static String format({
    required int dailyNumber,
    required int shotsUsed,
    required int shotBudget,
    required int peakChain,
    required List<int> waveDepths,
    required bool cleared,
    int streak = 0,
    int undosUsed = 0,
  }) {
    final buffer = StringBuffer();
    buffer.writeln(
        'PRIMAL Daily #$dailyNumber · $shotsUsed/$shotBudget shots · peak ⛓️$peakChain');

    // Build skyline bar chart
    final barStr = waveDepths.map((depth) {
      if (depth <= 0) return ' ';
      final idx = depth >= _bars.length ? _bars.length - 1 : depth;
      return _bars[idx];
    }).join();

    buffer.writeln(barStr);

    final status = cleared ? 'Cleared ✅' : 'Failed ❌';
    final streakPart = streak > 0 ? ' · streak 🔥$streak' : '';
    final undoPart = undosUsed > 0 ? ' · ↩️$undosUsed' : '';
    buffer.write('$status$streakPart$undoPart');

    return buffer.toString();
  }
}
