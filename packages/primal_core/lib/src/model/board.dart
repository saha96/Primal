import 'package:meta/meta.dart';
import 'tile.dart';

/// 2D Board grid (default 6 columns x 8 rows) with hole support.
@immutable
class Board {
  final int width;
  final int height;
  final List<Tile?> _cells;

  Board({this.width = 6, this.height = 8, List<Tile?>? cells})
      : _cells = cells != null
            ? List.unmodifiable(cells)
            : List.unmodifiable(List.filled(width * height, null));

  int _index(int x, int y) => y * width + x;

  bool isValid(int x, int y) => x >= 0 && x < width && y >= 0 && y < height;

  Tile? get(int x, int y) {
    if (!isValid(x, y)) return null;
    return _cells[_index(x, y)];
  }

  bool hasTile(int x, int y) => get(x, y) != null;

  bool isHole(int x, int y) => isValid(x, y) && get(x, y) == null;

  Board set(int x, int y, Tile? tile) {
    if (!isValid(x, y)) return this;
    final updated = List<Tile?>.from(_cells);
    updated[_index(x, y)] = tile;
    return Board(width: width, height: height, cells: updated);
  }

  /// 4-connected cardinal neighbors in strict normative order: North, East, South, West
  List<(int, int)> neighbors(int x, int y) {
    final list = <(int, int)>[];
    if (y > 0) list.add((x, y - 1)); // North
    if (x + 1 < width) list.add((x + 1, y)); // East
    if (y + 1 < height) list.add((x, y + 1)); // South
    if (x > 0) list.add((x - 1, y)); // West
    return list;
  }

  /// Total count of occupied cells on the board
  int get activeTileCount => _cells.where((c) => c != null).length;

  int get tileCount => activeTileCount;

  Iterable<Tile> get activeTiles => _cells.whereType<Tile>();

  bool get isEmpty => activeTileCount == 0;

  /// Set of all prime indices currently present across all active tiles on the board
  Set<int> get activePrimesOnBoard {
    final set = <int>{};
    for (final tile in _cells) {
      if (tile != null) {
        set.addAll(tile.primeIndices);
      }
    }
    return set;
  }

  /// Frequency map of each prime index on the board
  Map<int, int> get primeFrequencies {
    final map = <int, int>{};
    for (final tile in _cells) {
      if (tile != null) {
        for (final p in tile.primeIndices) {
          map[p] = (map[p] ?? 0) + 1;
        }
      }
    }
    return map;
  }

  /// Shifts the entire board down by one row and checks for overflow past bottom row
  (Board nextBoard, bool hasOverflow) shiftDown(List<Tile?> newTopRow) {
    assert(newTopRow.length == width, 'Top row width must match board width');

    // Check if bottom row has tiles being pushed past the edge
    bool overflow = false;
    for (int x = 0; x < width; x++) {
      if (get(x, height - 1) != null) {
        overflow = true;
        break;
      }
    }

    final newCells = List<Tile?>.filled(width * height, null);
    // Insert new top row
    for (int x = 0; x < width; x++) {
      newCells[x] = newTopRow[x];
    }
    // Shift previous rows down
    for (int y = 0; y < height - 1; y++) {
      for (int x = 0; x < width; x++) {
        newCells[(y + 1) * width + x] = get(x, y);
      }
    }

    return (Board(width: width, height: height, cells: newCells), overflow);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Board || other.width != width || other.height != height) {
      return false;
    }
    for (int i = 0; i < _cells.length; i++) {
      if (_cells[i] != other._cells[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode {
    var h = 0x811C9DC5;
    h ^= width & 0xFFFFFFFF;
    h = (h * 0x01000193) & 0x7FFFFFFF;
    h ^= height & 0xFFFFFFFF;
    h = (h * 0x01000193) & 0x7FFFFFFF;
    for (final tile in _cells) {
      h ^= (tile?.hashCode ?? 0) & 0xFFFFFFFF;
      h = (h * 0x01000193) & 0x7FFFFFFF;
    }
    return h;
  }
}
