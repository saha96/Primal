# 🏛️ Primal: Architecture & System Design Document

> **Document Version:** 1.0.0 (Phase 0)  
> **Package Identifier:** `io.github.primalgame.factorchain`  
> **Status:** Approved Architecture Draft  

---

## 1. System Topology & Monorepo Boundaries

Primal is structured as a multi-package Dart/Flutter monorepo with strict layer boundaries:

```
Primal/
├── packages/
│   └── primal_core/             # PURE Dart domain & simulation engine
│       ├── lib/
│       │   ├── primal_core.dart # Public API barrel export
│       │   └── src/
│       │       ├── model/       # Immutable models (Tile, Board, GameState, Shot)
│       │       ├── engine/      # Pure reducer: step(state, action) -> StepResult
│       │       ├── prng/        # PCG32 + SplitMix64 deterministic generators
│       │       ├── procedural/  # Seeded generator, difficulty calibration, witness solver
│       │       └── serialization/# State hashing and JSON action log replay
│       ├── test/                # Table-driven unit tests, property tests, golden RNG
│       └── bin/sim.dart         # Headless Monte Carlo simulation CLI
│
├── app/                         # Flutter Presentation & Sensory Shell
│   ├── lib/
│   │   ├── main.dart            # Flutter entry point & Riverpod Scope
│   │   ├── providers/           # App settings, high scores, audio & haptics state
│   │   ├── presentation/        # Screens (GameScreen, LevelSelect, DailyScreen, Settings)
│   │   ├── rendering/           # Flame / CustomPainter Canvas arc-ring renderer
│   │   ├── animation/           # Sequential Event Consumer Queue
│   │   └── l10n/                # ARB-based localization (en, fa RTL)
│   └── test/                    # Widget golden tests and presentation tests
│
├── tools/
│   ├── semver.py                # Strict SemVer parser and versionCode calculator
│   └── test_semver.py           # Unit tests for semver tool
│
├── .github/
│   ├── workflows/
│   │   ├── ci.yml               # Format, analyze, test, and debug APK build
│   │   └── release.yml          # Tag-driven release pipeline (signed APK/AAB)
│   └── dependabot.yml           # Automated dependency update configuration
│
└── docs/                        # Normative specifications, rules, and ADRs
```

### Inviolable Architectural Boundaries
1. **Zero Flutter in Core**: `packages/primal_core` must never import `dart:ui` or `package:flutter`. It must run on any pure Dart VM, CLI, or test runner.
2. **Deterministic Reducer**: Gameplay transitions happen solely through a pure function:
   $$\text{step}(\text{GameState}, \text{Action}) \to \text{StepResult}(\text{nextState}, \text{List}\langle\text{GameEvent}\rangle)$$
   No clocks, no network calls, no random side-effects, no global singletons.
3. **Decoupled Animation Pipeline**: The UI is a pure projection of the engine state. Animations consume the emitted `List<GameEvent>` sequentially. Visual animations NEVER alter or gate simulation outcomes.

---

## 2. Determinism & PRNG Strategy

The game uses a two-tier deterministic pseudorandom generation architecture:

```
[ Master Seed (uint64) ] (e.g., Stage Number or UTC Date YYYYMMDD)
           │
           ▼
   [ SplitMix64 Stream ]
     ├── Derives Stream 0 ──► PCG32: Board Initial Layout & Tile Population
     ├── Derives Stream 1 ──► PCG32: Row Spawn Stream (Endless Mode)
     ├── Derives Stream 2 ──► PCG32: Shot Queue Stream (Player Primes)
     └── Derives Stream 3 ──► PCG32: Witness Solver Playouts
```

### Determinism Invariants
- Each subsystem operates on its own isolated stream. Modifying the shot generation or endless row interval will NEVER alter the initial board layout for any seed.
- Golden test vectors pin exact numeric outputs for seeds `0`, `1`, `42`, and `0xDEADBEEFCAFE`.

---

## 3. Event Model & Sequential Animation Queue

When a player fires a prime shot, the reducer executes all state transitions immediately and synchronously, yielding an immutable result and an ordered event list:

```
Client Input: Fire(cell: (2, 3))
      │
      ▼
[ Pure Reducer (step) ]
      ├─ 1. GameEvent.shotFired(cell: (2, 3), prime: 3)
      ├─ 2. GameEvent.tileDivided(cell: (2, 3), remainingPrime: 5)
      ├─ 3. GameEvent.crystalFormed(cell: (2, 3), prime: 5)
      ├─ 4. GameEvent.crystalPopped(cell: (2, 3), prime: 5, wave: 1)
      ├─ 5. GameEvent.tileDivided(cell: (2, 4), remainingPrime: 2, wave: 1)
      ├─ 6. GameEvent.crystalFormed(cell: (2, 4), prime: 2)
      ├─ 7. GameEvent.crystalPopped(cell: (2, 4), prime: 2, wave: 2)
      └─ 8. GameEvent.scoreAwarded(delta: 120, total: 1450)
      │
      ▼
[ Animation Consumer Queue (UI / Flame) ]
      ├─ Stage 1 (0ms - 100ms): Laser beam from shot queue to (2, 3)
      ├─ Stage 2 (100ms - 180ms): Segment division ripple
      ├─ Stage 3 (180ms - 300ms): Wave 1 Pop (burst particles + neighbor flash)
      ├─ Stage 4 (300ms - 450ms): Wave 2 Pop (secondary particle cascade + haptic tick)
      └─ Stage 5 (450ms): Settle visual state to final GameState
```

If the player turns on **Reduced Motion**, the animation queue collapses elapsed durations to 0ms, instantly displaying the final state without animation lag.

---

## 4. CI/CD Workflow Architecture

```mermaid
flowchart TD
    subgraph CI["CI Pipeline (Push & PR)"]
        A[Git Push / PR] --> B[Lint & Analyze]
        B --> C[Dart Format Check]
        B --> D[very_good_analysis Linter]
        B --> E[Unit & Property Tests]
        E --> F[Coverage Gate >= 90%]
        F --> G[Flutter Debug APK Build]
    end

    subgraph CD["Release Pipeline (Git Tag vX.Y.Z)"]
        H[Push Tag vX.Y.Z] --> I[Validate Tag & semver.py]
        I --> J[Run Full Test Matrix]
        J --> K["Build APKs (Split-per-ABI & Universal)"]
        J --> L[Build Google Play AAB]
        K --> M[apksigner verify]
        L --> M
        M --> N["aapt2 dump badging (Assert NO INTERNET permission)"]
        N --> O[Generate SHA256SUMS]
        O --> P[Generate Changelog with git-cliff]
        P --> Q[Publish GitHub Release & Provenance]
    end
```

---

## 5. Security & Privacy Blueprint

- **Zero Network Permissions**: The `AndroidManifest.xml` must NEVER contain `<uses-permission android:name="android.permission.INTERNET" />`.
- **Zero Third-Party Trackers**: No Firebase, no Google Play Services, no Facebook SDK, no advertising SDKs.
- **Local Persistence**: Player progress and daily puzzle completions are stored encrypted or serialized via `shared_preferences` locally on the device.
