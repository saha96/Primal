# 🔮 Primal: Factor Chain

<p align="center">
  <img src="assets/branding/primal_logo.png" alt="Primal: Factor Chain Logo" width="180" style="border-radius: 36px; box-shadow: 0 12px 32px rgba(0,0,0,0.6);" />
</p>

<p align="center">
  <strong>Offline, Deterministic Android & Multiplatform Puzzle Game based on the Fundamental Theorem of Arithmetic</strong>
</p>

<p align="center">
  <a href="https://github.com/saha96/Primal/actions"><img src="https://img.shields.io/github/actions/workflow/status/saha96/Primal/ci.yml?branch=master&label=CI&logo=github" alt="CI Status" /></a>
  <img src="https://img.shields.io/badge/Dart-3.x-blue?logo=dart" alt="Dart Version" />
  <img src="https://img.shields.io/badge/Flutter-Pinned-02569B?logo=flutter" alt="Flutter Version" />
  <img src="https://img.shields.io/badge/Platforms-Android%20%7C%20Windows%20%7C%20Web-success" alt="Platforms" />
  <img src="https://img.shields.io/badge/Internet_Permission-NONE-brightgreen" alt="No Internet Permission" />
  <img src="https://img.shields.io/badge/License-Apache_2.0-green.svg" alt="Apache 2.0" />
</p>

---

<p align="center">
  <img src="assets/branding/fantasy_paradise_bg.jpg" alt="Primal Fantasy Paradise Sky World" width="100%" style="border-radius: 16px; box-shadow: 0 8px 24px rgba(0,0,0,0.5);" />
</p>

---

## 🌟 Overview

**Primal: Factor Chain** is a tactile, visually stunning casual puzzle game where math disappears into pure sensory chain reactions. 

Beneath the luscious 3D crystal spheres and beveled rings lies a pure mathematical simulation of the **Fundamental Theorem of Arithmetic**: every composite tile on the board is uniquely factored into prime building blocks. When an armed prime shot strikes a matching composite tile, it divides that factor out. When a tile collapses down to a single remaining prime factor, it turns into an unstable **Solid Crystal** that detonates and **radiates its survivor prime** into neighboring tiles!

* **Zero Internet Permissions**: Completely offline. No tracking, no ads, no cloud logins, no telemetry.
* **100% Deterministic Engine**: Pure state machine backed by PCG32 PRNG. Every move, cascade, and replay is byte-for-byte reproducible.
* **Guaranteed Solvability**: Every procedural level is pre-solved and verified by an automated backtracking witness solver before being presented to the player.

---

## 💎 The Visual & Mathematical Grammar

| Element | Visual Appearance | Mathematical Meaning | Behavior |
|---|---|---|---|
| **Prime Crystal** | Glossy 3D Marble Sphere | Prime number ($2, 3, 5, 7, 11, \dots$) | Ready to burst; emits its prime factor upon detonation |
| **Composite Tile** | 3D Beveled Torus Ring | Product of prime factors (e.g. $6 = 2 \times 3$) | Divides upon impact; non-matching factors survive |
| **Survivor Radiation** | Shockwave + Contagion Beam | Remainder factor after division ($6 \div 2 = 3$) | Emits leftover prime $3$ to 4-connected neighbors |
| **Chord Wave** | Harmonious Chord Chime | Multiple distinct primes popping in 1 wave | Triggers score multiplier ($1.5\times$, $2.0\times$) |

---

## 🎮 Game Modes

### 1. 🏰 Level Progression Mode
* **Handcrafted Onboarding (Stages 1–5)**: Teaches the entire domino chain reaction without a single word of tutorial text.
* **Procedural Campaigns (Stages 6+)**: Infinite verified solvable levels with dynamic 3-star ratings and progression keys.

### 2. 📅 Daily UTC Challenge
* Seeded globally by the current UTC calendar date.
* Every player in the world plays the identical puzzle each day.
* Strict quota of **3 Undos** with offline shareable emoji skyline report (`ACTION_SEND`).

### 3. ♾️ Endless Survival Mode
* Dynamic, intelligent multi-row wave generator: clearing the board triggers rewarding wave milestones with bonus scores.
* **Fair Queue Guarantor**: Automatically cleanses orphaned shots so the player never encounters an impossible dead-end.
* **OVERDRIVE Mechanic**: Cascades of 3+ waves freeze the row countdown timer!

---

## 🚀 Running & Testing on Your Machine

### 💻 Windows Native Simulation (Instant Desktop App)
Double-click `run_windows.bat` or run:
```powershell
.\run_windows.bat
```
Or directly execute the pre-built Windows runner:
```powershell
app\build\windows\x64\runner\Debug\primal_app.exe
```

### 🌐 Web Browser (Microsoft Edge / Chrome)
Double-click `run_web.bat` or run:
```powershell
.\run_web.bat
```

### 📱 Android Build & Installation
```powershell
cd app
flutter build apk --release
```

---

## 🏛️ Architecture & Monorepo Structure

```
Primal/
├── packages/
│   └── primal_core/             # Pure Dart domain simulation (ZERO Flutter dependencies)
│       ├── lib/src/engine/      # Normative Reducer, State Machine, Action resolution
│       ├── lib/src/model/       # Board, Tile, GameState, GameEvent models
│       ├── lib/src/prng/        # PCG32, SplitMix64, FairShotGenerator
│       ├── lib/src/procedural/  # LevelBuilder, WitnessSolver, Intelligent Endless Wave Spawner
│       └── test/                # 33/33 Unit & Property invariant test suite
├── app/                         # Flutter Presentation Layer
│       ├── lib/src/ui/          # 3D TilePainter, FantasyLandscapePainter, BoardVfxManager
│       ├── lib/src/theme/       # PrimalColors, PrimalTypography, PrimalTheme
│       ├── assets/images/       # App logo, fantasy paradise artwork background
│       └── test/                # 19/19 Widget and UI component test suite
├── tools/
│   ├── process_icons.py         # Multi-platform icon generator & density scaler
│   └── semver.py                # SemVer validator and release versioning parser
├── run_windows.bat              # One-click Windows native simulator launcher
├── run_web.bat                  # One-click Web browser launcher
└── README.md
```

---

## 🧪 Automated Test Verification

* **Core Engine**: `cd packages/primal_core && dart test` (51 passing tests)
* **Application & UI**: `cd app && flutter test` (41 passing tests)
* **Linter & Static Analysis**: `flutter analyze` (0 errors, 0 warnings)

---

## 📄 License

- **Code**: [Apache 2.0](LICENSE)
- **Visual Assets**: Copyright &copy; 2026 Primal Project contributors.
