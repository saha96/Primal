# UI/UX DESIGN CRITIQUE — Primal (Factor Chain)

> **Repository**: `saha96/Primal`  
> **Reviewed by**: Cline (AI Coding Agent)  
> **Date**: 11/15/2026  
> **Scope**: `app/lib/src/ui/**`, `app/lib/src/theme/**` (Flutter presentation layer)  
> **Reference**: `AGENTS.md` §2 (Architectural Invariants) and §4 (Design System & UI/UX Standards)  
> **Format**: Agent-actionable — written for fast reading and implementation by a development agent  
> **Language**: English  

---

## 1. Executive Summary

The presentation layer of the game currently has a rich visual system (CustomPainter, VFX, shake, Glassmorphism) but shows **weak alignment with the design document (AGENTS.md)** and multiple contradictions in color/shape/spacing/RTL that cause visible defects and hinder future development.

Top problems:
1. **Prime color/shape palette contradicts AGENTS.md §4** — color/shape mapping does not match the specified canonical values.
2. **No RTL support** despite having a Persian (`fa`) locale — Persian text renders left-to-right.
3. **Touch targets smaller than 48×48dp** on several buttons (violates accessibility rule).
4. **Magic numbers and hard-coded colors** — spacing/color scale is not centralized.
5. **Excessive visual clutter** — the "Bento Grid" target stated in AGENTS.md conflicts with the complex "3D Fantasy" style implemented in code.

All findings below are given as **file:line, severity, reason, and agent-actionable fix**.

---

## 2. Design System Violations

AGENTS.md §4 Color Palette defines this mapping:

| Prime | Color (AGENTS.md) | Shape (AGENTS.md) |
|-------|-------------------|-------------------|
| 2 | Cyan `#00E5FF` | Circle ⬤ |
| 3 | Purple/Magenta `#D500F9` | Triangle ▲ |
| 5 | Solar Amber/Gold `#FFAB00` | Square ■ |
| 7 | Ruby Red `#FF1744` | Diamond ◆ |

However, in the current code:

### 2.1 Colors — `app/lib/src/theme/primal_colors.dart:66-77`
```dart
static const List<Color> primePalette = [
  Color(0xFF00B4D8), // 2: Cyan / Azure        ← AGENTS.md wants #00E5FF
  Color(0xFF9D4EDD), // 3: Royal Purple        ← AGENTS.md wants #D500F9
  Color(0xFFFFB703), // 5: Radiant Golden Amber← AGENTS.md wants #FFAB00
  Color(0xFF06D6A0), // 7: Emerald Green       ← AGENTS.md wants #FF1744 (Ruby)
  ...
];
```
**Contradiction**: The 4 core colors (2, 3, 5, 7) do not match AGENTS.md. The palette also extends to prime 29 even though core geometry visuals are designed only for the first 4 primes.

### 2.2 Shapes — `app/lib/src/ui/rendering/prime_glyph_painter.dart:23-52`
```dart
case 2: // 5: Diamond   ← AGENTS.md wants Square
case 3: // 7: Square   ← AGENTS.md wants Diamond
```
**Contradiction**: Shapes for prime 5 and prime 7 are swapped (Diamond/Square inverted). Additionally, primes 11+ render only as a Dot, which is not brain-friendly for higher primes.

### 2.3 Visual Style — AGENTS.md §4 "Visual Target: Bento Grid"
The current code implements "3D Fantasy / Glassmorphism" (sphere, ring, gradient, many shadows) in `tile_painter.dart`, `game_board_view.dart`, and top/bottom bars instead of Bento Grid. This is not a functional bug, but it is **visually inconsistent with the design document** and causes a crowded screen.

---

## 3. File-by-File Findings

Each finding includes: `file:line` | severity (P0/P1/P2) | description | suggested agent action.

### 3.1 `app/lib/src/theme/primal_colors.dart`
| Line | Severity | Problem | Action |
|------|----------|---------|--------|
| 66-77 | P0 | `primePalette` defines colors for primes 2,3,5,7 that differ from AGENTS.md and extends to index 9 (prime 29). | Reset palette to the 4 AGENTS.md colors: `#00E5FF`, `#D500F9`, `#FFAB00`, `#FF1744`. Rewrite dark/light tints accordingly. |
| 112-135 | P1 | `getPrimeColor/getPrimeDarkShade/getPrimeLightTint` use modulo `(primeIndex % length)`, causing higher primes to repeat colors. | Add a guard: if index is outside 0..3, return wildcard or muted color. |
| 8-16 | P2 | Glass/Board colors (`0x73111C44`, `0x990C1533`) are hard-coded without a token scale. | Add tokens to `PrimalColors` and use them across all components. |

### 3.2 `app/lib/src/ui/rendering/prime_glyph_painter.dart`
| Line | Severity | Problem | Action |
|------|----------|---------|--------|
| 23-52 | P0 | Shape mapping for 5 (Diamond) and 7 (Square) is swapped relative to AGENTS.md; primes 11+ render only as Dot. | Fix 5→Square, 7→Diamond. Define a distinct shape for 11+ (or wildcard). |

### 3.3 `app/lib/src/ui/rendering/tile_painter.dart`
| Line | Severity | Problem | Action |
|------|----------|---------|--------|
| 44-45 | P1 | Non-matching tiles dim to opacity 0.60, which is not colorblind-distinguishable by color alone. | Add a border or hatch pattern for non-matching tiles in addition to opacity. |
| 486-513 | P1 | `mathOverlay` always uses `TextDirection.ltr` (line 503) — numbers appear mirrored in Persian locale. | Use `Directionality.of(context)` for `TextDirection`. |
| 67-77 | P2 | Radius and spacing are hard-coded (`baseRadius = size.width / 2 - 3`). | Tie to a cell-size token. |

### 3.4 `app/lib/src/ui/components/game_board_view.dart`
| Line | Severity | Problem | Action |
|------|----------|---------|--------|
| 95-99 | P1 | `GridView` with `NeverScrollableScrollPhysics` and `AspectRatio` depends on board size; cellSize can become very small on tiny/large screens. | Add min/max cellSize and a `FittedBox` fallback. |
| 258-261 | P2 | `FloatingPointText` opacity computed as `(1.0 - val)` without guaranteed clamped duration lifespan. | Add lifespan and eased fade-out. |


### 3.5 `app/lib/src/ui/components/bottom_action_bar.dart`
| Line | Severity | Problem | Action |
|------|----------|---------|--------|
| 323-324 | P0 | Hammer/Undo/Hint badges are `20×20` → **below 48×48dp** (violates AGENTS.md §4 Touch target). | Set to at least 48×48dp or expand touch area with `InkWell`+`padding`. |
| 69 | P2 | `FittedBox(fit: BoxFit.scaleDown)` makes text very small on small screens. | Remove `scaleDown` and size responsively with `LayoutBuilder`. |
| 46-58 | P2 | `_formatScore` is hand-written instead of using `NumberFormat`. | Replace with `intl` `NumberFormat` (already in pubspec). |

### 3.6 `app/lib/src/ui/components/top_chrome_bar.dart`
| Line | Severity | Problem | Action |
|------|----------|---------|--------|
| 375-376 | P0 | Settings circular button `48×48` is OK, but logo and pill-touch targets have no specific target (no Semantics). | Add `Semantics` label and make buttons >=48dp. |
| 100-104 | P2 | Logo hard-coded gradient without using `PrimalColors`. | Use color tokens. |

### 3.7 `app/lib/src/ui/components/next_shots_panel.dart`
| Line | Severity | Problem | Action |
|------|----------|---------|--------|
| 242-243 | P0 | Hold pocket in compact mode is `34×34` → **below 48×48dp**. | Upgrade to 48×48dp or expand touch area. |
| 76-84 | P1 | `shotsRemaining` color for <=3 is hard-coded red (`0x66FF5252`) — inconsistent with palette. | Use `PrimalColors.error` / `warning`. |

### 3.8 `app/lib/src/ui/components/shot_launcher_bar.dart`
| Line | Severity | Problem | Action |
|------|----------|---------|--------|
| 46-57 | P1 | Armed shot orb `48×48` is fine, but label "ARMED SHOT" has no Semantics. | Add `Semantics` and Tooltip. |
| 28 | P2 | Bar surface color `surfaceElevated` hard-coded, border `surfaceCardBorder`. | Fine, but all borders should come from color tokens. |

### 3.9 `app/lib/src/ui/screens/primal_game_screen.dart`
| Line | Severity | Problem | Action |
|------|----------|---------|--------|
| 1086-1104 | P1 | Desktop/landscape 3-column layout (queue-center-board-right) becomes a stacked Column on mobile portrait; spacing hard-coded (`16`,`4`). | Move spacing to tokens; add responsive breakpoints. |
| 82-88 | P1 | Cascade state (`_activeWaveCount`, `_waveHistory`) kept in Screen state, not controller — separation of concerns issue. | Move cascade state to `GameController` or a `CascadeViewModel`. |
| 90 | P1 | `_motionDelay` only 10ms for reducedMotion — animations not fully disabled. | If `reducedMotion`, set durations to 0 in `TilePainter`/`BoardVfxPainter`. |

### 3.10 `app/lib/src/state/settings_controller.dart`
| Line | Severity | Problem | Action |
|------|----------|---------|--------|
| 11 | P1 | `_locale` defaults to `'en'`; when saved language is `fa`, Flutter `Localizations` does not flip automatically because `MaterialApp.localizationsDelegates` and `supportedLocales` are not checked. | In `main.dart`/`MaterialApp` set Directionality based on locale and add `supportedLocales: [const Locale('en'), const Locale('fa')]`. |

### 3.11 `app/lib/src/ui/screens/stage_select_screen.dart`
| Line | Severity | Problem | Action |
|------|----------|---------|--------|
| 652-653 | P0 | Persian text **"برای مراحل جدید، منتظر آپدیت‌های جدید باشید"** and other Persian text are **hard-coded** and render LTR while language is `fa` (needs RTL). | Move all Persian text to `.arb` localization and apply `TextDirection.rtl`. |
| 575-591 | P2 | `_buildConnectingPath` colors `#66B388FF`/`#22B388FF` hard-coded, inconsistent with palette. | Use `PrimalColors`. |


---

## 4. Priority Table for the Agent (P0 → P2)

### P0 (Immediate fix — before any new feature)
1. `prime_glyph_painter.dart` — fix shapes 5/7 (Square/Diamond) and add shaping for 11+.
2. `primal_colors.dart` — rewrite `primePalette` per AGENTS.md (#00E5FF, #D500F9, #FFAB00, #FF1744).
3. `bottom_action_bar.dart:323` and `next_shots_panel.dart:242` — touch targets >= 48×48dp.
4. `stage_select_screen.dart:652` — remove hard-coded Persian text → localization + RTL.

### P1 (High — next sprint)
5. Make the whole UI RTL (`Directionality.of(context)` in `tile_painter.dart:503` and all Text widgets).
6. Non-matching tile colors (>= opacity + hatch/pattern) for colorblind users (`tile_painter.dart:44-45`).
7. Centralize spacing/border tokens — remove magic numbers.
8. `settings_controller.dart` — connect Locale to MaterialApp Directionality.
9. Migrate cascade state from Screen to Controller.

### P2 (Medium — gradual)
10. Min/max cellSize in `game_board_view.dart`.
11. Semantics/Tooltips for buttons (TopChrome, BottomActionBar).
12. `shot_launcher_bar.dart` and `bottom_action_bar.dart` — remove `FittedBox.scaleDown`, use responsive layout.
13. Real reduced motion (duration 0) in VFX.
14. Review visual style toward "Bento Grid" (AGENTS.md §4) or document the "3D Fantasy" decision in a new ADR.

---

## 5. Step-by-Step Action Plan for the Development Agent

Each step includes files and acceptance criteria.

### Step 1 — Normalize prime colors and shapes (P0)
- File: `app/lib/src/theme/primal_colors.dart`
  - `primePalette` = `[0xFF00E5FF, 0xFFD500F9, 0xFFFFAB00, 0xFFFF1744]` (only 4 colors).
  - Rewrite dark/light tints accordingly.
- File: `app/lib/src/ui/rendering/prime_glyph_painter.dart`
  - case 2 → Circle, case 3 → Triangle, case 5 → Square, case 7 → Diamond.
  - default (11+) → a single consistent shape (e.g., Star) or wildcardColor.
- **Acceptance**: With mathMode=false, tile 10 (2×5) should show two Cyan Circle pips and one Gold Square pip; colors must exactly match AGENTS.md.

### Step 2 — Make touch targets >= 48×48dp (P0)
- `bottom_action_bar.dart` badges (lines 323-324) → 48×48dp or touch area with InkWell.
- `next_shots_panel.dart` hold pocket compact (lines 242-243) → 48×48dp.
- `top_chrome_bar.dart` settings and logo → Semantics label and >=48dp.
- **Acceptance**: All buttons >= 48dp.

### Step 3 — RTL support and remove hard-coded Persian text (P0/P1)
- `stage_select_screen.dart`: lines 652-653 and any other Persian text → move to `app_fa.arb`.
- `tile_painter.dart:503`: `TextDirection.ltr` → `Directionality.of(context)`.
- `main.dart`/`MaterialApp`: `supportedLocales: [Locale('en'), Locale('fa')]` and `localizationsDelegates`.
- **Acceptance**: With locale `fa`, Persian text renders right-to-left and number overlay is not mirrored.

### Step 4 — Centralize tokens and remove magic numbers (P1)
- File: `primal_colors.dart` — add spacing tokens (`spacingXs`, `spacingSm`, `md`, `lg`) and border width.
- Convert all hard-coded `const EdgeInsets.symmetric(...)` in `ui/components` to tokens.
- `bottom_action_bar.dart:46-58`: `_formatScore` → `NumberFormat.compact()` or `NumberFormat.decimalPattern()`.
- **Acceptance**: `flutter analyze` with no warnings; changing one token affects all pages.

### Step 5 — Accessibility (P1)
- Add `Semantics` to tiles (prime indices, frozen, stone blocker).
- `TilePainter`: hatch/pattern for non-matching tiles.
- `settings_controller.dart`: `reducedMotion` → set VFX durations to 0.
- **Acceptance**: TalkBack/VoiceOver can navigate tiles; colors/patterns are colorblind-safe.

### Step 6 — Visual style review (P2)
- Final decision: Bento Grid (AGENTS.md) vs 3D Fantasy. If Bento Grid is chosen, rewrite `tile_painter.dart` and bar components.
- If 3D Fantasy is kept, write `docs/adr/0003-visual-style.md` and update AGENTS.md §4 so there is no contradiction.
- **Acceptance**: UI has a single visual language consistent with documentation.

---

## 6. Definition of Done for the Agent

Verify this checklist before commit:

- [ ] `dart analyze --fatal-infos` passes in `app/`.
- [ ] `flutter test` passes in `app/` (existing tests do not break).
- [ ] Colors for 2,3,5,7 are exactly `#00E5FF`, `#D500F9`, `#FFAB00`, `#FF1744`.
- [ ] Shape 5=Square, 7=Diamond in `prime_glyph_painter.dart`.
- [ ] All buttons touch targets >= 48×48dp.
- [ ] Locale `fa` → RTL rendered; number overlay not mirrored.
- [ ] All hard-coded Persian text removed and moved to `.arb`.
- [ ] File `cline-ui-design-critique.md` added to Git.

---

## 7. References

- `AGENTS.md` §2 Invariant #6 (Cascade Timing) — VFX painter must animate shot impact before contagion wave (`board_vfx_painter.dart`).
- `AGENTS.md` §4 Design System — color/shape/touch/accessibility.
- `app/pubspec.yaml` — `intl: ^0.20.3` ready for localization.
- Previous feedbacks (for reference only): `docs/feedback/claude-sonnet-feedback.txt`, `docs/feedback/gemini-argon-feedback.txt`, `docs/feedback/gpt-terra-feedback.md` — those focus on game design and sustainability; this file focuses on the **implemented UI/UX layer**.

*This file is written for fast reading and implementation by a development agent. Every finding references a file path and line number so changes can be applied with minimal back-and-forth.*
