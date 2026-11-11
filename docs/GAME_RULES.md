# 📖 Primal: Normative Game Rules & Mathematical Specification

> **Document Version:** 2.0.0 (Refined with Prime Dominoes & Sensory Architecture)  
> **Status:** Ratified Normative Specification  

---

## 1. Core Paradigm: "Prime Dominoes"

Under the surface, Primal teaches the **Fundamental Theorem of Arithmetic** (unique prime factorization) and multiset divisibility.  
However, the player never needs to calculate or know math:

* **Visual Grammar:**
  * **Solid Disc:** Prime number = Ammo / Crystal.
  * **Ring with Arc Segments:** Composite number = Target Tile.
* **The Prime Domino Hook:**
  When a tile containing factors $\{A, B\}$ is struck by $A$, the factor $A$ is consumed, leaving the survivor $B$. The survivor blooms into a **Prime Crystal ($B$)**, which bursts and radiates $B$ to its 4-connected neighbors.
  * *Example:* Firing **Cyan (2)** at `{Cyan (2), Amber (3)}` causes **Amber (3)** to radiate outward!  
  Chains propagate across tiles linked by shared factors: $\{2, 3\} \to \{3, 5\} \to \{5, 7\}$.

---

## 2. Mathematical Definitions

### 2.1 The Prime Pool ($P$)
The universe of primes is indexed starting at 0:
$$P = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, \dots]$$
* Let $p_i$ denote the prime at index $i$ ($p_0 = 2, p_1 = 3, p_2 = 5, p_3 = 7, \dots$).
* In any given stage, only a subset of $k$ primes is active (the stage's "Key"), capped at **5 active primes** per board to prevent palette overload.
* New primes are unlocked gradually (roughly every 8–10 stages).

### 2.2 Tiles & Multi-Set Segments
* A **Tile** is an immutable multiset of prime indices:
  $$T = \{i_1, i_2, \dots, i_m\}, \quad 2 \le |T| \le \text{maxSegments}$$
* **Segment Cap:** At rest, $|T| \le 5$ (tiles with 6+ segments are rare "Monster" boss tiles).
* Segments are rendered as equal-width circular arcs with uniform gaps, sorted ascending by prime index clockwise starting from 12 o'clock. This ensures every factor combination has an instantly recognizable visual silhouette (e.g., $\{2, 2, 3\}$ always has the exact same geometry).
* **Math Mode (Optional Toggle):** Displays the integer product $V(T) = \prod_{i \in T} P[i]$ in the center of the ring.

### 2.3 Board, Coordinates & Holes
* Grid dimensions: $W \times H$ (default $6 \times 8$).
* Coordinate $(x, y)$: $x \in [0, W-1]$ (left to right), $y \in [0, H-1]$ (top to bottom).
* **Holes:** Popped tiles leave empty holes that break chain connectivity.
  * In **Level Mode** and **Daily Mode**, there is NO gravity; tiles remain where they are, making detonation order the pure spatial puzzle.
  * In **Endless Mode**, tiles do not fall by gravity, but the entire board shifts down one row when the pressure timer expires.
* **Neighborhood:** 4-connected in strict cardinal order:
  1. **North (N):** $(x, y - 1)$
  2. **East (E):** $(x + 1, y)$
  3. **South (S):** $(x, y + 1)$
  4. **West (W):** $(x - 1, y)$

---

## 3. Player Action: `Fire(targetCell)`

Primal is a game of spatial decisions, not physical aiming. The player targets a cell directly via tap/click.

### Step 1: Validation & Rejection ("Soft Thunk")
* **Empty Cell:** Tapping an empty hole is invalid; consumes nothing.
* **Non-Matching Tile:** If the active shot $s \notin T$, the tap is **rejected**:
  * Emits an invalid action event (triggering an audible soft "thunk" and slight shake).
  * Consumes **zero** shots and incurs **zero** penalties.
  * Prevents frustrating accidental misclicks and keeps focus 100% on puzzle deduction.

### Step 2: Hit & Division
* The active shot $s$ matches a factor in $T$ ($s \in T$).
* Consume $s$ from the shot queue.
* Advance shot queue: draw next prime from the deterministic shot stream.
  * In **Endless Mode**, the queue uses a fair bag weighted by primes currently present on the board (cannot dead-end).
  * In **Level Mode**, the queue is fixed from the solver's verified sequence.
* Remove exactly one occurrence of $s$: $T' = T \setminus \{s\}$.

### Step 3: Survivor Bloom & Crystal Detonation
* If $|T'| > 1$: The tile remains on the board with its remaining segments re-divided equally.
* If $|T'| == 1$: The single surviving factor transforms into an unstable **Prime Crystal**!
  * **Survivor Bloom:** The surviving arc expands into a solid disc in the survivor's color (80 ms), trembles (100 ms), and queues into Wave 1.

### Step 4: Deterministic Snapshot Wave Resolution (FIFO Cascades)
Chains resolve wave-by-wave. Each wave is processed against a frozen snapshot of the board:

```
WaveIndex = 1
While WaveQueue is not empty:
    CurrentWaveCrystals = dequeue all crystals scheduled for WaveIndex
    BoardSnapshot = current Board state
    NextWaveCrystals = []
    
    For each Crystal (Cell C, Prime p) in CurrentWaveCrystals:
        1. Remove C from Board (leaves an empty hole).
        2. Emit GameEvent.crystalPopped(cell: C, prime: p, wave: WaveIndex).
        3. Score Pop: 10 * (primeIndex(p) + 1) * WaveIndex.
        
        4. For each neighbor N of C in strict order (North, East, South, West):
            If N contains a tile in BoardSnapshot and p in N:
                Remove one instance of p from N on the active Board.
                If N now has exactly 1 segment and is not already queued:
                    Schedule N into NextWaveCrystals for WaveIndex + 1.
                    
    WaveIndex += 1
```

### Step 5: Chord Waves (Harmonic Multipliers)
If multiple crystals of **different primes** pop within the exact same wave, they resonate in a **Chord Wave**:
* 1 Distinct Prime in wave: Multiplier = $1.0\times$
* 2 Distinct Primes in wave: Multiplier = $1.5\times$ (Dyad Chord)
* 3+ Distinct Primes in wave: Multiplier = $2.0\times$ (Full Harmonic Chord)

### Step 6: Pressure & Endless Overdrive
* **Level Mode:** Shot budget is fixed. Board cleared = Win. Budget exhausted = Loss. Free **Undo** available.
* **Endless Mode:** Each valid shot decrements `shotsUntilRow`. When it reaches $\le 0$, the board shifts down 1 row and a new top row spawns. If any tile is pushed past row $H-1$, Game Over.
  * **Endless Overdrive:** Any shot that triggers a cascade of **3 or more waves** freezes the pressure timer for that shot!
* **Daily Mode:** Single global UTC puzzle. Fixed shot budget. Up to 3 undos permitted (tracked in share text).

---

## 4. Zero-Text Onboarding Progression (Boards 1–5)

To guarantee instant comprehension without words:
* **Board 1:** Two adjacent tiles: `{cyan, amber}` next to `{cyan, magenta}`. Active shot is `amber`. Firing at `{cyan, amber}` consumes amber, leaves cyan crystal, radiates cyan, pops `{cyan, magenta}`, leaving magenta. Teaches the full loop in 1 tap!
* **Board 2:** A straight line of 4 linked tiles (`{2,3} - {3,5} - {5,7} - {7,2}`). 1 tap causes a 4-wave rolling chain.
* **Board 3:** Two candidate tiles; one yields a 1-step pop, the other yields a 3-wave chain. Shot budget = 2. Introduces tactical choice.
* **Board 4:** First tile requires the second queued shot. Teaches looking ahead at the shot queue.
* **Board 5:** Introduces a multi-hit tile (`{2, 2, 3}`). Demonstrates that tiles can absorb multiple hits of the same factor before blooming into a crystal.

---

## 5. Worked Chain Reaction Example (Prime Dominoes)

Board layout with active primes $P = [2, 3, 5]$ (Cyan = 2, Gold = 3, Magenta = 5):
```
Cells:
(0, 0): {2, 3}      (1, 0): {3, 5}
(0, 1): {2, 5}      (1, 1): {2, 2, 3}
```
Active Shot: **Gold (3)**.

1. **Player taps $(0, 0)$:**
   * Factor 3 matches. One 3 is removed.
   * Cell $(0, 0)$ retains factor **2 (Cyan)** ($|T| = 1$).
   * Cell $(0, 0)$ blooms into a **Prime Crystal (2)**!
2. **Wave 1 Detonation:**
   * Crystal at $(0, 0)$ pops (leaves hole). Emits **Cyan (2)** outward.
   * East neighbor $(1, 0)$ `{3, 5}` does NOT contain 2 $\to$ Unaffected.
   * South neighbor $(0, 1)$ `{2, 5}` contains 2!
     * Factor 2 is removed from $(0, 1)$.
     * Cell $(0, 1)$ now retains **Magenta (5)** ($|T| = 1$).
     * Cell $(0, 1)$ blooms into a **Prime Crystal (5)** for **Wave 2**!
3. **Wave 2 Detonation:**
   * Crystal at $(0, 1)$ pops (leaves hole). Emits **Magenta (5)** outward.
   * North neighbor $(0, 0)$ is now an empty hole $\to$ Ignored.
   * East neighbor $(1, 1)$ `{2, 2, 3}` does not contain 5 $\to$ Unaffected.
4. **Resolution:**
   * Chain complete: 2 waves, 2 crystals popped, headline: "2-Wave Cascade!".
