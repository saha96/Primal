import 'package:meta/meta.dart';
import 'tile.dart';

/// 2D Board grid (default 6 columns x 8 rows)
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

  bool get isEmpty => activeTileCount == 0;

  /// Shifts the entire board down by one row and checks for overflow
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
    // Shift previous rows
    for (int y = 0; y < height - 1; y++) {
      for (int x = 0; x < width; x++) {
        newCells[(y + 1) * width + x] = get(x, y);
      }
    }

    return (Board(width: width, height: height, cells: newCells), overflow);
  }
}
