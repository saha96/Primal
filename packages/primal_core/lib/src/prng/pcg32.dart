/// Minimal, fast, deterministic PCG32 (PCG-XSH-RR) pseudorandom number generator.
class Pcg32 {
  static final BigInt _mask64 = BigInt.parse('FFFFFFFFFFFFFFFF', radix: 16);
  static final BigInt _multiplier = BigInt.parse('5851F42D4C957F2D', radix: 16);
  static const int _mask32 = 0xFFFFFFFF;

  BigInt _state;
  final BigInt _inc;

  Pcg32(dynamic seed, [dynamic stream = 1])
      : _state = BigInt.zero,
        _inc =
            (((stream is BigInt ? stream : BigInt.from(stream as num)) << 1) |
                    BigInt.one) &
                _mask64 {
    _step();
    final sBig = seed is BigInt ? seed : BigInt.from(seed as num);
    _state = (_state + (sBig & _mask64)) & _mask64;
    _step();
  }

  void _step() {
    _state = (_state * _multiplier + _inc) & _mask64;
  }

  /// Generates a 32-bit unsigned integer (0 .. 4,294,967,295)
  int nextUint32() {
    final oldState = _state;
    _step();

    // Output function: XSH RR
    final xsh = (((oldState >> 18) ^ oldState) >> 27).toInt() & _mask32;
    final rot = (oldState >> 59).toInt() & 31;
    return ((xsh >> rot) | (xsh << ((-rot) & 31))) & _mask32;
  }

  /// Generates an integer in the range [0, max) using rejection sampling
  /// to avoid modulo bias.
  int nextInt(int max) {
    assert(max > 0, 'max must be positive: $max');
    // Rejection sampling: discard values above the largest multiple of max
    // that fits in uint32 to ensure uniform distribution.
    final threshold = 0xFFFFFFFF - (0xFFFFFFFF % max);
    while (true) {
      final value = nextUint32();
      if (value < threshold) {
        return value % max;
      }
    }
  }

  /// Generates an integer in the range [min, max] inclusive using rejection sampling.
  int nextIntInRange(int min, int max) {
    assert(max >= min);
    final range = max - min + 1;
    return min + nextInt(range);
  }

  /// Generates a float in the range [0.0, 1.0)
  double nextDouble() {
    return nextUint32() / 4294967296.0;
  }

  /// Generates a boolean with probability [probability] (default 0.5)
  bool nextBool([double probability = 0.5]) {
    return nextDouble() < probability;
  }
}
