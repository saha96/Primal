import 'package:meta/meta.dart';

@immutable
sealed class GameAction {
  const GameAction();

  /// Target board coordinate X (if applicable, else 0)
  int get x => 0;

  /// Target board coordinate Y (if applicable, else 0)
  int get y => 0;
}

/// Firing a prime shot at a target grid cell (x, y)
final class FireAction extends GameAction {
  final int x;
  final int y;

  const FireAction(this.x, this.y);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FireAction && x == other.x && y == other.y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'FireAction($x, $y)';
}

/// Undoing the last move (restores previous state)
final class UndoAction extends GameAction {
  const UndoAction();

  @override
  String toString() => 'UndoAction()';
}

/// Swaps active shot with the held shot pocket (Hold/Swap)
final class HoldAction extends GameAction {
  const HoldAction();

  @override
  String toString() => 'HoldAction()';
}

/// Sledgehammer booster: obliterate any single tile without consuming a normal shot
final class HammerAction extends GameAction {
  final int x;
  final int y;

  const HammerAction(this.x, this.y);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HammerAction && x == other.x && y == other.y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'HammerAction($x, $y)';
}
