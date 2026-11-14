import 'package:meta/meta.dart';
import 'prime_pool.dart';

/// A Tile is an immutable multiset of prime indices (one per arc segment).
///
/// Invariants:
/// - A stable tile at rest has between 2 and maxSegments (default 5).
/// - An unstable tile with exactly 1 segment is a Prime Crystal.
/// - Prime indices are sorted ascending, which guarantees a consistent visual silhouette.
/// - Can be protected by [iceLayers] or be an inert obstacle [isStoneBlocker].
@immutable
class Tile {
  final List<int> primeIndices;
  final int iceLayers;
  final bool isStoneBlocker;

  Tile(
    Iterable<int> indices, {
    this.iceLayers = 0,
    this.isStoneBlocker = false,
  }) : primeIndices =
            isStoneBlocker ? const [] : List.unmodifiable([...indices]..sort());

  /// Number of segments in the tile's ring
  int get segmentCount => primeIndices.length;

  /// Whether this tile has dropped to 1 segment and transformed into an unstable Prime Crystal
  bool get isCrystal => !isStoneBlocker && segmentCount == 1;

  /// Whether this tile is frozen under an ice shield
  bool get isFrozen => iceLayers > 0;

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
    if (isStoneBlocker) return 0;
    int prod = 1;
    for (final idx in primeIndices) {
      prod *= PrimePool.getPrime(idx);
    }
    return prod;
  }

  bool containsPrime(int primeIndex) {
    if (isStoneBlocker) return false;
    if (PrimePool.isWildcard(primeIndex)) {
      return primeIndices.isNotEmpty;
    }
    return primeIndices.contains(primeIndex);
  }

  /// Removes one occurrence of the specified prime index.
  /// If [primeIndex] is a wildcard, removes the first prime factor.
  Tile removePrime(int primeIndex) {
    if (isStoneBlocker) return this;
    final list = List<int>.from(primeIndices);
    final target = PrimePool.isWildcard(primeIndex)
        ? (list.isNotEmpty ? list.first : null)
        : primeIndex;
    if (target != null) {
      final idx = list.indexOf(target);
      if (idx >= 0) {
        list.removeAt(idx);
      }
    }
    return Tile(
      list,
      iceLayers: iceLayers,
      isStoneBlocker: isStoneBlocker,
    );
  }

  /// Cracks one layer of ice shielding
  Tile crackIce() {
    assert(iceLayers > 0, 'Tile has no ice layers to crack');
    return Tile(
      primeIndices,
      iceLayers: iceLayers - 1,
      isStoneBlocker: isStoneBlocker,
    );
  }

  Tile copyWith({
    Iterable<int>? primeIndices,
    int? iceLayers,
    bool? isStoneBlocker,
  }) {
    return Tile(
      primeIndices ?? this.primeIndices,
      iceLayers: iceLayers ?? this.iceLayers,
      isStoneBlocker: isStoneBlocker ?? this.isStoneBlocker,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Tile &&
          iceLayers == other.iceLayers &&
          isStoneBlocker == other.isStoneBlocker &&
          primeIndices.length == other.primeIndices.length &&
          _listEquals(primeIndices, other.primeIndices);

  @override
  int get hashCode {
    var h = 0x811C9DC5;
    for (final p in primeIndices) {
      h ^= p & 0xFFFFFFFF;
      h = (h * 0x01000193) & 0x7FFFFFFF;
    }
    h ^= iceLayers & 0xFFFFFFFF;
    h = (h * 0x01000193) & 0x7FFFFFFF;
    h ^= (isStoneBlocker ? 1 : 0);
    h = (h * 0x01000193) & 0x7FFFFFFF;
    return h;
  }

  @override
  String toString() {
    if (isStoneBlocker) return 'Tile(StoneBlocker)';
    if (isFrozen) return 'Tile($primeIndices, ice: $iceLayers)';
    return 'Tile($primeIndices, val: $value)';
  }

  static bool _listEquals(List<int> a, List<int> b) {
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
