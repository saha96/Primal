import 'package:meta/meta.dart';

/// An entry in the Prime Codex encyclopedia
@immutable
class CodexEntry {
  final int value;
  final List<int> primeIndices; // e.g. [0, 0, 1] for 12 (2, 2, 3)
  final String title;
  final String formula; // e.g. "2 × 2 × 3"
  final String lore;
  final int rewardCoins;

  const CodexEntry({
    required this.value,
    required this.primeIndices,
    required this.title,
    required this.formula,
    required this.lore,
    this.rewardCoins = 50,
  });
}

/// The official catalog of Discoverable Prime & Composite Runes
class PrimeCodex {
  static const List<CodexEntry> entries = [
    // Primes (The Elemental Roots)
    CodexEntry(
      value: 2,
      primeIndices: [0],
      title: 'The Origin Core',
      formula: '2',
      lore: 'The only even prime. The foundational binary spark of reality.',
      rewardCoins: 25,
    ),
    CodexEntry(
      value: 3,
      primeIndices: [1],
      title: 'The Sacred Triad',
      formula: '3',
      lore: 'The first odd prime. Symbol of balance, geometry, and resonance.',
      rewardCoins: 25,
    ),
    CodexEntry(
      value: 5,
      primeIndices: [2],
      title: 'The Solar Pentagon',
      formula: '5',
      lore: 'Radiant anchor of decimal mathematics and golden spiral growth.',
      rewardCoins: 25,
    ),
    CodexEntry(
      value: 7,
      primeIndices: [3],
      title: 'The Mystic Heptagon',
      formula: '7',
      lore:
          'The ancient prime of luck, planetary spheres, and celestial octaves.',
      rewardCoins: 25,
    ),

    // Binary Composites
    CodexEntry(
      value: 4,
      primeIndices: [0, 0],
      title: 'The Dual Square',
      formula: '2 × 2',
      lore:
          'The simplest composite. Symmetry doubled into four cardinal directions.',
    ),
    CodexEntry(
      value: 6,
      primeIndices: [0, 1],
      title: 'The Harmonic Pair',
      formula: '2 × 3',
      lore: 'The smallest perfect number. The union of duality and trinity.',
    ),
    CodexEntry(
      value: 9,
      primeIndices: [1, 1],
      title: 'The Triple Trinity',
      formula: '3 × 3',
      lore: 'The apex of triangular reflection. Harmony squared.',
    ),
    CodexEntry(
      value: 10,
      primeIndices: [0, 2],
      title: 'The Decimal Gateway',
      formula: '2 × 5',
      lore: 'The bedrock of human counting. Duality bound to the solar pentad.',
    ),
    CodexEntry(
      value: 14,
      primeIndices: [0, 3],
      title: 'The Fortnight Rune',
      formula: '2 × 7',
      lore: 'Half of the lunar moon cycle. Duality touching cosmic mystery.',
    ),
    CodexEntry(
      value: 15,
      primeIndices: [1, 2],
      title: 'The Golden Harmony',
      formula: '3 × 5',
      lore: 'A product of pure aesthetic beauty, balancing rhythm with warmth.',
    ),
    CodexEntry(
      value: 21,
      primeIndices: [1, 3],
      title: 'The Crowned Septet',
      formula: '3 × 7',
      lore: 'The sacred triad multiplied across celestial spheres.',
    ),
    CodexEntry(
      value: 25,
      primeIndices: [2, 2],
      title: 'The Solar Monolith',
      formula: '5 × 5',
      lore: 'Solar power concentrated into pure amber crystallizations.',
    ),
    CodexEntry(
      value: 35,
      primeIndices: [2, 3],
      title: 'The Starlight Weaver',
      formula: '5 × 7',
      lore: 'Fusion of the solar pentagon and mystic heptagon.',
    ),
    CodexEntry(
      value: 49,
      primeIndices: [3, 3],
      title: 'The Ruby Nexus',
      formula: '7 × 7',
      lore: 'Deepest red crystal lattice. Mystic potency squared.',
    ),

    // Advanced Composites (3 & 4 Factors)
    CodexEntry(
      value: 8,
      primeIndices: [0, 0, 0],
      title: 'The Octahedral Seed',
      formula: '2 × 2 × 2',
      lore: 'Cube of the first prime. Solid three-dimensional foundation.',
    ),
    CodexEntry(
      value: 12,
      primeIndices: [0, 0, 1],
      title: 'The Cosmic Zodiac',
      formula: '2 × 2 × 3',
      lore: 'The sublime divider of time, constellations, and melodic octaves.',
      rewardCoins: 75,
    ),
    CodexEntry(
      value: 18,
      primeIndices: [0, 1, 1],
      title: 'The Resonance Double',
      formula: '2 × 3 × 3',
      lore: 'Dual echoes vibrating through nested triangular crystals.',
    ),
    CodexEntry(
      value: 20,
      primeIndices: [0, 0, 2],
      title: 'The Icosahedral Core',
      formula: '2 × 2 × 5',
      lore:
          'Twenty faces of platonic water. Stability fused with solar quintessence.',
    ),
    CodexEntry(
      value: 28,
      primeIndices: [0, 0, 3],
      title: 'The Lunar Orbit',
      formula: '2 × 2 × 7',
      lore: 'The second perfect number. 28 days of tidal rhythm.',
      rewardCoins: 75,
    ),
    CodexEntry(
      value: 30,
      primeIndices: [0, 1, 2],
      title: 'The Tri-Primal Harmony',
      formula: '2 × 3 × 5',
      lore:
          'The first sphenic number. Blends the three smallest distinct primes.',
      rewardCoins: 100,
    ),
    CodexEntry(
      value: 42,
      primeIndices: [0, 1, 3],
      title: 'The Universal Answer',
      formula: '2 × 3 × 7',
      lore: 'The ultimate question of life, the universe, and prime dominoes.',
      rewardCoins: 100,
    ),
    CodexEntry(
      value: 60,
      primeIndices: [0, 0, 1, 2],
      title: 'The Sexagesimal Crown',
      formula: '2 × 2 × 3 × 5',
      lore: 'Babylonian monarch of temporal division. 60 seconds, 60 minutes.',
      rewardCoins: 150,
    ),
    CodexEntry(
      value: 70,
      primeIndices: [0, 2, 3],
      title: 'The Prism Sentry',
      formula: '2 × 5 × 7',
      lore: 'A fortress guarded by duality, solar fire, and mystic ruby.',
      rewardCoins: 150,
    ),
    CodexEntry(
      value: 105,
      primeIndices: [1, 2, 3],
      title: 'The Triple Star',
      formula: '3 × 5 × 7',
      lore: 'The triad of all odd single-digit primes shimmering in unison.',
      rewardCoins: 200,
    ),
    CodexEntry(
      value: 210,
      primeIndices: [0, 1, 2, 3],
      title: 'The Primal Sovereign',
      formula: '2 × 3 × 5 × 7',
      lore:
          'The primordial primorial! All four primal elements in absolute convergence.',
      rewardCoins: 300,
    ),
  ];

  /// Lookup entry by numerical value
  static CodexEntry? findByValue(int value) {
    for (final entry in entries) {
      if (entry.value == value) return entry;
    }
    return null;
  }
}
