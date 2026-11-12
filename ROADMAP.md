# 🗺️ Primal: Engineering Roadmap & Stage Execution Matrix

> **Project Name:** Primal (subtitle: Factor Chain)  
> **Repository:** [`github.com/saha96/Primal`](https://github.com/saha96/Primal)  
> **Core Concept:** Offline, single-player, deterministic Android puzzle game based on unique prime factorization ("Prime Dominoes") and wave-based cascade reactions.  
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
|   ├─ State Model: Immutable GameState, Tile multiset, Board grid with holes|
|   ├─ Reducer: step(GameState, Action) -> StepResult (Snapshot Waves)      |
|   ├─ Prime Domino Engine: Survivor bloom, FIFO waves (N -> E -> S -> W)   |
|   ├─ Chord Waves: Harmonic multiplier for multi-prime simultaneous pops   |
|   ├─ PRNG: PCG32 + SplitMix64 independent streams (Board, Shots, Rows)    |
|   ├─ Procedural Generator: linkBias domino linking & 5-board onboarding   |
|   ├─ Witness Solver: Automated K-playout solvability and budget derivation|
|   ├─ Offline Share Codecs: Daily Skyline & Fingerprint ASCII generators   |
|   ├─ Replay Codec: Base32 compact seed+moves encoder/decoder & state hash |
|   └─ Simulation CLI: bin/sim.dart for automated bot difficulty calibration|
|                                     │                                     |
|                                     ▼ (State & Event Stream)              |
|                                                                           |
|   [ app/ ]  (Flutter Presentation & Sensory Layer)                        |
|   ├─ State Management: Riverpod (UI state, settings, persistence)         |
|   ├─ Visual Grammar: Solid Disc (Ammo/Crystal) vs Hollow Ring (Composite) |
|   ├─ Visual Affordances: Synchrony pulse (60% dimming) & Survivor bloom   |
|   ├─ 1/16 Quantized Animation Queue: 125ms wave pacing, 1/32 crescendo    |
|   ├─ Harmonic Audio: Overtone series (Octave, Fifth, Major Third, etc.)   |
|   ├─ Tactile Haptics: Composition pulses (0.4 -> 1.0 crescendo per wave)  |
|   ├─ Game Modes: Infinite Levels, Endless (Overdrive), Daily (UTC Seed)   |
|   ├─ Accessibility: Reduced motion, photosensitivity protection, undo     |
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
* **Scope:** Architectural documentation and formal specifications.
* **Deliverables:**
  1. `docs/ARCHITECTURE.md`: Module boundaries, data flow, determinism strategy, sensory architecture (overtones & 1/16 rhythm quantization), and Mermaid CI/CD workflow diagram.
  2. `docs/GAME_RULES.md`: Mathematical rules, Prime Domino survivor bloom mechanics, non-matching tap rejection, and worked examples.
  3. Architecture Decision Records (ADRs):
     * ADR-001: Flame Engine vs Plain Flutter CustomPainter evaluation.
     * ADR-002: Tag-driven automated release pipeline vs release-please.

---

### 📌 Phase 1: Walking Skeleton & Automated Release Pipeline
* **Status:** ✅ Completed & Published
* **Scope:** Reproducible Android build and signing pipeline before writing heavy game logic.
* **Deliverables:**
  1. Monorepo workspace configuration (`packages/primal_core` + `app`).
  2. SemVer parser and Android versionCode generator (`tools/semver.py`) with unit tests.
  3. Continuous Integration workflow (`.github/workflows/ci.yml`).
  4. Automated Release workflow (`.github/workflows/release.yml`) with keystore decoding, split-per-ABI APKs, universal APK, AAB, signature verification, and `aapt2` zero-internet assertion.
  5. Documentation: `docs/RELEASING.md`.
* **Milestone:** Release tag [`v0.1.0-rc.1`](https://github.com/saha96/Primal/releases/tag/v0.1.0-rc.1) successfully built, cryptographically signed, verified for 0 network permissions, and published to GitHub Releases.

---

### 📌 Phase 2: Pure Domain Core Engine (`packages/primal_core`)
* **Status:** ✅ Completed
* **Scope:** Implementation of Prime Domino mechanics, determinism, snapshot wave engine, and offline codecs.
* **Deliverables:**
  1. **Immutable Domain Models:** `PrimePool` (key of 5 active primes), `Tile` (multiset up to 5 segments, silhouette ordering), `Board` (grid with holes), `GameState`.
  2. **Deterministic PRNG:** `PCG32` and `SplitMix64` independent stream derivation with golden test vectors.
  3. **Prime Domino Reducer:**
     * `step(GameState, Action) -> StepResult`.
     * Rejection of non-matching target taps (zero cost, soft thunk event).
     * Survivor bloom: single-factor transition into Prime Crystal.
     * Snapshot-based FIFO wave cascades ($N \to E \to S \to W$ neighbor checks).
     * Popped tiles leave empty holes that break chain continuity.
     * Chord Wave detection: harmonic multipliers for multi-prime simultaneous pops ($1.5\times$ for 2 primes, $2.0\times$ for 3+ primes).
  4. **Fair Queue Generation:**
     * Endless Mode: Fair bag queue weighted by primes present on the board (cannot dead-end).
     * Level Mode: Fixed queue derived from witness solution.
  5. **Offline Share & Replay Codecs:**
     * Skyline share text generator (ASCII wave depth bars: `▁▃▂▅▁▇▄█`).
     * Fingerprint 6x8 board map generator (colored wave blocks).
     * Base32 compact replay encoder/decoder (seed + move sequence).
  6. **Automated Verification:**
     * Table-driven unit tests for all edge cases (multi-wave, shared neighbors, same prime multiple times).
     * 1,000+ seed property tests verifying state hash stability under replay and invariant preservation.

---

### 📌 Phase 3: Procedural Generator, Witness Solver & Onboarding Curricula
* **Status:** ✅ Completed
* **Scope:** Seeded procedural level generation, mathematical difficulty curves, guaranteed solvable levels, and headless simulation.
* **Deliverables:**
  1. **Zero-Text Onboarding Curricula:** Stages 1–5 pre-crafted puzzle presets in `packages/primal_core/lib/src/procedural/onboarding_curricula.dart` teaching the core domino loop, 4-wave cascades, tactical targeting, queue preview, and multi-hit composite tiles.
  2. **Pure Monotonic Difficulty Scaling:** `DifficultyParams.forStage(stage)` in `packages/primal_core/lib/src/procedural/difficulty.dart` capping active primes to 5, dynamically scaling board density, and decaying `linkBias` ($0.85 \to 0.40$) for natural domino cluster distribution.
  3. **Procedural Level Generator:** `ProceduralLevelGenerator` in `packages/primal_core/lib/src/procedural/level_generator.dart` generating connected tile clusters with factor borrowing.
  4. **Monte Carlo Witness Solver & LevelBuilder:** `WitnessSolver` and `LevelBuilder.buildLevel` in `packages/primal_core/lib/src/procedural/witness_solver.dart` conducting seeded playouts with bloom heuristics, ensuring 100% verified solvability and deriving optimal shot budgets + slack.
  5. **Simulation & Benchmark CLI:** `bin/sim.dart` headless benchmark verifying level generation throughput (~23.4 ms/stage, well within the 200ms budget) and comparing Random vs Greedy bot win rates.
  6. **Unit & Invariant Tests:** 7 comprehensive tests in `test/procedural_test.dart` asserting onboarding solutions, difficulty invariants, and replay verification (total 26/26 core tests passing).

---

### 📌 Phase 4: Sensory Presentation, Audiovisual Engine & Input Loop (`app/`)
* **Status:** ✅ Completed
* **Scope:** Visual grammar, token architecture, 1/16 rhythm animation queue, sensory feedback, and responsive input loop.
* **Deliverables:**
  1. **Token Architecture & Theme System:** `PrimalColors`, `PrimalTypography` (with tabular numbers preventing chrome jitter), and `PrimalTheme.darkTheme` adhering to `design-system` and `ui-ux-pro-max` guidelines.
  2. **Visual Grammar & Custom Painters:**
     * `TilePainter`: Solid Disc (Prime Crystal) with specular sheen & bloom swell vs. Hollow Ring (Composite Tile) with sorted prime arcs.
     * `ShotOrbPainter`: Solid prime ammo disc with glowing halo.
     * `PrimeGlyphPainter`: Geometric glyphs (circle, triangle, diamond, square, dot) for 100% colorblind accessibility.
  3. **Cognitive Affordances & Animations:**
     * Synchrony Pulse: Armed shot matching segments pulse continuously at stage tempo while non-matching tiles dim to 60% opacity.
     * Survivor Bloom: Swell + tremble animation when collapsing to 1 prime segment.
     * Soft Thunk: Instant lateral wobble and zero shot consumption on non-matching target tap.
  4. **1/16 Quantized Animation Queue:** `AnimationQueue` enforcing 50ms hit-stop, 125ms wave pacing, and crescendo acceleration (instant in reduced motion).
  5. **Sensory Services:** `HapticService` (Android vibration composition per wave depth) and `SoundService` (system sound triggers).
  6. **Ergonomic UI Chrome & Overlays:**
     * Fixed-height `TopChromeBar` (64dp) with score, level, shot budget, undo, and settings actions.
     * `ShotLauncherBar` with armed shot orb and 2 next queue previews.
     * `SettingsSheet` for Math Mode, Colorblind Mode, Reduced Motion, Sound, and Haptics.
     * `VictoryDialog` and `GameOverDialog`.
  7. **Automated Verification:** 12/12 unit and widget tests passing (`widget_test.dart`, `game_controller_test.dart`, `settings_controller_test.dart`, `animation_queue_test.dart`).

---

### 📌 Phase 5: Polish, Game Modes, Verification & Release `v1.0.0`
* **Status:** ✅ Completed
* **Scope:** Game mode integration, row pressure mechanics, offline skyline sharing, native ARB localization, and production release v1.0.0.
* **Deliverables:**
  1. **Game Modes Engine & Mode Switcher:**
     * Levels Mode (Onboarding 1..5 presets + infinite solvable stages via `LevelBuilder`).
     * Daily Mode (Deterministic UTC seed, 3-undo budget, offline skyline sharing).
     * Endless Survival Mode (Row pressure countdown, Endless Overdrive on cascades $\ge 3$ waves, row shift and threshold defeat detection).
  2. **Offline Sharing & Codecs:**
     * `ShareDialog`: ASCII Skyline wave bars (`▁▃▂▅▁▇▄█`), compact Base32 replay codes, and one-tap clipboard copy.
  3. **Native Bi-directional Localization (i18n):**
     * Native Flutter ARB localization supporting English (`en`) and Persian (`fa` RTL).
     * In-game language switcher in `SettingsSheet`.
  4. **Automated Verification:**
     * 46/46 unit, property, and widget tests passing across `packages/primal_core` and `app`.
     * Zero issues on `flutter analyze` and `dart analyze`.
     * 100% compliant `dart format`.
  5. **Production Release (`v1.0.0`):**
     * Cryptographically signed universal APK, ABI-split APKs (arm64-v8a, armeabi-v7a, x86_64), and Android App Bundle (AAB).
     * `aapt2` verified for zero network permissions (`android.permission.INTERNET` strictly absent).

---

## 3. Post-v1.0.0 Backlog (P1 & P2 Horizons)

### P1 (v1.1 Enhancement Horizon)
* **Offline Cascade Auto-Clip:** MediaCodec background renderer creating a 5-second 9:16 MP4/GIF with music and subtle watermark after high-wave cascades.
* **Custom Seed Sharing:** In-game "Paste Seed" dialog for custom community challenges.

### P2 (Deep Tactical Horizon)
* **Composite (GCD) Shots:** Multi-factor shots (e.g., `{2,3}`) that cancel overlapping segments simultaneously.
* **Transposition Tokens:** Consumable tokens allowing swapping two adjacent tiles to engineer massive chains.
* **Special Tile Modifiers:** Amplifier tiles (detonates 2-cell radius) and Insulator tiles (blocks wave transmission).
