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
  String toString() => 'FireAction($x, $y)';
}
