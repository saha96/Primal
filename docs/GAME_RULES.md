# 📖 Primal: Normative Game Rules & Mathematical Specification

> **Document Version:** 1.0.0 (Normative Standard)  
> **Status:** Ratified  

---

## 1. Mathematical Definitions

### 1.1 The Prime Pool ($P$)
The universe of primes is indexed starting at 0:
$$P = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, \dots]$$
* Let $p_i$ denote the prime at index $i$ (e.g., $p_0 = 2, p_1 = 3, p_2 = 5$).
* In any given stage, only the first $k$ primes are active: $P_k = [p_0, p_1, \dots, p_{k-1}]$.
* $k$ expands gradually as stages advance (roughly 1 new prime every 10 stages).

### 1.2 Tiles & Multi-Set Segments
* A **Tile** is an unordered multiset of prime indices:
  $$T = \{i_1, i_2, \dots, i_m\}, \quad 2 \le |T| \le \text{maxSegments}$$
* In the visual interface, a tile is depicted as a circular ring composed of $|T|$ colored segments.
* In **Math Mode**, the tile overlays its integer product:
  $$V(T) = \prod_{i \in T} P[i]$$
  *(Example: A tile containing indices $\{0, 0, 1\}$ represents $\{2, 2, 3\}$ and shows $2 \times 2 \times 3 = 12$ in Math Mode).*
* **Invariant at Rest:** Any stable tile on the board always contains at least 2 segments.

### 1.3 Board & Neighborhood
* The **Board** is a 2D grid of dimensions $W \times H$ (default $6 \times 8$).
* Coordinate $(x, y)$: $x \in [0, W-1]$ (column from left), $y \in [0, H-1]$ (row from top).
* The **Neighborhood** of a cell $(x, y)$ is 4-connected in strict cardinal order:
  1. **North (N):** $(x, y - 1)$
  2. **East (E):** $(x + 1, y)$
  3. **South (S):** $(x, y + 1)$
  4. **West (W):** $(x - 1, y)$

---

## 2. Action: `Fire(targetCell)`

Firing at an empty cell is an invalid action, rejected with zero cost or consumption. When firing at an occupied tile $T$ at cell $C$:

### Step 1: Dequeue Active Shot
* Dequeue the active prime $s \in P_k$ from the shot queue.
* The queue immediately draws the next prime from the deterministic shot PRNG stream to maintain a 3-shot visible lookahead.

### Step 2: Hit vs. Miss Resolution
* **Hit:** If $s \in T$:
  * Remove exactly one instance of $s$ from $T$: $T' = T \setminus \{s\}$.
  * If $|T'| == 1$: The tile is no longer stable at rest; it destabilizes into a **Prime Crystal** with the sole remaining prime factor and is placed in the Wave 1 Pop Queue.
* **Miss:** If $s \notin T$:
  * The tile is unaltered. The shot is wasted.
  * In Endless/Daily mode, `shotsUntilRow` decrements by an extra `missPenalty` (default 1).

### Step 3: Chain Reaction Resolution (FIFO Waves)
Chain reactions are processed wave by wave using a FIFO queue:

```
While PopQueue is not empty:
  currentWave = waveIndex (starts at 1)
  waveCrystals = dequeue all crystals in current wave
  
  For each crystal (cell C, prime p) in waveCrystals:
    1. Remove tile at C from board.
    2. Emit GameEvent.crystalPopped(C, p, currentWave).
    3. Award Score: 10 * (primeIndex(p) + 1) * currentWave.
    4. For each neighbor N of C (in order North, East, South, West):
         If N has a tile containing p:
           Remove one instance of p from N.
           If N now has exactly 1 segment:
             Enqueue N into nextWaveQueue (if not already queued).
             
  currentWave += 1
```

### Step 4: Scoring Formula
$$\Delta\text{Score} = 10 \times (p_{\text{index}} + 1) \times \text{WaveNumber}$$
* High prime crystals reward higher base points.
* Deep cascades multiply the score exponentially per wave.

---

## 3. Worked Chain Reaction Example

Consider a $3 \times 3$ subgrid with active primes $P = [2, 3, 5]$ ($p_0=2, p_1=3, p_2=5$):

```
Initial State:
    [ (2, 3) ]   [ (3, 5) ]   [  (2)  ]
    [ (2, 3) ]   [ (2, 2, 3)] [ (3, 3) ]
```

1. **Player fires prime `3` at top-left cell $(0, 0)$ containing $\{2, 3\}$:**
   * Prime `3` matches. One `3` is removed.
   * Cell $(0, 0)$ now has $\{2\}$ ($|T| = 1$). It transforms into a **Prime Crystal (2)**.
   * **Wave 1:**
     * Crystal at $(0, 0)$ pops!
     * Score awarded: $10 \times (0 + 1) \times 1 = 10$ points.
     * Neighbors checked:
       * **East $(1, 0)$** $\{3, 5\}$: does NOT contain `2`. Unaffected.
       * **South $(0, 1)$** $\{2, 3\}$: CONTAINS `2`! One `2` is removed.
         * $(0, 1)$ now has $\{3\}$ ($|T| = 1$). It transforms into a **Prime Crystal (3)** and is queued for **Wave 2**!
   * **Wave 2:**
     * Crystal at $(0, 1)$ pops!
     * Score awarded: $10 \times (1 + 1) \times 2 = 40$ points.
     * Neighbors checked:
       * **North $(0, 0)$**: already empty.
       * **East $(1, 1)$** $\{2, 2, 3\}$: CONTAINS `3`! One `3` is removed.
         * $(1, 1)$ now has $\{2, 2\}$ ($|T| = 2$). It remains a stable tile at rest.
       * **South $(0, 2)$**: empty.
   * **Final Result:** 2 tiles cleared, 1 neighbor weakened, Total Score = 50, Max Chain = 2.

---

## 4. Game Modes

### 4.1 Level Mode (Infinite Solvable Stages)
* Fixed shot budget determined by the automated witness solver:
  $$\text{Budget} = \text{WitnessLength} + \text{Slack}(\text{stage})$$
* **Win Condition:** Board cleared entirely ($\text{tilesRemaining} == 0$).
* **Lose Condition:** Budget reaches 0 with tiles still remaining on the board.

### 4.2 Endless Mode
* Continuous survival pressure.
* `shotsUntilRow` begins at `rowInterval` (default 5).
* Every shot decrements the counter by 1 (or 2 on a miss).
* When counter $\le 0$:
  * Entire board shifts down by 1 row.
  * A new top row spawns from the row PRNG stream.
  * Counter resets to `rowInterval`.
* **Game Over:** Any tile pushed past row $H-1$ (bottom row).
* **Clear Bonus:** If the board is completely emptied, award massive bonus points and immediately spawn one fresh top row.

### 4.3 Daily Puzzle Mode
* Deterministic seed: $\text{Seed} = \text{YYYYMMDD}$ in UTC.
* Identical board and shot queue worldwide.
* Result can be shared as an emoji grid summary without network dependencies.
