# 🔮 Primal: Factor Chain

<p align="center">
  <img src="assets/branding/primal_logo.png" alt="Primal: Factor Chain Logo" width="160" />
</p>

<p align="center">
  <strong>Offline, Deterministic Android Puzzle Game with Prime Factorization Chains & Procedural Witness Solvability</strong>
</p>

<p align="center">
  <a href="https://github.com/saha96/Primal/actions"><img src="https://img.shields.io/github/actions/workflow/status/saha96/Primal/ci.yml?branch=master&label=CI&logo=github" alt="CI Status" /></a>
  <img src="https://img.shields.io/badge/Dart-3.x-blue?logo=dart" alt="Dart Version" />
  <img src="https://img.shields.io/badge/Flutter-Pinned-02569B?logo=flutter" alt="Flutter Version" />
  <img src="https://img.shields.io/badge/License-Apache_2.0-green.svg" alt="Apache 2.0" />
  <img src="https://img.shields.io/badge/Internet_Permission-NONE-brightgreen" alt="No Internet Permission" />
</p>

---

## 📖 Overview

**Primal (subtitle: Factor Chain)** is an offline, single-player deterministic puzzle game built from the ground up for Android. It has **no accounts, no network access, no ads, and no analytics**.

The player never needs to calculate math: numbers are visually depicted as vibrant, colorblind-safe colored ring segments (one segment per prime factor). Under the surface, the gameplay models the Fundamental Theorem of Arithmetic and divisibility. An optional "Math Mode" overlay displays the underlying integer product on each tile.

### Core Goals
- **Instantly Understandable**: Tactile, visual arc rings that pop and chain.
- **Satisfying Chain Reactions**: Dropping a tile to 1 segment turns it into a prime crystal that explodes, dividing neighboring tiles containing that prime factor in sequential FIFO waves.
- **Effectively Infinite Content**: Seeded procedural generation where every level is verified by an automated witness solver before being presented to the player.
- **Offline Daily Shared Challenge**: A daily puzzle deterministically seeded by the UTC date, playable anywhere without servers and shareable as an emoji grid.

---

## 🏛️ Architecture

The repository enforces strict separation of concerns via a monorepo workspace:

```
Primal/
├── packages/
│   └── primal_core/             # Pure Dart domain logic (ZERO Flutter imports)
│       ├── lib/src/             # Models, Reducer, PCG32 PRNG, Chain Engine, Generator
│       ├── test/                # Unit tests, property tests, golden PRNG vectors
│       └── bin/sim.dart         # Headless Monte Carlo simulation CLI
├── app/                         # Flutter presentation layer
│       ├── lib/                 # Riverpod state, animation queue, Flame canvas UI
│       └── test/                # Widget tests, golden tests
├── tools/
│   └── semver.py                # Strict SemVer parser and versionCode generator
├── .github/
│   └── workflows/
│       ├── ci.yml               # Format, analyze, test, and debug APK build
│       └── release.yml          # Automated signed release pipeline with aapt2 checks
├── docs/
│   ├── ARCHITECTURE.md          # In-depth architectural blueprint and event models
│   ├── GAME_RULES.md            # Normative rules and worked mathematical examples
│   ├── RELEASING.md             # Keystore setup and deployment instructions
│   └── ASSETS.md                # CC0 / CC-BY asset attributions
├── AI_SKILLS_GUIDE.md           # AI assistant guidelines for skill usage
├── LICENSE                      # Apache-2.0 License
└── README.md
```

---

## 🎮 How to Play (Summary)

1. **The Board**: A 6x8 grid of multi-segment tiles. Each segment corresponds to a prime factor ($2, 3, 5, 7, 11, \dots$).
2. **The Shot**: You fire a prime number from your queue at a target tile.
   - **Hit**: If the tile contains the prime, it divides (removes one segment).
   - **Crystal Transformation**: If a tile drops to exactly 1 segment, it transforms into an unstable prime crystal.
   - **Wave Explosion**: The crystal pops and triggers a chain reaction, dividing all 4-connected neighbors that share that prime!
3. **Win Conditions**:
   - **Levels Mode**: Clear the entire board within the verified shot budget.
   - **Endless Mode**: Clear tiles before the incoming row pressure pushes any tile past the bottom row.
   - **Daily Mode**: Compete against the world with the same daily UTC seed.

---

## 📄 License

- Code: [Apache 2.0](LICENSE)
- Assets: CC0 / CC-BY
