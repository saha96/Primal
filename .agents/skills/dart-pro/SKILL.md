---
name: dart-pro
description: "Master Dart 3.x with modern patterns: records, pattern matching, sealed classes, class modifiers, isolates, custom PRNGs, and zero-framework pure domain modeling."
risk: safe
source: community
date_added: "2026-11-10"
---

# Dart Pro

Comprehensive guide for writing production-grade, highly performant, and memory-safe Dart 3.x code.

## Core Directives

1. **Pure Domain Isolation**:
   - `packages/*_core` must NEVER import `flutter/*` or any UI framework.
   - Domain models, state reducers, and mathematics must be 100% pure Dart, run on standard VM/AOT, and execute in under 1ms.

2. **Modern Dart 3.x Language Features**:
   - **Pattern Matching & Destructuring**: Use pattern matching for state transitions, actions, and tuple returns.
   - **Records**: Use typed records `(int, int)` instead of ad-hoc pair/tuple classes.
   - **Sealed Classes & Exhaustive Switches**: Model domain events and actions with `sealed class Action` and `sealed class GameEvent`. The Dart compiler guarantees exhaustive handling without `default:` fallbacks.
   - **Class Modifiers**: Use `final`, `interface`, `base`, and `sealed` to strictly control subtyping and inheritance boundaries.

3. **Concurrency & Isolates**:
   - Heavy computation (level generation, witness solver search, Monte Carlo simulations) MUST be dispatched to background isolates via `Isolate.run()` to prevent UI thread frame drops.
   - Avoid mutable shared memory across isolates; transfer immutable data models.

4. **Deterministic Mathematics & RNG**:
   - Never use `dart:math.Random` for gameplay logic or procedural seeds.
   - Implement deterministic PRNGs (PCG32, SplitMix64) directly with 32-bit/64-bit integer bitwise operations, explicitly guarded with `& 0xFFFFFFFF` / `BigInt` for cross-platform 32-bit and 64-bit integer consistency.
   - Pin exact sequences with golden test vectors.

5. **Testing & Invariant Verification**:
   - Use table-driven unit tests.
   - Use property-based tests across 1,000+ seeds to ensure mathematical invariants (e.g. unique prime factorization, tile segment counts at rest >= 2).
