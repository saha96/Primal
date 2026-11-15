# 🤖 AI Agent Engineering Manual & Repository Guide for Primal

> **Repository**: `saha96/Primal` (Private)  
> **Status**: v0.3.0 (Phase 2 Retention & Endless 2.0 Complete)  
> **Primary Technology**: Pure Dart (`primal_core`) + Flutter (`app`)  
> **Core Genre**: Deterministic Bubble Shooter / 2048 hybrid with Prime Factorization Chains.

---

## 🧭 1. Repository Purpose & Architecture

This repository is **completely self-contained**. Any AI coding assistant (Antigravity, Claude Code, Cursor, Codex, Gemini) working on this project must rely **exclusively on the contents of this repository**. All required architectural specifications, design references, peer reviews, roadmaps, and specialized skills are bundled directly inside.

### 📁 Directory Layout

```
Primal/
├── .agents/
│   └── skills/                  # Bundled, agent-executable specialized skills
│       ├── flutter-expert/      # Flutter 3.50+ architecture, Riverpod, widgets, UI testing
│       ├── dart-pro/            # Dart 3.x modern patterns, records, sealed classes, pure domain
│       ├── clean-code/          # Robert C. Martin principles, readability, refactoring
│       ├── design-system/       # Visual hierarchy, token architecture, motion timing
│       ├── ui-ux-pro-max/       # World-class mobile UI/UX, Bento Grid, micro-interactions
│       ├── ui-ux-designer/      # UX wireframing, color theory, accessibility
│       ├── android-ci-cd-release/# Keystore signing, aapt2 checks, GitHub release automation
│       ├── github-actions-cicd/ # CI/CD workflows, build matrix, release pipelines
│       ├── github-pr-flow/      # Clean branch management, atomic commits
│       ├── github-cli/          # gh command-line patterns
│       ├── git-workflow/        # Conventional Commits, branch isolation
│       ├── flame-game-patterns/ # Canvas rendering, particle emitters, decoupled game loops
│       └── game-procedural-generation/ # PCG32, SplitMix64, witness solvability verification
├── packages/
│   └── primal_core/             # Pure Dart domain & deterministic simulation engine
│       ├── lib/src/
│       │   ├── domain/          # GameState, Tile, PrimePool, Action, GameEvent
│       │   ├── engine/          # Reducer (step function), FIFO chain resolution
│       │   ├── rng/             # SplitMix64 & PCG32 deterministic PRNG
│       │   └── generator/       # Stage generator, endless bag, witness solver
│       ├── bin/sim.dart         # Headless Monte-Carlo simulation runner
│       └── test/                # Unit test suites (38/38 passing)
├── app/                         # Flutter multiplatform application
│   ├── lib/src/
│   │   ├── controllers/         # GameController, Riverpod state notifiers
│   │   ├── ui/
│   │   │   ├── components/      # Board, action bar, saga map, dialogs, overlays
│   │   │   ├── painters/        # Canvas tile painter (pips/shapes), shot orbs
│   │   │   └── screens/         # PrimalGameScreen
│   │   ├── audio/               # Procedural audio & haptic crescendo
│   │   └── telemetry/           # Offline-first funnel event logger
│   └── test/                    # Widget and integration test suites (23/23 passing)
├── docs/                        # Complete project documentation & feedback
│   ├── design/                  # UI references, mockups, Bento Grid visual targets
│   ├── feedback/                # Peer reviews (Claude Sonnet & Gemini Argon critiques)
│   ├── roadmap/                 # Original & Commercial lean roadmaps
│   └── PROJECT_PITCH.md         # Original pitch and vision statement
├── assets/                      # Application assets (graphics, raw artwork, icons)
├── tools/                       # SemVer verification script (`semver.py`)
├── .github/workflows/           # CI (`ci.yml`) and automated release (`release.yml`)
├── AGENTS.md                    # This master instruction manual
├── PRODUCT_ROADMAP.md           # 24-feature lean commercial roadmap (Phases 1, 2, 3)
└── README.md                    # Repository README
```

---

## 🛡️ 2. Architectural Invariants (Zero-Tolerance Rules)

Every agent modifying this repository must strictly adhere to these 6 immutable rules:

1. **Zero Flutter in Domain Core (`packages/primal_core`)**:
   - `primal_core` must NEVER import `package:flutter` or `dart:ui`. It must compile and run on headless standalone Dart SDK (`dart test`, `dart run bin/sim.dart`).
2. **Pure Reducer State Machine**:
   - Game logic is 100% deterministic and pure:
     ```dart
     StepResult step(GameState state, Action action)
     ```
     Returning a new immutable `GameState` and an ordered `List<GameEvent>`.
3. **Zero Network Permissions (`android.permission.INTERNET` Forbidden)**:
   - The game is completely offline-first. No tracking SDKs, no ad SDKs making external calls, no telemetry sent across the wire.
   - The release pipeline enforces this with:
     ```bash
     aapt2 dump badging "$apk" | grep -i "android.permission.INTERNET" # MUST BE EMPTY
     ```
4. **Deterministic PRNG Streams**:
   - All random generation (initial boards, row drops, shot queues) must use `SplitMix64` and `PCG32` seeds. Modifying one subsystem's PRNG must not alter another.
5. **Cascade Timing Invariant**:
   - When a shot is fired, the shot impact and target reduction must finish animating BEFORE the 4-connected contagion wave begins propagating to neighbor tiles. Never pop neighbors simultaneously with the impact shot.
6. **Cognitive Accessibility (Pip/Shape Tile Visuals)**:
   - Numerical integers are secondary. Prime factors must be rendered as colored geometric shapes (2: Cyan Circle, 3: Purple Triangle, 5: Gold Square, 7: Ruby Diamond).

---

## 🛠️ 3. Verification & Build Commands

Before committing any change, run this complete verification suite:

```bash
# 1. Verify Core Domain Engine
cd packages/primal_core
dart analyze --fatal-infos
dart test --coverage
dart run bin/sim.dart --stages 1..50 --bots random,greedy
cd ../..

# 2. Verify Flutter Presentation & UI
cd app
flutter analyze
flutter test
cd ..

# 3. Format all code according to standard
dart format --set-exit-if-changed .

# 4. Validate SemVer Tagging (when tagging)
python tools/semver.py v0.2.0
```

To run and preview the application locally:
- Windows Desktop: `.\run_windows.bat`
- Chrome Web: `.\run_web.bat`

---

## 🎨 4. Design System & UI/UX Standards

- **Visual Target**: **Cosmic Bento Grid** paradigm (reconciled per [ADR 0003](docs/adr/0003-visual-style.md)):
  - **Structural Shell (Bento Grid)**: Modular cards (`PrimalSpacing.radiusMd`/`radiusLg`), discrete capsules (Level, Moves, Queue dock, Scorecard), centralized tokens, and zero text walls.
  - **Game Entities (3D Glassmorphism)**: Tangible 3D glossy spheres (prime crystals) and segmented beveled torus rings (composite factors) with radial specular lighting and chromatic halos.
- **Color Palette & Canonical Shapes**:
  - Cosmic Navy / Deep Slate: `#070B1A` / `#0D1127` / `#161B33`
  - Prime 2 (Cyan): `#00E5FF` (Circle $\bigcirc$)
  - Prime 3 (Purple/Magenta): `#D500F9` (Triangle $\triangle$)
  - Prime 5 (Solar Amber/Gold): `#FFAB00` (Square $\square$)
  - Prime 7 (Ruby Red): `#FF1744` (Diamond $\lozenge$)
  - Prime 11+ (Amethyst): `#E040FB` (5-Pointed Star $\star$)
  - Prism Wildcard: Iridescent multi-color star `✦` (`#FFD700` + rainbow aura)
- **Touch & Accessibility**:
  - Minimum touch target: $\ge 48\times 48\text{dp}$ on all interactive controls (`BottomActionBar`, `TopChromeBar`, `NextShotsPanel`, `StageSelectScreen`).
  - Full RTL (`Directionality.of(context)`) and localization (`.arb` files) for English and Persian (`fa`).
  - Colorblind accessibility: non-matching tiles feature tactile diagonal hatch lines in addition to dimming.
  - Reduced Motion: complete zero-duration animations (`Duration.zero`) and bypass of particle VFX.
  - All interactive buttons and tiles include descriptive `Semantics` and `Tooltip`.

---

## 🚀 5. Product Roadmap & Phased Execution

The commercial product strategy is detailed in `PRODUCT_ROADMAP.md` and `docs/roadmap/COMMERCIAL_ROADMAP.md`.

### ✅ Phase 1: MVP Soft Launch (Completed in v0.2.0)
- [x] Pip & Shape Tile Visuals (Circle, Triangle, Square, Diamond).
- [x] Hold / Tactical Swap Slot for shots.
- [x] Divine Sledgehammer Booster & Undo.
- [x] Obstacles: Ice Shields (2-hit frost) & Stone Blockers (blast-destroyed).
- [x] Prism Wildcard Orb.
- [x] Ghost-Finger Interactive FTUE (Stages 1-3) & Spotlight.
- [x] Game Juice Pack (Micro screen-shake, rising 3D floating scores, haptic feedback).
- [x] Primal Rush Sugar-Crush victory finale with golden coin fireworks.
- [x] 2D Linear Saga Map (50 levels) with Star Chest milestones.
- [x] Second Chance Dialog (+5 moves) & 5-lives pacing system.
- [x] Offline Funnel Telemetry service.

### ✅ Phase 2: Retention, Endless 2.0 & Solver (Completed in v0.3.0)
- [x] **Endless 2.0 Fair-Row Engine**:
  - Demand-weighted prime bags: $\text{Weight}(p) = \sum_{\text{tiles}} \text{count}(p)$.
  - Horizontal & vertical synergy generation ($\text{synergy} = 0.50 \to 0.60$).
  - Bounded lookahead (depth 3) with up to 12 rerolls to guarantee solvable chains and prevent stalls.
- [x] **Neon Fever Overdrive (Scoring Rush)**:
  - Combo meter charging during chains; at 100% triggers neon night rush with $2\times$ score multiplier (zero contagion rule distortion).
  - Visuals: Electrified neon pulsing banner, charge meter, and haptic crescendo.
- [x] **The Prime Codex (Lore & Collectibles)**:
  - Discovery handbook (`CodexDialog`) unlocking 25 mathematical factor decompositions, geometric pip artwork, lore quotes, and coin rewards.
- [x] **Win-Streak Fire Bonus**:
  - Consecutive stage victories grant starting boosters (🔥 Streak x2: +2 moves, 🔥 Streak x3+: free starting Prism Wildcard orb).
- [x] **Cascade Domino Highlight & Replay Card**:
  - `CascadeReplayDialog` visualizing peak cascade waves, domino skyline breakdown, and shareable highlights.
- [x] **Headless CI Solver Certification Tool (`bin/solver.dart`)**:
  - Standalone Dart CLI certifying 100% campaign level winnability and calculating par moves (50/50 stages verified in 979ms).
- [x] **Robust Offline Player Profile & Persistence**:
  - `PlayerProfile` managing local progression, coins, star ratings, codex discoveries, and streak without external dependencies.

### 🟣 Phase 3: Scale & LiveOps
- Weekly Mutation Challenges, Sparky Mascot Companion, Sky Journey Season Pass, Sawtooth Pity Assist, 2-Stem Interactive Audio.

---

## 🤝 6. Conventional Commits & Quality Gates

All commits must follow Conventional Commits:
- `feat(core): ...`, `feat(app): ...`
- `fix(engine): ...`, `fix(ui): ...`
- `test(core): ...`, `test(app): ...`
- `docs: ...`, `style: ...`, `refactor: ...`

Before publishing a release tag (`vX.Y.Z`):
- Ensure `pubspec.yaml` in both `packages/primal_core` and `app` reflect the new version.
- Validate with `python tools/semver.py vX.Y.Z`.
- The repository must remain **PRIVATE**.
