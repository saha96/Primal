# 🧠 AI Agent Skills & Implementation Guide for Primal

This guide instructs autonomous AI assistants and pair-programming agents on how to navigate, execute, and verify tasks across the **Primal (Factor Chain)** codebase.

---

## 1. Skill Matrix by Phase & Architectural Layer

| Project Layer / Phase | Relevant Skill | Key Responsibilities |
| :--- | :--- | :--- |
| **Domain Logic (`packages/primal_core`)** | **`dart-pro`** | Maintain 100% pure Dart isolation (ZERO Flutter imports). Use records, pattern matching, sealed classes, and pure reducers (`step(GameState, Action) -> StepResult`). |
| **Procedural Engine & PRNG** | **`game-procedural-generation`** | Implement custom `PCG32` and `SplitMix64` generators. Ensure deterministic seed branching. Run witness playout solvers ensuring 100% level solvability. |
| **Presentation & App State (`app/`)** | **`flutter-expert`** | Manage Riverpod state providers, consume event queues sequentially, enforce 48dp touch targets, and configure RTL-safe `en` and `fa` ARB localization. |
| **Canvas & Game Loop Rendering** | **`flame-game-patterns`** | Render circular ring tiles with arc segments per prime factor. Implement particle cascades, screen shake, and animation queues decoupled from simulation state. |
| **CI/CD & Release Automation** | **`android-ci-cd-release`** | Maintain `.github/workflows/{ci,release}.yml`, `tools/semver.py`, keystore decoding, and verify absence of `android.permission.INTERNET` via `aapt2`. |
| **Code Hygiene & Git Discipline** | **`clean-code`** & **`git-workflow`** | Enforce small, reviewable atomic Conventional Commits (`feat:`, `fix:`, `test:`, `docs:`). Preserve documentation integrity. |

---

## 2. Architectural Invariants (Never Violate)

1. **Pure Reducer Separation**:
   - `packages/primal_core` must never import `dart:ui` or `package:flutter`.
   - The engine is a pure state machine:
     ```dart
     StepResult step(GameState state, Action action)
     ```
     Returning the new immutable `GameState` and an ordered `List<GameEvent>`.
2. **Deterministic Independence**:
   - Board generation, row spawns, shot queues, and level modifiers must use independent PRNG streams derived from the master seed via `SplitMix64`. Modifying one stream must never shift another.
3. **No Network / Privacy First**:
   - The release APK must NEVER declare `android.permission.INTERNET`.
   - No analytics SDKs, no ad networks, no accounts.
4. **Witness-Verified Solvability**:
   - Every Level stage generated must be pre-solved by a witness bot before being accepted into the level progression.

---

## 3. Working Commands Reference

```bash
# Core Domain & Mathematical Verification
cd packages/primal_core
dart analyze --fatal-infos
dart test --coverage
dart run bin/sim.dart --stages 1..50 --bots random,greedy

# Flutter Application Verification
cd app
flutter analyze
flutter test
flutter build apk --debug

# SemVer Validation Tool
python3 tools/semver.py v1.2.3
```
