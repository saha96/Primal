# 🏛️ Primal: Architecture & System Design Document

> **Document Version:** 2.0.0 (Enhanced Sensory & Prime Dominoes Architecture)  
> **Package Identifier:** `io.github.primalgame.factorchain`  
> **Status:** Ratified Normative Specification  

---

## 1. System Topology & Monorepo Boundaries

Primal is architected as a strict multi-package Dart/Flutter monorepo:

```
Primal/
├── packages/
│   └── primal_core/             # PURE Dart domain & simulation engine (ZERO Flutter/UI imports)
│       ├── lib/
│       │   ├── primal_core.dart # Public API barrel export
│       │   └── src/
│       │       ├── model/       # Immutable models (Tile, Board, GameState, Actions, Events)
│       │       ├── engine/      # Pure reducer: step(state, action) -> StepResult
│       │       ├── prng/        # PCG32 + SplitMix64 deterministic PRNG streams
│       │       ├── procedural/  # Seeded generator, linkBias dominoes, witness solver
│       │       ├── share/       # Offline Daily Skyline & Fingerprint text generators
│       │       └── serialization/# State hashing and Base32 verifiable replay codec
│       ├── test/                # Table-driven unit tests, 1000-seed property tests
│       └── bin/sim.dart         # Headless Monte Carlo simulation CLI for bot calibration
│
├── app/                         # Flutter Presentation & Sensory Engine
│   ├── lib/
│   │   ├── main.dart            # Flutter entry point & Riverpod Scope
│   │   ├── providers/           # App settings, statistics, audio & haptics state
│   │   ├── presentation/        # Screens (GameScreen, LevelSelect, DailyScreen, Settings)
│   │   ├── rendering/           # Flame / CustomPainter Canvas arc-ring renderer
│   │   ├── animation/           # 1/16 Quantized Sequential Event Consumer Queue
│   │   ├── audio/               # Harmonic overtone synthesizer & low-latency sound pool
│   │   ├── haptics/             # VibrationEffect.Composition multi-wave tactile driver
│   │   └── l10n/                # Native ARB localization (English & Persian RTL)
│   └── test/                    # Widget tests, smoke tests, and golden tests
│
├── tools/
│   ├── semver.py                # Strict SemVer parser and versionCode generator
│   └── test_semver.py           # Unit tests for semver tool
│
├── .github/
│   ├── workflows/
│   │   ├── ci.yml               # Format, analyze, test, and debug APK build
│   │   └── release.yml          # Automated signed release pipeline (Split APKs, AAB)
│   └── dependabot.yml           # Automated dependency update configuration
│
└── docs/                        # Normative specifications, rules, and ADRs
```

### Inviolable Architectural Boundaries
1. **Zero Flutter in Core:** `packages/primal_core` must never import `dart:ui` or `package:flutter`. It must run on any pure Dart VM, CLI, or test runner.
2. **Deterministic Snapshot Reducer:** Gameplay transitions happen solely through a pure function:
   $$\text{step}(\text{GameState}, \text{Action}) \to \text{StepResult}(\text{nextState}, \text{List}\langle\text{GameEvent}\rangle)$$
   Waves resolve against frozen board snapshots with strict $N \to E \to S \to W$ neighbor checks.
3. **Decoupled Animation & Sensory Pipeline:** The UI, audio, and haptics are pure projections of the emitted `List<GameEvent>`. Visual animations NEVER gate or alter simulation outcomes.

---

## 2. Visual & Cognitive Grammar (The "First 5 Seconds")

To ensure instant comprehension without text tutorials:
* **Disc vs. Ring Grammar:**
  * **Solid Disc:** Prime number = Ammo / Crystal.
  * **Hollow Ring:** Composite number = Target Tile.
* **Synchrony Affordance:**
  * The armed shot's matching segments gently pulse across the board at the stage's BPM tempo.
  * Non-matching tiles dim to $60\%$ opacity. Things that pulse together belong together.
* **Survivor Bloom Animation:**
  * When a hit leaves 1 segment, that arc expands into a full solid disc ($80\text{ ms}$, slight overshoot), trembles ($100\text{ ms}$), then detonates. The eye naturally tracks the surviving color as it radiates.
* **Telegraph Before Effect:**
  * Matching arcs in neighboring tiles brighten and lean $4^\circ$ toward the detonating crystal $60\text{ ms}$ before splitting.
* **Quantized Visual Pacing:**
  * $50\text{ ms}$ hit-stop on impact.
  * $110\text{–}125\text{ ms}$ step between waves (synchronized with the music grid).

---

## 3. Sensory Architecture: Harmonic Overtones & Haptics

### 3.1 Harmonic Series Audio System
Instead of arbitrary pentatonic pitches, Primal uses the **Harmonic Overtone Series**, where prime factors directly correspond to acoustic overtones:

| Prime Factor | Harmonic Interval | Cents | Musical Character |
| :---: | :---: | :---: | :--- |
| **2** | Octave ($2/1$) | 1200 | Grounding, tonal home, stable |
| **3** | Perfect Fifth ($3/2$) | 702 | Bright, resonant, open |
| **5** | Major Third ($5/4$) | 386 | Warm, sweet, melodic |
| **7** | Harmonic Seventh ($7/4$) | 969 | Soulful, bluesy, mysterious |
| **11** | Neutral Eleventh ($11/8$) | 551 | Shimmering, ethereal |
| **13** | Neutral Sixth ($13/8$) | 841 | Exotic, tension |

* Combinations of 2, 3, and 5 form consonant triads. Early levels naturally sound melodious.
* **Chord Waves:** When multiple crystals pop in the same wave, their pitches play as a simultaneous chord.
* **Tonal Center:** The level's root note is determined by the stage seed.

### 3.2 Rhythm Quantization Grid
* Game engine tempo: $96\text{–}128\text{ BPM}$ (default $120\text{ BPM} \to 125\text{ ms}$ per sixteenth-note).
* Waves $1\text{–}5$ execute exactly on the $1/16$ grid.
* Cascades of wave $\ge 6$ compress to $1/32$ notes, creating an exhilarating rolling crescendo.

### 3.3 Tactile Haptic System
* Implemented via Android `VibrationEffect.Composition` (API 30+) with waveform fallback:
  * **Shot Fired:** `PRIMITIVE_LOW_TICK` (intensity 0.4).
  * **Hit & Divide:** `PRIMITIVE_TICK` (intensity 0.6).
  * **Crystal Bloom:** `PRIMITIVE_QUICK_RISE` (intensity 0.5).
  * **Wave Cascade:** One crescendo pulse per wave ($0.4 \to 1.0$), avoiding muddy continuous vibration. Capped at $600\text{ ms}$ max duration per cascade.
* **Accessibility:** "Reduced Effects" and "Haptic Intensity" toggles in Settings.

---

## 4. Viral Loops & Client-Only Offline Distribution

Because Primal declares zero network permissions, virality is driven by player-shared text and verifiable hashes:

### 4.1 Daily Puzzle Skyline Share Text
Generated via Android `ACTION_SEND`:
```
PRIMAL Daily #318 · 8/9 shots · peak ⛓️9
▁▃▂▅▁▇▄█
Cleared ✅ · streak 🔥14
```
Each vertical bar represents the cascade wave depth triggered by each budgeted shot.

### 4.2 Fingerprint Board Graphic
An opt-in spoiler-free visual map of the player's peak chain on the $6 \times 8$ grid, color-coded by wave depth:
```
⬛⬛⬛🟦⬛⬛
⬛🟦🟩🟩⬛⬛
⬛⬛🟩🟨🟨⬛
⬛⬛⬛🟨🟧⬛
⬛⬛🟦🟧🟧🟥
⬛⬛🟦⬛⬛🟥
⬛⬛⬛⬛⬛🟥
⬛⬛⬛⬛⬛⬛
```

### 4.3 Verifiable Offline Replays
* Replay format: `[Seed: 32-bit][MoveCount: 8-bit][Packed Moves: 6-bit per cell]` encoded into a compact Base32 string (e.g., `K7QM-2X9D-4F2A`).
* The engine simulates the replay locally to verify the exact final score and state hash. Speedrun communities and friends can paste codes to challenge each other offline!

---

## 5. Security & Privacy Invariants

* **Zero Internet Permissions:** `android.permission.INTERNET` is strictly forbidden and actively verified by `aapt2` in CI/CD.
* **Zero Third-Party SDKs:** No ads, analytics, tracking, or proprietary Google services.
* **Local Persistence:** Settings and progress are kept strictly on-device.
