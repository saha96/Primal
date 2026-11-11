import 'package:meta/meta.dart';

@immutable
sealed class GameAction {
  const GameAction();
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
