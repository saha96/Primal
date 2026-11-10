# ADR 0001: Flame Engine vs Plain Flutter CustomPainter

## Status
Accepted

## Context
Primal requires high-performance 2D rendering of circular ring tiles, animated particle bursts for crystal pops, shockwaves along grid lines, and subtle camera shake. The rendering solution must run smoothly at 60fps on budget devices and 120fps on high-refresh flagships, without polluting the pure Dart domain logic in `packages/primal_core`.

We evaluated two architectural approaches for the presentation layer:
1. **Plain Flutter `CustomPainter` with `TickerProviderStateMixin`**
2. **Flame Game Engine (2D Canvas Component System)**

## Evaluation Matrix

| Criterion | Plain Flutter `CustomPainter` | Flame Engine (`flame: ^1.18.0`) |
| :--- | :--- | :--- |
| **Separation of Concerns** | High (pure Flutter widgets) | High (isolated within `app/rendering/`) |
| **Particle System** | Manual physics implementation required | Built-in high-performance particle components |
| **Camera & Screen Shake** | Complex manual transform matrices | Built-in `CameraComponent` and `Viewfinder` effects |
| **Animation Choreography** | Cumbersome with multiple `AnimationController`s | Clean sequential event consumer queue (`update(dt)`) |
| **Binary Size Overhead** | 0 KB extra | ~850 KB extra (negligible) |
| **60/120fps Stability** | High, but requires manual dirty-rect caching | High, optimized continuous canvas game loop |

## Decision
We adopt **Flame Engine** for the `app/` presentation layer. 

### Invariants:
1. `packages/primal_core` remains 100% pure Dart with ZERO Flutter or Flame imports.
2. The Flame game instance is strictly an event consumer: it reads immutable `GameState` snapshots and animates sequential `GameEvent` waves without ever calculating game state transitions.
