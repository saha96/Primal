# 🎮 Primal: Factor Chain — Project Pitch & Foundational Concept

> **Original Specification & Creative Pillars**  
> **Tagline**: Offline, Deterministic Mobile Puzzle Game with Prime Factorization Chains & Procedural Witness Solvability  
> **Target Platforms**: Android (APK/AAB) & iOS  
> **Application ID**: `io.github.primalgame.factorchain`  
> **Core Identity**: Bubble Shooter / Puzzle Bobble shot queue meets 2048 / Threes mathematical reduction.

---

## 1. Problem & Core Value Proposition

Most mobile math games are either overtly academic drills that feel like homework or trivial match-3 clones lacking algorithmic depth. 

`Primal` presents numbers strictly as vibrant, colorblind-safe colored ring segments (one segment per prime factor), making unique prime factorization and divisibility intuitively tactile without demanding mental arithmetic. An optional "Math Mode" overlays exact integer products for players who want the math.

Features 100% offline, privacy-first design: zero ads (opt-in rewarded only in commercial mode), zero trackers, zero network permissions (`android.permission.INTERNET` strictly forbidden).

---

## 2. Architecture & Monorepo Structure

* **`packages/primal_core`**:
  - Pure Dart with ZERO Flutter dependencies.
  - Houses the immutable deterministic state machine (`step(GameState, Action) -> StepResult`).
  - Custom PCG32/SplitMix64 RNG streams.
  - FIFO wave-based chain resolution.
  - Level procedural generator with witness-verified solvability.
  - Headless simulation CLI (`bin/sim.dart`).
* **`app/`**:
  - Flutter multiplatform presentation layer.
  - Riverpod reactive state management.
  - Sequential event animation queue & Flame canvas rendering.
  - Game juice (haptic crescendo, micro screen-shake, rising score callouts).
  - Clean UI/UX adhering to the Bento Grid aesthetic.

---

## 3. Game Rules & Mechanics

* **Board**: 6x8 grid with 4-connected neighborhood (N, E, S, W).
* **Shot**: Dequeue active prime from shot queue. If target tile contains prime factor, divide tile.
* **Chain Reactions**: Dropping a tile to 1 segment turns it into a prime crystal that pops in FIFO waves, dividing adjacent matching tiles.
* **Scoring Formula**:
  $$\text{Score} = 10 \times (\text{primeIndex} + 1) \times \text{waveNumber}$$
* **Core Modes**:
  - **Campaign Levels**: 150+ deterministic stages, each verified by automated witness playout.
  - **Endless 2.0**: Pressure row drops with demand-weighted bags and depth-3 lookahead.
  - **Daily Puzzle**: Date-seeded puzzle with emoji grid share.
