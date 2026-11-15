# ADR 0003: Reconciling Bento Grid Structure with Cosmic 3D Fantasy Presentation

## Status
Accepted

## Context
In `AGENTS.md` §4, the visual target was specified as a "Bento Grid modern aesthetic". Concurrently, user feedback and the implemented presentation layer (`tile_painter.dart`, `game_board_view.dart`, `fantasy_landscape_painter.dart`) developed a rich "3D Fantasy / Cosmic Glassmorphism" look with spheres, toroidal segmented factor rings, specular highlights, and celestial particle effects.

The UI/UX design critique (`docs/feedback/cline-ui-design-critique.md` §2.3) identified an apparent conceptual tension between "Bento Grid" (associated with flat modular Silicon Valley UI) and "3D Fantasy Glassmorphism" (associated with tactile game juice and immersive fantasy casual games).

We needed an explicit architectural decision to align documentation, code invariants, and future feature implementations.

## Architectural Decision: "Cosmic Bento Grid"

We adopt a **Cosmic Bento Grid** visual architecture that harmonizes structured modular hierarchy with tactile game juice:

1. **Structural Containers (Bento Grid)**:
   - The HUD, action bars, scorecards, queue docks, settings sheets, and dialogs strictly follow Bento Grid principles: modular rounded cards (`PrimalSpacing.radiusMd`, `radiusLg`), clear content grouping, discrete capsules/pills (Level, Moves, Booster docks), and clean typographic hierarchy.
   - Elimination of text walls: compact semantic badges, icon-accompanied values, and clear spatial compartments.
   - Responsive layout adapting from 3-column desktop/tablet docks to modular vertical stacks on mobile.

2. **Interactive Gameplay Layer (Tactile 3D Glassmorphism)**:
   - Inside the game board grid cells, tiles are treated as tangible mathematical gems and crystals rather than flat icons.
   - Prime tiles render as glossy 3D spheres with specular reflections and soft shadow offsets.
   - Composite factor tiles render as segmented beveled torus rings.
   - Non-matching tiles feature tactile dimming and high-contrast diagonal hatch lines for universal colorblind accessibility.

3. **Canonical Color and Geometric Palette (AGENTS.md §4 Authority)**:
   - Prime 2: `#00E5FF` (Cyan) · Circle $\bigcirc$
   - Prime 3: `#D500F9` (Magenta/Purple) · Triangle $\triangle$
   - Prime 5: `#FFAB00` (Solar Amber/Gold) · Square $\square$
   - Prime 7: `#FF1744` (Ruby Red) · Diamond $\lozenge$
   - Prime 11+: `#E040FB` (Amethyst) · 5-Pointed Star $\star$
   - Wildcard: `#FFD700` · Iridescent Aurora Star $\star$

4. **Accessibility & Reduced Motion**:
   - Every interactive control guarantees a minimum $\ge 48\times 48\,\text{dp}$ touch target with complete `Semantics` and `Tooltip` labeling.
   - When Reduced Motion is toggled, animation delays drop to `Duration.zero` and VFX particle updates are bypassed entirely for instantaneous responsiveness.

## Consequences
- Single unified design language across all screens (`PrimalGameScreen`, `StageSelectScreen`, `HomeScreen`, `SettingsSheet`).
- Documentation in `AGENTS.md` §4 is updated to reflect the Cosmic Bento Grid paradigm.
- Zero contradictions between code, design system, and critique findings.
