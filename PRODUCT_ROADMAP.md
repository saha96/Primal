# 🚀 Primal: Factor Chain — Revised Commercial Blueprint & Soft-Launch Strategy

> **Confidential Product Strategy & Refined Feature Roadmap**  
> **Target Platforms**: Google Play (Android) & Apple App Store (iOS)  
> **True Genre Analogs**: *Bubble Shooter / Puzzle Bobble* (Shot queue, aim, color matching, cluster pops) + *2048 / Threes* (Deterministic numerical reduction, cascading chain reactions)  
> **Architectural Base**: Pure Dart Deterministic Engine (`primal_core`) + Flutter Multiplatform (`app`)

---

## 📊 1. Strategic Paradigm Shift: Lessons from Expert Peer Review

### 1.1 Genre Re-Alignment
The initial roadmap attempted to "cargo-cult" meta-systems from *Royal Match* (e.g. 3D castle renovation, decorative meta-loops, complex saga maps). **This was a strategic mismatch.**  
*Primal* is mechanically aligned with **Bubble Shooter** and **2048**:
- The player’s focus is on the **shot queue**, **aim**, and **satisfying chain pops**.
- What was truly missing was not a castle to decorate, but a **Hold/Swap shot slot**, a **Demand-Weighted Bag**, and **Lives/Streak pacing**.

### 1.2 Cognitive Accessibility: Pip Stacks Over Math Numbers
The single biggest barrier to commercial scale was the perception of "doing math homework".
- **Solution**: Tiles are no longer rendered primarily as decimal integers ($12, 30, 42$).
- Instead, tiles render as **Pip Stacks of distinctive colors and geometric shapes**:
  - **Prime 2**: Blue Circle $\bigcirc$
  - **Prime 3**: Green Triangle $\triangle$
  - **Prime 5**: Red Square $\square$
  - **Prime 7**: Purple Diamond $\lozenge$
- A tile of value $12$ ($2 \times 2 \times 3$) displays as **three pips** (two blue circles, one green triangle).
- The player naturally learns: *"I am holding a blue circle; hitting this tile will strip a blue circle."*
- Numerical values remain accessible via an optional **"Math Mode" toggle** or as collectible discovery lore in the **Prime Codex**.

---

## ⚖️ 2. Review Audit: Accepted vs. Rejected / Refined Recommendations

| Feature / Recommendation | Source | Verdict | Strategic Rationale |
|---|---|---|---|
| **Pip/Shape Tile Rendering** (Colors & shapes replace numbers) | Claude Sonnet | **ACCEPTED (100%)** | Eliminates math intimidation. Transforms the game into an accessible color/shape matching puzzle. |
| **Hold / Swap Shot Slot** | Claude Sonnet | **ACCEPTED (100%)** | The single cheapest, highest-impact skill-expression mechanic. Prevents hard stalls instantly. |
| **Cut Castle Renovation (#19)** | Claude Sonnet | **ACCEPTED (100%)** | Pure cargo-culting. Requires heavy 3D art pipelines disconnected from the core puzzle loop. |
| **Cut Comic Prologue (#3) & 3D Map (#17)** | Claude Sonnet | **ACCEPTED (100%)** | Replaced with a smooth 2D linear saga map and immediate in-game onboarding. |
| **Restrict Cascade Preview (#5)** | Claude Sonnet | **ACCEPTED (100%)** | Crucial game design fix: previewing the full chain ruins the "aha!" moment. Preview only the immediate hit. |
| **Cut Wormholes (#15) & 8-Dir Bomb (#13)** | Claude Sonnet | **ACCEPTED (100%)** | Preserves the player’s clear mental model of 4-connected orthogonal contagion. |
| **Endless 2.0 Fair-Row Generator + Bag** | Claude Sonnet | **ACCEPTED (100%)** | Solves soft and hard stalls with demand-weighted bags and depth-3 bounded search. |
| **Lives / Energy System (After Stage 20)** | Claude Sonnet | **ACCEPTED (100%)** | Provides natural session pacing and creates genuine conversion pressure for the Second Chance popup. |
| **Analytics & Remote Config (Telemetry)** | Claude Sonnet | **ACCEPTED (100%)** | Essential for soft launch. Must track level completion rates, misfires, and churn funnels. |
| **Cut Fever Mode Entirely (#22)** | Claude Sonnet | **REFINED (Modified)** | Sonnet recommended cutting Fever mode because expanded radius breaks game balance. **Refinement**: We keep Fever mode for Phase 2 as a pure **Score Multiplier & Neon Visual Rush**, strictly leaving contagion physics untouched. |
| **Forced Interstitial Ads After Level 20** | Claude Sonnet | **REFINED (Deferred)** | While viable for ARPDAU, forced interstitials destroy D1/D7 retention during soft launch. We launch with **100% opt-in rewarded video + $0.99 Starter Pack**, keeping interstitials behind a Remote Config A/B flag. |

---

## 🗺️ 3. The Streamlined 24-Feature Lean Roadmap

```mermaid
flowchart TD
    A["Current v0.1.2 Baseline"] --> B["Phase 1: MVP Soft Launch (12 Core Essentials)"]
    B --> C["Phase 2: Retention, Endless 2.0 & Solver (7 Features)"]
    C --> D["Phase 3: Scale, LiveOps & Community (5 Features)"]
```

### 🟢 Phase 1: MVP Soft Launch (12 Essential Features)
*Goal: Ship a polished, high-retention core with rock-solid D1 ($\ge 35\%$) and D7 ($\ge 12\%$).*

1. **Pip & Shape Tile Visuals**: Render factors as intuitive colored geometric pips (Circle 2, Triangle 3, Square 5, Diamond 7) with colorblind support. Number labels togglable.
2. **Interactive Ghost-Finger FTUE**: Animated hand pointer guiding the first 3 stages with spotlight dimming. Standalone 3-stage mini-sequence teaching the single-survivor burst rule in isolation.
3. **Hold / Swap Shot Slot**: Tactical pocket allowing players to hold or swap their active armed prime with the held prime.
4. **Immediate Strip Preview & Idle Hints**: Laser trajectory previews *only* the immediate factor reduction on the target tile (not the chain). Contextual pulse after 7s inactivity.
5. **Game Juice Pack**: Camera micro-vibrations scaled to cascade depth, rising floating point text (`+50!`, `EXCELLENT`), and haptic crescendo.
6. **Victory Sugar-Rush & Bouncing Stars**: Leftover moves fire fireworks into empty tiles showering bonus gold; rubbery bouncing stars with musical chimes.
7. **Ice Shield & Stone Blocker Tiles**: Frost-covered composite tiles (crack first) and inert stone blocks destroyed by adjacent crystal shockwaves.
8. **Prism Wildcard Orb**: Rare rainbow sphere matching any factor on the board as an emergency tactical shot.
9. **2D Linear Saga Map & Star Chests**: Smooth 2D scrolling map (150 levels) with star chests unlocking every 20 stars.
10. **The Divine Sledgehammer Booster & Undo**: One-tap tile obliteration tool + deterministic move undo.
11. **Second Chance Dialog & Lives System**: Out-of-moves popup offering +5 moves for a rewarded video ad or coins. 5-heart lives system activating after Stage 20.
12. **Commercial Infrastructure**: Firebase Analytics (funnel tracking), Google UMP consent, In-App Review API after Stage 5, and $0.99 Starter Pack IAP.

---

### 🟡 Phase 2: Retention, Endless 2.0 & Solver (7 Features)
*Goal: Deepen long-term mastery, procedural content, and organic virality.*

13. **Endless 2.0 Fair-Row Engine**: Procedural row generator with demand-weighted prime bags and bounded lookahead (depth 3) to guarantee solvable chains.
14. **Neon Fever Overdrive (Scoring Rush)**: Combos charge a meter; reaching 100% triggers a 10-second neon night rush with $2\times$ score multiplier (zero contagion rule distortion).
15. **The Prime Codex (Lore & Collectibles)**: In-game discovery book unlocking mathematical factor decompositions and artwork as tiles are first encountered.
16. **Win-Streak Fire Bonus**: Consecutive level victories grant starting boosters (e.g., free Prism shot or extra moves on next stage).
17. **Animated 3-Second Cascade GIF Replay**: Exporting deterministic move logs into crisp 3-second animated domino clips for social sharing.
18. **CI Solver Certification**: Headless Dart solver verifying 100% solvability and calculating par moves for all 150+ campaign levels.
19. **Cloud Save & Sync**: Seamless progression synchronization via Google Play Games Services & Apple Game Center.

---

### 🟣 Phase 3: Scale, LiveOps & Community (5 Features)
*Goal: Monetization scaling after passing 50k DAU.*

20. **Weekly Mutation Challenges**: Themed endless modifiers (e.g. *Double Speed*, *Prime 7 Rush*) with local/global weekly leaderboards.
21. **Sparky Mascot Companion**: 2D animated mascot reacting with 3 expressive states (happy, tense, victorious).
22. **The "Sky Journey" Season Pass**: 30-day progression track with free rewards and premium cosmetic crystal themes.
23. **Sawtooth Pity Assist Engine**: Dynamic difficulty adjustment granting discreet hints or extra shots after 3 consecutive level failures.
24. **Adaptive 2-Stem Interactive Audio**: Dynamic acoustic ambient soundtrack blending seamlessly into rhythmic percussion during cascades.

---

## 🧠 4. Endless 2.0: The Deterministic Fair-Row Algorithm

To eliminate hard and soft stalls without breaking the game’s deterministic physics, the engine implements a three-step cycle:

1. **Demand-Weighted Bag**:
   $$\text{Weight}(p) = \sum_{\text{tiles}} \text{count}(p)$$
   Every prime factor currently on the board is guaranteed to appear at least once in the incoming shot bag.
2. **Horizontal Synergy Generation**:
   Incoming tiles inherit prime factors from adjacent neighbors with a tunable synergy probability ($\text{synergy} = 0.60 \to 0.40$), ensuring cluster compatibility.
3. **Bounded Depth-3 Isolate Verification**:
   The engine simulates the next 3 moves off the main thread. If $\text{bestChain} < \text{minChainThreshold}$, the row is rerolled up to 12 times to guarantee fair, playable flow.

---

## 🎯 5. Soft-Launch Target KPIs & Exit Gates

| Metric | Target Gate | Action on Failure |
|---|---|---|
| **FTUE Completion (Stages 1–5)** | $\ge 90\%$ | Redesign ghost-finger tutorial; shorten Level 1–3 factor depth. |
| **Stage 1–10 First-Attempt Win Rate** | $80\% - 85\%$ | Loosen shot constraints; remove multi-factor tiles from early pool. |
| **Day 1 Retention (D1)** | $\ge 35\%$ | Increase game juice / haptics; reward early players with free boosters. |
| **Day 7 Retention (D7)** | $\ge 12\%$ | Tune lives refill speed; introduce win-streak bonuses earlier. |
| **Misfire Rate Trend** | Decreasing by $\ge 40\%$ across Stages 1–10 | If misfires stay high, switch default UI to pure Pip/Shape view. |
