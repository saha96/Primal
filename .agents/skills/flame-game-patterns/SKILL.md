---
name: flame-game-patterns
description: "Master Flame 2D game engine patterns: Flame Component System (FCS), custom particle emitters, arc segment rendering, and decoupled event-driven game loops."
risk: safe
source: community
date_added: "2026-11-10"
---

# Flame Game Patterns

Architectural patterns for developing 2D mobile puzzle and arcade games using the Flame Engine in Flutter.

## Architectural Guidelines

1. **Component Hierarchy & FCS (Flame Component System)**:
   - Root `FlameGame` manages camera, viewport sizing, and root world components.
   - Use `World` and `CameraComponent` (Flame 1.8+) for resolution-independent coordinate spaces.
   - Decompose game entities into modular components (`TileComponent`, `BoardComponent`, `ParticleEffectComponent`).

2. **Decoupled Game Loop & Event Queues**:
   - The Flame game loop (`update(dt)`) should NOT directly execute game rules.
   - Game logic is evaluated instantly in the pure reducer. The reducer outputs an ordered stream of `GameEvent` objects (`Shot`, `Divide`, `Pop`, `RowSpawn`).
   - The Flame component maintains an `AnimationQueue` that consumes these events in sequential waves, animating pops, shockwaves, and falling tiles at the desired visual pace.
   - If animations are interrupted or cancelled (e.g. reduced-motion mode), state remains 100% synchronized because visual state is purely an interpolation of model state.

3. **High-Performance Canvas Rendering**:
   - For circular ring tiles (arc segments per prime factor), use pre-calculated `Path` objects and reusable `Paint` instances.
   - Cache static visual elements into `Picture` or offscreen layers where appropriate.
   - Avoid allocating `Paint`, `Path`, or `Rect` inside `render(Canvas canvas)` methods to eliminate garbage collection pauses.

4. **Particle Effects & Screen Shake**:
   - Chain reactions trigger burst particles (`AcceleratedParticle`, `CircleParticle`) with colors matching the popped prime crystal.
   - Multi-wave chains trigger subtle camera shake with dampening:
     ```dart
     camera.viewfinder.add(MoveEffect.by(Vector2(2, 2), EffectController(duration: 0.1, alternate: true)));
     ```
   - Respect user settings: disable particles and camera shake when reduced motion is toggled.
