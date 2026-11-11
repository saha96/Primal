import 'package:meta/meta.dart';
import 'prime_pool.dart';

/// A Tile is an immutable multiset of prime indices (one per arc segment).
///
/// Invariants:
/// - A stable tile at rest has between 2 and maxSegments (default 5).
/// - An unstable tile with exactly 1 segment is a Prime Crystal.
/// - Prime indices are sorted ascending, which guarantees a consistent visual silhouette.
@immutable
class Tile {
  final List<int> primeIndices;

  Tile(Iterable<int> indices)
      : primeIndices = List.unmodifiable([...indices]..sort());

  /// Number of segments in the tile's ring
  int get segmentCount => primeIndices.length;

  /// Whether this tile has dropped to 1 segment and transformed into an unstable Prime Crystal
  bool get isCrystal => segmentCount == 1;

  /// The sole prime index if this is a crystal; throws otherwise.
  int get crystalPrimeIndex {
    assert(isCrystal, 'Tile is not a crystal: $primeIndices');
    return primeIndices.first;
  }

  /// Distinct prime indices contained in this tile
  List<int> get distinctPrimes =>
      List.unmodifiable(primeIndices.toSet().toList()..sort());

  /// Count of occurrences of a specific prime index
  int countOf(int primeIndex) =>
      primeIndices.where((idx) => idx == primeIndex).length;

  /// Exact integer product of the primes (used for Math Mode overlay)
  int get value {
    int prod = 1;
    for (final idx in primeIndices) {
      prod *= PrimePool.getPrime(idx);
    }
    return prod;
  }

  bool containsPrime(int primeIndex) => primeIndices.contains(primeIndex);

  /// Removes one occurrence of the specified prime index.
  Tile removePrime(int primeIndex) {
    final list = List<int>.from(primeIndices);
    final idx = list.indexOf(primeIndex);
    if (idx >= 0) {
      list.removeAt(idx);
    }
    return Tile(list);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Tile &&
          primeIndices.length == other.primeIndices.length &&
          _listEquals(primeIndices, other.primeIndices);

  @override
  int get hashCode => Object.hashAll(primeIndices);

  @override
  String toString() => 'Tile($primeIndices, val: $value)';

  static bool _listEquals(List<int> a, List<int> b) {
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
