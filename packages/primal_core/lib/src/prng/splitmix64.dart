/// 64-bit SplitMix generator used to derive independent PRNG streams from a master seed.
class SplitMix64 {
  static final BigInt _mask64 = BigInt.parse('FFFFFFFFFFFFFFFF', radix: 16);
  static final BigInt _golden = BigInt.parse('9E3779B97F4A7C15', radix: 16);
  static final BigInt _mix1 = BigInt.parse('BF58476D1CE4E5B9', radix: 16);
  static final BigInt _mix2 = BigInt.parse('94D049BB133111EB', radix: 16);

  BigInt _state;

  SplitMix64(dynamic seed)
      : _state = (seed is BigInt ? seed : BigInt.from(seed as num)) & _mask64;

  /// Returns the next 64-bit pseudorandom value as a BigInt
  BigInt nextUint64() {
    _state = (_state + _golden) & _mask64;
    BigInt z = _state;
    z = (z ^ (z >> 30)) * _mix1 & _mask64;
    z = (z ^ (z >> 27)) * _mix2 & _mask64;
    return (z ^ (z >> 31)) & _mask64;
  }

  /// Returns a 32-bit unsigned integer
  int nextUint32() {
    return (nextUint64().toInt()) & 0xFFFFFFFF;
  }
}
