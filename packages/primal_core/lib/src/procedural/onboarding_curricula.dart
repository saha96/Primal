import '../model/board.dart';
import '../model/game_state.dart';
import '../model/tile.dart';

/// Pre-crafted, zero-text onboarding stages 1 through 5.
///
/// Designed to teach the entire game grammar and prime domino cascade
/// without a single line of tutorial text.
class OnboardingCurricula {
  /// Returns the pre-designed GameState for stages 1 through 5.
  /// Returns null for stage > 5 (which transition to procedural generation).
  static GameState? getStage(int stage) {
    return switch (stage) {
      1 => _buildStage1(),
      2 => _buildStage2(),
      3 => _buildStage3(),
      4 => _buildStage4(),
      5 => _buildStage5(),
      _ => null,
    };
  }

  /// Stage 1: The Whole Loop in One Tap (2 Waves in ~3s)
  /// - Two adjacent tiles: {2, 3} at (2, 3) and {2, 5} at (3, 3).
  /// - Shot queue: [3] (Prime 3 = Amber).
  /// - Tapping (2, 3) consumes 3, leaves Prime 2 (Cyan) crystal.
  /// - Crystal 2 bursts, radiates 2 to (3, 3), leaving Prime 5 (Magenta).
  /// - Crystal 5 bursts in Wave 2. Board is cleared!
  static GameState _buildStage1() {
    var board = Board(width: 6, height: 8);
    board = board.set(2, 3, Tile(const [0, 1])); // {2, 3}
    board = board.set(3, 3, Tile(const [0, 2])); // {2, 5}

    return GameState(
      board: board,
      shotQueue: const [1], // Amber (3)
      shotsRemaining: 1,
      mode: GameMode.levels,
    );
  }

  /// Stage 2: The "Wow" Domino Line (4 Waves from 1 Tap)
  /// - A horizontal line of 4 linked tiles:
  ///   (1, 3): {2, 3}  - [0, 1]
  ///   (2, 3): {3, 5}  - [1, 2]
  ///   (3, 3): {5, 7}  - [2, 3]
  ///   (4, 3): {7, 2}  - [3, 0]
  /// - Active shot: [0] (Cyan = 2).
  /// - Firing at (1, 3) triggers a rolling 4-wave chain reaction!
  static GameState _buildStage2() {
    var board = Board(width: 6, height: 8);
    board = board.set(1, 3, Tile(const [0, 1])); // {2, 3}
    board = board.set(2, 3, Tile(const [1, 2])); // {3, 5}
    board = board.set(3, 3, Tile(const [2, 3])); // {5, 7}
    board = board.set(4, 3, Tile(const [3, 0])); // {7, 2}

    return GameState(
      board: board,
      shotQueue: const [0], // Cyan (2)
      shotsRemaining: 1,
      mode: GameMode.levels,
    );
  }

  /// Stage 3: The First Real Tactical Choice (Chain vs. Dead-end)
  /// - (1, 2): isolated {2, 3} that leads nowhere.
  /// - (3, 2): {2, 3} connected to (3, 3) {3, 5} and (3, 4) {5, 2}.
  /// - Active shot: [2] (Prime 2 = Cyan).
  /// - Budget: 2 shots. Finding the chain clears the board in 1 shot!
  static GameState _buildStage3() {
    var board = Board(width: 6, height: 8);
    // Isolated branch
    board = board.set(1, 2, Tile(const [0, 1])); // {2, 3}

    // Connected chain branch
    board = board.set(3, 2, Tile(const [0, 1])); // {2, 3}
    board = board.set(3, 3, Tile(const [1, 2])); // {3, 5}
    board = board.set(3, 4, Tile(const [2, 0])); // {5, 2}

    return GameState(
      board: board,
      shotQueue: const [0, 0, 1], // Cyan (2), Cyan (2), Amber (3)
      shotsRemaining: 2,
      mode: GameMode.levels,
    );
  }

  /// Stage 4: Queue Lookahead (Needs Second Shot First)
  /// - Two separated tiles:
  ///   (2, 2): {3, 5}
  ///   (3, 4): {2, 3}
  /// - Shot queue: [0, 1] (Prime 2 first, Prime 3 second).
  /// - Player must recognize that Prime 2 only fits (3, 4), which then enables
  ///   clearing the remaining puzzle.
  static GameState _buildStage4() {
    var board = Board(width: 6, height: 8);
    board = board.set(2, 2, Tile(const [1, 2])); // {3, 5}
    board = board.set(3, 4, Tile(const [0, 1])); // {2, 3}
    board = board.set(3, 5, Tile(const [1, 2])); // {3, 5}

    return GameState(
      board: board,
      shotQueue: const [0, 1, 2], // 2, 3, 5
      shotsRemaining: 3,
      mode: GameMode.levels,
    );
  }

  /// Stage 5: Multi-hit Tiles (Absorbing Factors)
  /// - Tile (2, 3) has {2, 2, 3} (Indices [0, 0, 1]).
  /// - Tile (3, 3) has {3, 5} (Indices [1, 2]).
  /// - Active shots: [0, 0] (Cyan 2, Cyan 2).
  /// - First shot on (2, 3) reduces it to {2, 3} (ring thins, still stable).
  /// - Second shot on (2, 3) drops it to {3} -> blooms into Prime 3 crystal!
  /// - Crystal 3 bursts and radiates 3 to (3, 3) {3, 5}, clearing the board in 2 waves.
  /// - Teaches multi-factor tiles before entering infinite procedural levels.
  static GameState _buildStage5() {
    var board = Board(width: 6, height: 8);
    board = board.set(2, 3, Tile(const [0, 0, 1])); // {2, 2, 3}
    board = board.set(3, 3, Tile(const [1, 2])); // {3, 5}

    return GameState(
      board: board,
      shotQueue: const [0, 0, 1], // 2, 2, 3
      shotsRemaining: 2,
      mode: GameMode.levels,
    );
  }
}
