# 🗺️ Primal: Engineering Roadmap & Stage Execution Matrix

> **Project Name:** Primal (subtitle: Factor Chain)  
> **Repository:** [`github.com/saha96/Primal`](https://github.com/saha96/Primal)  
> **Core Concept:** Offline, single-player, deterministic Android puzzle game based on unique prime factorization and wave-based chain reactions.  
> **Primary Technology Stack:** Pure Dart 3 (Core Logic) · Flutter (Mobile Application) · Flame / Canvas (2D Game Rendering) · GitHub Actions (Automated Signed Releases)  
> **Application Identifier:** `io.github.primalgame.factorchain`

---

## 1. High-Level Architectural Blueprint

```
+───────────────────────────────────────────────────────────────────────────+
|                           Primal Application Architecture                 |
+───────────────────────────────────────────────────────────────────────────+
|                                                                           |
|   [ packages/primal_core ]  (100% Pure Dart · ZERO Flutter Imports)       |
|   ├─ State Model: Immutable GameState, Tile multiset, Board grid (6x8)    |
|   ├─ Pure Reducer: step(GameState, Action) -> StepResult(nextState, Events)|
|   ├─ Deterministic PRNG: PCG32 + SplitMix64 independent stream derivation |
|   ├─ Wave Chain Engine: FIFO queue of prime crystals & neighbor division  |
|   ├─ Level Generator: Seeded procedural generation with Witness Solver    |
|   └─ Simulation CLI: bin/sim.dart for automated bot calibration           |
|                                     │                                     |
|                                     ▼ (State & Event Stream)              |
|                                                                           |
|   [ app/ ]  (Flutter Presentation & Sensory Layer)                        |
|   ├─ State Management: Riverpod (UI state, settings, persistence)         |
|   ├─ Animation Pipeline: Sequential Event Consumer Queue                  |
|   ├─ Rendering Engine: Flame / CustomPainter for colored ring arcs        |
|   ├─ Game Modes: Levels (Witnessed), Endless (Pressure), Daily (UTC Date) |
|   ├─ Audio & Tactile: Light haptics, particle cascades, reduced-motion    |
|   └─ Localization: Native ARB (English & Persian RTL support)             |
|                                                                           |
|   [ Automation & Release Pipeline ]                                       |
|   ├─ Continuous Integration: ci.yml (very_good_analysis, tests, debug APK)|
|   └─ Release Automation: release.yml (semver.py, keystore sign, aapt2)    |
+───────────────────────────────────────────────────────────────────────────+
```

---

## 2. Phased Development Stages

### 📌 Phase 0: Architecture Review & Protocol Specification
* **Status:** ✅ Completed & Approved
* **Scope:** Architectural documentation only.
* **Deliverables:**
  1. `docs/ARCHITECTURE.md`: Module boundaries, data flow, determinism strategy, event model, animation queue, and Mermaid CI/CD workflow diagram.
  2. `docs/GAME_RULES.md`: Mathematical rules, step resolution, and worked step-by-step examples.
  3. Architecture Decision Records (ADRs):
     * ADR-001: Flame Engine vs Plain Flutter CustomPainter evaluation.
     * ADR-002: Tag-driven automated release pipeline vs release-please.
  4. Initial difficulty progression table and risk register.
  5. Test strategy and assumptions / open questions register.

---

### 📌 Phase 1: Walking Skeleton & Automated Release Pipeline
* **Status:** ✅ Completed & Published
* **Scope:** Setup reproducible build pipeline before writing heavy game logic.
* **Deliverables:**
  1. Minimal placeholder Flutter screen and monorepo workspace configuration.
  2. Versioning tool: `tools/semver.py` with full unit test coverage.
  3. CI workflow: `.github/workflows/ci.yml`.
  4. Release workflow: `.github/workflows/release.yml` with keystore decoding, split-per-ABI APKs, universal APK, AAB, and `aapt2` network permission verification.
  5. Documentation: `docs/RELEASING.md` with exact keystore generation commands.
* **Milestone:** Release tag [`v0.1.0-rc.1`](https://github.com/saha96/Primal/releases/tag/v0.1.0-rc.1) successfully built, cryptographically signed, verified for 0 network permissions, and published to GitHub Releases with all APKs, AAB, and `SHA256SUMS`.

---

### 📌 Phase 2: Pure Domain Core Engine (`packages/primal_core`) (Next Stage)
* **Status:** Ready to execute
* **Deliverables:**
  1. Immutable domain models (`Tile`, `Board`, `ShotQueue`, `GameState`).
  2. Deterministic PRNG implementation: `PCG32` and `SplitMix64` with golden test vectors.
  3. Pure reducer: `step(GameState, Action) -> StepResult`.
  4. FIFO wave-based chain resolution and crystal popping algorithm.
  5. State serialization and cryptographic state hash reproduction.
  6. Table-driven unit tests and 1,000+ seed property tests (coverage >= 90%).

---

### 📌 Phase 3: Procedural Generator, Witness Verification & Simulation CLI
* **Scope:** Infinite solvable level generation and empirical difficulty balancing.
* **Deliverables:**
  1. Procedural level generator utilizing `linkBias` for neighbor factor chaining.
  2. Automated witness solver: runs $K$ seeded random playouts to verify solvability and establish shot budget.
  3. Difficulty function `DifficultyParams forStage(int stage)` controlling prime pool, fill ratio, and slack.
  4. Headless simulation CLI: `dart run bin/sim.dart --stages 1..200 --bots random,greedy`.
  5. Data-driven difficulty calibration report.

---

### 📌 Phase 4: Presentation, Visuals & Game Loop (`app/`)
* **Scope:** User experience, graphics rendering, and interactive game modes.
* **Deliverables:**
  1. Ring arc segment rendering with colorblind-safe palettes and unique prime glyphs.
  2. Sequential animation queue consuming `GameEvent` items cleanly.
  3. Game modes: Infinite Levels, Endless Mode (row pressure drops), and Daily Puzzle (UTC date seed).
  4. Optional "Math Mode" overlay showing integer values.
  5. Particle effects, light haptic feedback, and reduced-motion toggle.
  6. Local state persistence via `shared_preferences` behind an abstraction layer.

---

### 📌 Phase 5: Polish & Production Release (`v1.0.0`)
* **Scope:** Internationalization, accessibility, and final store-ready release.
* **Deliverables:**
  1. English (`en`) and Persian (`fa`) bi-directional ARB localization.
  2. Minimum 48dp touch targets and accessibility semantics.
  3. Fastlane metadata structure and store screenshots.
  4. Comprehensive `README.md`, `CONTRIBUTING.md`, and `docs/ASSETS.md`.
  5. Official `v1.0.0` signed release with release notes generated via `git-cliff`.
