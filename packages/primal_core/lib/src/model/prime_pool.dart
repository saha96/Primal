/// The universe of prime numbers used for factorization and tile segments.
class PrimePool {
  static const List<int> primes = [
    2,
    3,
    5,
    7,
    11,
    13,
    17,
    19,
    23,
    29,
    31,
    37,
    41,
    43,
    47,
    53,
    59,
    61,
    67,
    71,
    73,
    79,
    83,
    89,
    97,
    101,
    103,
    107,
    109,
    113,
  ];

  static int getPrime(int index) {
    if (index < 0 || index >= primes.length) {
      throw RangeError.index(index, primes, 'prime index out of range');
    }
    return primes[index];
  }

  static int? indexOf(int prime) {
    final idx = primes.indexOf(prime);
    return idx >= 0 ? idx : null;
  }
}
