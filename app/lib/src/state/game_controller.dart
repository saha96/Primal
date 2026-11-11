import 'package:flutter/foundation.dart';
import 'package:primal_core/primal_core.dart';

/// Game session controller managing game state, stage progression, and moves.
class GameController extends ChangeNotifier {
  int _currentStage = 1;
  late GameState _state;
  late GameState _initialStageState;
  final List<GameState> _history = [];
  StepResult? _lastStepResult;

  int get currentStage => _currentStage;
  GameState get state => _state;
  StepResult? get lastStepResult => _lastStepResult;
  bool get canUndo => _history.isNotEmpty && !_state.isWon;

  GameController({int initialStage = 1}) {
    loadStage(initialStage);
  }

  /// Load a specific stage (1..5 uses zero-text onboarding, 6+ uses procedural LevelBuilder)
  void loadStage(int stage) {
    _currentStage = stage;
    _history.clear();
    _lastStepResult = null;

    if (stage <= 5) {
      _initialStageState = OnboardingCurricula.getStage(stage) ??
          OnboardingCurricula.getStage(1)!;
    } else {
      final levelData = LevelBuilder.buildLevel(
        stage: stage,
        seed: 42000 + stage * 7919,
      );
      _initialStageState = levelData.initialState;
    }

    _state = _initialStageState;
    notifyListeners();
  }

  /// Restart the current stage from its initial state
  void restart() {
    _history.clear();
    _lastStepResult = null;
    _state = _initialStageState;
    notifyListeners();
  }

  /// Advance to the next level
  void nextStage() {
    loadStage(_currentStage + 1);
  }

  /// Execute a fire action at target cell (x, y)
  StepResult fire(int x, int y) {
    if (_state.isWon || _state.isGameOver) {
      return StepResult(_state, const []);
    }

    final result = step(_state, FireAction(x, y));
    final wasRejected = result.events.any((e) => e is ActionRejectedEvent);

    if (!wasRejected) {
      // Save history snapshot before updating to next state
      _history.add(_state);
      _state = result.nextState;
    }
    _lastStepResult = result;

    notifyListeners();
    return result;
  }

  /// Undo the last move
  bool undo() {
    if (!canUndo) return false;
    _state = _history.removeLast();
    _lastStepResult = null;
    notifyListeners();
    return true;
  }
}
