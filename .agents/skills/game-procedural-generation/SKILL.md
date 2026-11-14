---
name: game-procedural-generation
description: "Design and implement deterministic procedural generation algorithms, custom PRNGs (PCG32, SplitMix64), automated witness solvability verification, and difficulty calibration."
risk: safe
source: community
date_added: "2026-11-10"
---

# Game Procedural Generation

Design patterns for creating endless, deterministic, and verifiably solvable puzzle levels using procedural mathematical algorithms.

## Key Principles

1. **Deterministic PRNG Architecture**:
   - Master Seed: A single 64-bit integer seed initializes a `SplitMix64` generator.
   - Independent Streams: `SplitMix64` derives independent `PCG32` generator instances for distinct systems:
     - Stream 0: Board initial layout and tile placement
     - Stream 1: In-game row spawns (Endless mode)
     - Stream 2: Shot queue generation
     - Stream 3: Level modifiers and witness playout
   - Decoupling ensures that tweaking the row spawn logic or shot generator will never alter the initial board layout for any seed.

2. **Verifiable Witness Solvability**:
   - Problem: Procedurally generated puzzle levels may sometimes be mathematically impossible or frustratingly unwinnable.
   - Solution (Witness Generation):
     1. Generate the initial board state from `stage_number` as seed.
     2. Run $K$ automated randomized solving playouts (agents that shoot only at matching tiles).
     3. Keep the shortest winning sequence of shots (the "witness").
     4. Set the level's shot queue to this witness sequence plus a calibrated `slack(stage)` allowance.
     5. Budget = `witness.length + slack`.
   - Result: Every level generated is guaranteed to have at least one verified winning solution.

3. **Difficulty Calibration Knobs**:
   - Monotone pure function: `DifficultyParams forStage(int stage)`
   - Parameters:
     - `activePrimesCount`: Start with $k=3$ ($[2, 3, 5]$), unlocking a new prime roughly every 10 stages.
     - `maxSegments`: Tile segment capacity ($2 \dots 5$).
     - `fillRatio`: Percentage of board cells populated at level start ($0.4 \dots 0.85$).
     - `linkBias`: Probability that a new tile reuses a prime factor from its top or left neighbor (higher bias = more explosive chain reactions; lower bias = harder, more isolated tiles).
     - `shotsSlack`: Extra shots beyond the optimal witness.

4. **Headless Simulation CLI**:
   - Build a standalone CLI (`dart run bin/sim.dart --stages 1..200 --bots random,greedy`).
   - Collect metrics: win rate, average chain length, shots per stage, timeout count.
   - Calibrate difficulty parameters using empirical data rather than guesswork.
