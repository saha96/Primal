# Repository review

## Executive summary

**Primal has a sound starting separation between a headless Dart engine and Flutter presentation, but it is not ready for a reliable player-facing release.** The most serious problems are progression loss, broken persistence on Android, unrecoverable game states, and deterministic-generation defects. Several advertised retention features also exist as models or dialogs without being connected to gameplay.

The existing automated checks pass, but they do not cover these end-to-end failures.

### Highest-priority findings

| Priority | Finding | Player impact |
|---|---|---|
| **Critical** | Gameplay creates a new default profile instead of using the loaded profile. | Progress and rewards can be overwritten or appear to disappear. |
| **Critical** | Android persistence targets a different application ID and silently ignores failures. | Progress is unlikely to survive app restarts on Android. |
| **High** | Campaign shot queues can run out while moves remain; second chances add moves but not shots. | A player can become stuck without a win or loss dialog. |
| **High** | `SplitMix64.nextUint32()` saturates many outputs on the Dart VM. | Many weekly challenges share the same seed and board. |
| **High** | Economy, lives, hammers, and streaks have separate profile and session values. | Purchases, rewards, and displayed balances do not consistently affect play. |
| **High** | Reduced-motion, sound, and haptic controls are not reliably applied. | Accessibility and sensory preferences are not respected. |
| **High** | Replay data omits actions and context needed to reproduce a run. | Shared replay codes cannot reliably verify or reconstruct gameplay. |

**Assessment scope:** Static review of the engine, generators, controller, persistence, major UI/game flows, tests, and release configuration, supplemented by the checks and targeted probes below. This is not an exhaustive proof that every defect has been found, nor a device-based usability or accessibility certification.

---

## Verification performed

| Check | Result |
|---|---|
| Core `dart analyze --fatal-infos` | Passed |
| Core `dart test` | **51 tests passed** |
| Flutter `flutter analyze` | Passed |
| Flutter `flutter test` | **38 tests passed** |
| SemVer Python unit tests | **4 tests passed** |
| Core and app formatting checks | Passed |
| Existing 50-stage solver | Reported **50/50 certified**, with qualifications below |
| Existing simulation, 50 stages | Reported **12% greedy** and **12% random** wins; this is not a player win-rate estimate |
| Targeted replay of app-seeded campaign stages 6–150 | All **145 base-level witnesses** won in this run |
| Targeted `SplitMix64` probe | **503 of 1,000** consecutive seeds produced `0xFFFFFFFF` |
| Cross-process hash probe | Identical boards produced different hashes in two Dart processes |
| ISO-week probe | 2020-12-31 and 2021-01-01 were assigned different challenge IDs despite belonging to the same ISO week |
| Empty-queue probe | Confirmed a non-won, non-game-over campaign state with remaining moves and no usable shots |

No tracked repository files were modified. Android installation/restart behavior, release artifacts, web execution, real-device performance, assistive technologies, and visual appearance were **not** tested.

---

# Detailed findings

## 1. Progression and persistence

### 1.1 Critical — entering a game replaces the loaded player profile

**Evidence:**  
[`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\lib\src\ui\screens\home_screen.dart:31`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/lib/src/ui/screens/home_screen.dart#L31) loads a profile, but [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\lib\src\ui\screens\primal_game_screen.dart:99`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/lib/src/ui/screens/primal_game_screen.dart#L99) constructs `PlayerProfile()`. Its constructor sets the global singleton in [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\lib\src\storage\player_profile.dart:53`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/lib/src/storage/player_profile.dart#L53).

**Impact:** The home screen retains one profile object while gameplay uses a new default object. A victory saves the new object, potentially overwriting previously loaded progression, currency, and collectibles. Returning home can also show stale information because it still references the earlier instance.

**Recommendation:** Load one profile before enabling navigation, inject the same instance into all screens and controllers, and remove the constructor’s singleton side effect. Add an integration test that loads existing progress, plays a stage, navigates home, restarts the app, and checks that prior and new progress both survive.

### 1.2 Critical — Android storage path uses the wrong application ID

**Evidence:** [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\lib\src\storage\profile_storage.dart:23`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/lib/src/storage/profile_storage.dart#L23) targets `com.saha96.primal`; the actual application ID in [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\android\app\build.gradle.kts:27`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/android/app/build.gradle.kts#L27) is `io.github.primalgame.factorchain`. Storage errors are caught and discarded.

**Impact:** A normally sandboxed Android installation cannot write to another app ID’s private directory. Saves therefore fail silently. This conclusion follows from the configured paths and Android sandboxing; it was not reproduced on a device.

**Recommendation:** Use a platform-supported application-data directory or an appropriate persistence API. Test save, terminate, and reload on a real or emulated release installation. Surface unrecoverable save failures instead of silently promising persistence.

### 1.3 High — saves are neither serialized nor atomic

[`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\lib\src\storage\player_profile.dart:130`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/lib/src/storage/player_profile.dart#L130) starts saves without awaiting them. [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\lib\src\storage\profile_storage.dart:74`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/lib/src/storage/profile_storage.dart#L74) calls `writeAsString` directly despite describing the write as atomic. Operations such as recording wins and claiming tiers trigger multiple saves.

**Risk:** Overlapping writes can complete out of order; termination during a write can leave incomplete JSON. Loading then silently falls back to defaults. `clearData()` also returns before its save is confirmed.

**Recommendation:** Serialize immutable snapshots through one storage queue; use a temporary file and atomic replacement where supported; retain a recoverable previous version; expose save/load failures. Test concurrent updates and interrupted or corrupted writes.

### 1.4 High — profile initialization races with navigation

The home screen begins `PlayerProfile.init()` asynchronously but is immediately interactive. A player can start a game or use profile-backed dialogs before loading finishes, creating competing references and possible overwrites.

**Recommendation:** Display a loading/error state until profile initialization is complete, then provide the initialized profile through a stable dependency.

### 1.5 Medium — web persistence is not implemented

The storage implementation imports `dart:io` and depends on `Platform` and filesystem paths. There is no browser-backed implementation, despite the web runner and web target.

**Recommendation:** Define a storage interface and provide explicitly tested implementations for every supported target. Confirm web behavior in an actual browser rather than treating a successful build as persistence coverage.

---

## 2. Game flow, economy, and progression

### 2.1 High — extra moves can leave the player permanently stuck

**Evidence:**

- Generated campaign queues contain the witness shots; the move budget can exceed the queue length in [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\packages\primal_core\lib\src\procedural\witness_solver.dart:154`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/packages/primal_core/lib/src/procedural/witness_solver.dart#L154).
- Empty queues reject all fires in [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\packages\primal_core\lib\src\engine\reducer.dart:141`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/packages/primal_core/lib/src/engine/reducer.dart#L141).
- `addExtraMoves` only changes the budget in [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\lib\src\state\game_controller.dart:289`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/lib/src/state/game_controller.dart#L289).

**Reproduction:** A valid shot that consumes the last queued prime without clearing the board can leave `shotsRemaining > 0`, `shotQueue.isEmpty`, `isWon == false`, and `isGameOver == false`. A targeted probe reproduced this. Buying a second chance can produce the same condition if the queue is exhausted.

**Recommendation:** Define a clear queue/budget contract. Generate useful additional shots when granting slack or a second chance, or explicitly terminate/offer recovery when no legal shot can be produced. Test both normal slack and every second-chance path.

### 2.2 High — persistent economy and in-game economy are disconnected

The profile owns coins, lives, hammers, and streaks, while `GameState` separately initializes its own values. The game screen displays and spends controller coins, not profile coins; `consumeLife` updates session state; hammer rewards update profile hammers but are not loaded into or deducted from gameplay inventory.

**Impact:** The player can see one balance on the home screen and another during play. Spending, rewards, life loss, and season-pass hammers do not consistently persist or affect the next run. Lives are not enforced as an entry gate or replenished.

**Recommendation:** Establish a single owner for durable inventory and progression. Make spending and reward grants transactional profile operations, and pass explicit session snapshots into the engine.

### 2.3 High — several retention features are disconnected from gameplay

- `discoverNumber()` and `recordWeeklyScore()` are defined in [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\lib\src\storage\player_profile.dart:211`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/lib/src/storage/player_profile.dart#L211), but the reviewed application code does not call them for normal play. Codex discovery and weekly best-score progression therefore do not complete their advertised loops.
- Cosmetic theme values are stored and displayed in the season-pass dialog but are not applied by the reviewed UI.
- Pity losses are tracked in a controller-local `PityEngine`, but `restart()` restores the initial state rather than rebuilding it with the new pity tier. Creating a new controller loses that history. Thus the normal retry path does not reliably apply the advertised assist.
- The saga map uses derived values such as `currentStage + 2` and `currentStage * 3 - 2` rather than actual profile progression, and its chest callback grants coins without granting the advertised hammer or recording a claim in the shown path. See [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\lib\src\ui\screens\primal_game_screen.dart:670`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/lib/src/ui/screens/primal_game_screen.dart#L670).

**Recommendation:** Trace each feature from event → durable state update → visible feedback → reload. Hide unfinished features or label them accurately until their complete loops work.

### 2.4 High — season-pass reward definitions do not match awarded items

[`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\lib\src\storage\season_pass.dart:41`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/lib/src/storage/season_pass.dart#L41) defines reward labels separately from actual fields. For example, tier 2 advertises “250 Coins” on the sky track, but its free-coin value is zero; tier 5 advertises a wildcard on the free track and “500 Coins + 2 Hammers” on the sky track, while the encoded hammer field belongs to the free reward.

[`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\lib\src\storage\player_profile.dart:176`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/lib/src/storage/player_profile.dart#L176) derives sky coins from the free reward rather than storing the advertised sky reward.

**Recommendation:** Model each track as explicit typed reward items and generate the label from those items. Test every tier’s displayed reward against its applied inventory changes.

### 2.5 High — advertised “watch ad” is a free button, not an ad

[`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\lib\src\ui\components\second_chance_dialog.dart:130`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/lib/src/ui/components/second_chance_dialog.dart#L130) labels the option “Watch Ad,” but its callback immediately grants moves. The offline/no-network rule makes an online ad integration inappropriate without a deliberate policy change.

**Recommendation:** Rename it as a free continue, remove it, or design an honest offline alternative. Do not log it as a rewarded advertisement.

### 2.6 Medium — stars and victory rewards are not aligned with actual budgets

Victory stars use fixed thresholds of 15 and 8 remaining shots in [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\lib\src\ui\screens\primal_game_screen.dart:722`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/lib/src/ui/screens/primal_game_screen.dart#L722). Early onboarding levels have budgets of one to three, so their normal wins cannot reach those thresholds. The solver’s printed pars are separate and not used here.

The finale displays `+100 GOLD` but adds 10 session coins per effect, at most eight times, and those coins are not the persistent profile balance.

**Recommendation:** Calculate stars from per-level par/budget, show the actual award, and record it once in the durable profile.

### 2.7 Medium — streak wildcard alters the certified level

At streak three, the controller prepends a wildcard to the witness queue without revalidating the transformed level. In a probe across the 145 base campaign stages, replaying the original witness coordinates against this modified starting queue failed in 144 cases.

This **does not prove those modified levels are unsolvable**—holding or choosing different moves may recover—but the original certificate no longer proves the rewarded configuration is playable.

**Recommendation:** Preserve the certified queue, provide the wildcard as a separate optional resource, or certify the modified state and tutorialize its use.

---

## 3. Algorithms and deterministic simulation

### 3.1 High — 32-bit SplitMix output is severely biased on the Dart VM

[`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\packages\primal_core\lib\src\prng\splitmix64.dart:23`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/packages/primal_core/lib/src/prng/splitmix64.dart#L23) converts the full unsigned 64-bit `BigInt` to `int` **before** masking to 32 bits. On the tested VM, out-of-range conversion saturates; masking afterward produces repeated `0xFFFFFFFF`.

**Observed:** 503/1,000 seeds yielded `0xFFFFFFFF`. Weekly seed derivation uses this output, so many weeks collapse to seed `2147483647`.

**Recommendation:** Mask the `BigInt` to 32 bits *before* conversion. Add known-answer SplitMix vectors and cross-platform VM/web tests. Treat changing the generator as a versioned compatibility change for existing daily/weekly/replay data.

### 3.2 High — deterministic state hashes change across processes

`GameState.stateHash` includes `board.hashCode`; board and tile hashes use `Object.hash` / `Object.hashAll` in [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\packages\primal_core\lib\src\model\board.dart:120`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/packages/primal_core/lib/src/model/board.dart#L120).

**Observed:** Two separate Dart processes produced different board and state hashes for identical data. The hold fallback seeds a PRNG from `stateHash` in [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\packages\primal_core\lib\src\engine\reducer.dart:49`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/packages/primal_core/lib/src/engine/reducer.dart#L49), so this is not merely a diagnostic issue: it can affect gameplay.

**Recommendation:** Define a stable, explicitly specified hash over canonical state bytes and avoid runtime `hashCode` for seeds or cross-process fingerprints. Test in separate processes and across supported platforms.

### 3.3 High — ice hits bypass endless/weekly turn processing

The frozen-target branch returns early in [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\packages\primal_core\lib\src\engine\reducer.dart:162`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/packages/primal_core/lib/src/engine/reducer.dart#L162). It consumes a shot but skips row pressure, queue refill, and the normal post-turn logic.

**Observed:** A weekly state with one shot and one ice layer became an empty-queue, non-game-over state after cracking the ice; the row counter did not advance.

**Recommendation:** Separate hit resolution from common end-of-turn processing so every successful shot advances mode-specific counters and refills consistently. Add tests for consecutive frozen hits and the last queue item.

### 3.4 High — weekly challenge identity breaks at year boundaries

[`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\packages\primal_core\lib\src\model\weekly_challenge.dart:78`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/packages/primal_core/lib/src/model/weekly_challenge.dart#L78) combines an approximated ISO week with the calendar year rather than the ISO week-year. It also returns week 52 for all dates before week 1, including years whose previous ISO year had 53 weeks.

**Observed:** 2020-12-31 was `2020-W53`, while 2021-01-01 was `2021-W52`, despite both belonging to ISO week `2020-W53`. Local-time date arithmetic also creates a daylight-saving risk when deriving day-of-year.

**Recommendation:** Implement a tested UTC ISO week-year/week calculation. Cover year boundaries, 53-week years, and different device time zones.

### 3.5 High — “depth-3 lookahead” is only a match check

[`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\packages\primal_core\lib\src\procedural\endless_engine.dart:171`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/packages/primal_core/lib/src/procedural/endless_engine.dart#L171) checks whether any of the next three shots matches any tile. It does not simulate three moves, check a cascade, or establish future solvability.

The fallback may force a matching factor into one tile, but that still does not prove the board can be cleared or survive subsequent pressure.

**Recommendation:** Either implement bounded reducer-based search with a stated success criterion and tested fallback, or rename the feature and remove guarantees that are not established.

### 3.6 Medium — gameplay random streams are not fully independent

Row generation and refill instantiate new `Pcg32` values from score and shot counters in [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\packages\primal_core\lib\src\engine\reducer.dart:422`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/packages/primal_core/lib/src/engine/reducer.dart#L422). Score changes can therefore alter subsequent rows and shots. The stream-independence test proves only that two independently constructed test generators do not interfere; it does not exercise the actual reducer streams.

**Recommendation:** Store independent, serializable RNG states or counters for board, row, shot, and modifier streams in the game state. Add tests that change one subsystem’s random consumption without changing unrelated sequences.

### 3.7 Medium — random integer sampling has modulo bias

`Pcg32.nextInt()` and `nextIntInRange()` use `%` directly in [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\packages\primal_core\lib\src\prng\pcg32.dart:38`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/packages/primal_core/lib/src/prng/pcg32.dart#L38). The bias is generally small for the current small ranges, but contradicts uniform-sampling claims.

**Recommendation:** Use rejection sampling and validate bounds in release builds, not only with assertions.

### 3.8 Medium — weekly mutation rules and presentation disagree

The weekly mutation descriptions advertise row-clearing prime-7 bursts and triple score for breaking frost in [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\packages\primal_core\lib\src\model\weekly_challenge.dart:46`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/packages/primal_core/lib/src/model/weekly_challenge.dart#L46). The reviewed reducer implements echo and fever-specific behavior, but I did not find implementation of those two advertised effects.

Echo can remove two factors while emitting one `TileDividedEvent`; the UI applies one removal per event, so intermediate animation can disagree with the final board until the final state sync.

**Recommendation:** Implement and test each mutation against its player-facing description, and emit events that fully represent the resulting changes.

---

## 4. Replay, sharing, and certification

### 4.1 High — replay codes do not represent complete runs

[`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\packages\primal_core\lib\src\share\replay_codec.dart:4`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/packages/primal_core/lib/src/share/replay_codec.dart#L4) stores only a seed and fire coordinates:

- Hold/swap actions are not recorded.
- Hammer actions are recorded as `FireAction` in the reducer.
- Mode, stage, rules version, initial modifiers, and initial inventory are omitted.
- The controller always exports `_dailySeed`; campaign and endless runs do not necessarily have the correct reconstructible seed.
- Move count is truncated to one byte, so runs beyond 255 moves cannot round-trip correctly.
- The format assumes a six-column board and masks coordinates rather than rejecting invalid input.

The existing test checks codec round-tripping, not reconstructing an actual mixed-action session from exported data.

**Recommendation:** Version the replay format, include the mode and generation/rules version, encode every state-changing action, validate lengths and coordinates, and verify full replay from a freshly reconstructed initial state.

### 4.2 Medium — daily share identity can be incorrect

The share number uses `year * 1000 + day`, omitting month, and uses the time of sharing rather than the puzzle’s stored date. Different months can have the same displayed number, and a run shared after UTC midnight can be attributed to a different day.

**Recommendation:** Store the actual puzzle date/identifier at creation and use it consistently for generation, display, and sharing.

### 4.3 High — certification and simulation reports overstate what they prove

- [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\packages\primal_core\bin\solver.dart:38`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/packages/primal_core/bin/solver.dart#L38) uses seeds different from those used by `GameController.loadStage`; it treats a nonempty generated witness as certified rather than replaying it in the certifier.
- The printed “par” is a heuristic witness length, **not an established optimum**. Some printed two-star thresholds exceed the level’s entire budget.
- [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\packages\primal_core\bin\sim.dart:8`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/packages/primal_core/bin/sim.dart#L8) does not parse the documented `1..50` range or `--bots`; the requested range happened to fall back to the default 50. It increments the “solvable” count after construction rather than replaying each witness.
- The existing CI workflow does not run the solver or simulation.

The separate targeted probe did replay actual **base campaign** seeds for stages 6–150 and found all 145 witnesses winning on this machine. That is useful evidence, but not evidence for every streak, assist, platform, or later rules version.

**Recommendation:** Have CI replay the exact shipped configurations and fail on any mismatch. Report heuristic witness length as such, validate CLI arguments, and distinguish generated, replay-verified, and optimally solved levels.

---

## 5. UI, accessibility, and player experience

### 5.1 High — accessibility and audio settings do not control the active services

[`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\lib\src\state\settings_controller.dart:3`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/lib/src/state/settings_controller.dart#L3) describes settings as persistent, but stores them only in memory.

The gameplay screen constructs sound with the initial `soundEnabled` value and constructs haptics enabled by default. Later setting changes do not rebuild those services. The screen also directly calls haptics separately from `AdaptiveAudioEngine`, which itself triggers haptics. Thus a sound toggle is not an independent, reliable haptic toggle.

Reduced motion is present in a standalone `AnimationQueue`, but the actual game screen implements its own delays, shaking, projectiles, and repeating animations without using that setting or the system reduced-motion preference.

**Recommendation:** Persist settings, make services consult current preferences, separate sound and haptic responsibilities, and implement a real reduced-motion playback path including the OS preference. Test toggling settings during an active game.

### 5.2 High — board cells lack meaningful screen-reader and keyboard interaction

[`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\lib\src\ui\components\game_board_view.dart:122`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/lib/src/ui/components/game_board_view.dart#L122) uses `GestureDetector` and custom painting for cells without semantic labels describing coordinates, factors, ice, blockers, or whether the active shot can target them. Custom-painted prime shapes are not inherently understandable to screen readers.

The grid’s available cell size depends on the viewport; there is no demonstrated guarantee of 48×48 logical pixels on small displays.

**Recommendation:** Add semantic labels/actions and keyboard focus/navigation for cells, provide a non-color textual representation, and verify target sizes, screen readers, large text, and constrained layouts on devices. The existing visual shape alternatives are a good foundation but do not establish accessibility compliance.

### 5.3 Medium — localization exists but is effectively disabled

[`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\lib\main.dart:33`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/lib/main.dart#L33) hardcodes English and only supports `Locale('en')`; many screens also use literal English strings. The settings controller contains a Persian locale, but it is not connected to `MaterialApp`.

**Recommendation:** Decide whether Persian is a supported product requirement. If so, wire the selected locale, localize all player-facing strings, test RTL layouts and numeral formatting, and remove duplicate/generated localization ambiguity.

### 5.4 Medium — audio feature claims exceed implementation

[`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\lib\src\audio\adaptive_audio_engine.dart:39`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/lib/src/audio/adaptive_audio_engine.dart#L39) describes a two-stem interactive engine, but it delegates to system clicks; the frequency calculations are not used to synthesize the described music or pitch progression.

**Recommendation:** Either implement the audio experience under the offline constraints or describe the current system-click behavior accurately. Validate platform differences, since system sounds may vary.

### 5.5 Medium — gameplay screen has excessive responsibilities and synchronous work

`PrimalGameScreen` is roughly 1,250 lines and coordinates profile mutation, navigation, timers, event playback, audio, VFX, onboarding, rewards, and dialogs. Level generation is synchronous in `GameController.loadStage` and daily loading.

**Risk:** The measured desktop generation time does not establish low-end-device frame performance; some test runs are allowed up to 200 ms, well beyond a single frame. The large screen also makes lifecycle, animation ordering, and independent testing harder.

**Recommendation:** Separate session orchestration, presentation-event playback, profile transactions, and navigation. Profile generation on low-end targets and move expensive work off the UI isolate where appropriate. Keep the documented impact-before-contagion timing invariant in integration tests.

---

## 6. Architecture and release quality

### 6.1 Medium — game state is not deeply immutable

[`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\packages\primal_core\lib\src\model\game_state.dart:11`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/packages/primal_core/lib/src/model/game_state.dart#L11) exposes mutable lists for shots, history, and moves; the constructor does not defensively copy them. External code can mutate a supposedly immutable snapshot and invalidate undo/replay assumptions.

The controller also maintains a second `_history` in addition to reducer history. Reducer history recursively retains previous snapshots, so long endless sessions can retain substantial state; this is a performance risk that needs measurement.

**Recommendation:** Defensively freeze collections, make history ownership explicit, cap or compact undo history, and add mutation and long-session memory tests.

### 6.2 Medium — release safeguards have gaps

[`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\.github\workflows\release.yml:144`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/.github/workflows/release.yml#L144) checks APKs for INTERNET permission and verifies signatures, which is valuable. However:

- The AAB is not independently inspected for merged permissions.
- A failing `aapt2` invocation inside the conditional can be mistaken for “permission not found” unless command success is checked separately.
- The release does not check that the repository is private or that both package versions match the tag.
- A local release build falls back to debug signing if key properties are missing in [`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\android\app\build.gradle.kts:43`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/android/app/build.gradle.kts#L43).
- CI uses moving SDK channels/action tags in places, reducing reproducibility.

**Recommendation:** Fail closed on inspection errors, inspect the AAB-derived manifest as well as APKs, assert the repository/version policy, prohibit debug-signed release builds, and pin the intended toolchain and actions. No release artifact was built or inspected during this review.

### 6.3 Medium — telemetry cannot support the advertised offline funnel analysis

[`C:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal\app\lib\src\telemetry\telemetry_service.dart:24`](C:/Users/Workspace/AppData/Roaming/MobaXterm/home/saha96/Primal/app/lib/src/telemetry/telemetry_service.dart#L24) only prints in debug mode; release builds retain no local events. The completion metric also calculates shots used as `30 - remaining`, even though actual budgets differ—an existing widget test logged 30 shots for a one-shot tutorial victory.

**Recommendation:** If offline analytics is desired, define a privacy-preserving, bounded local event store and an explicit user-controlled export workflow. Otherwise describe it as debug logging. Derive metrics from actual session counters.

---

## 7. Testing gaps

Passing tests are meaningful for the behavior they cover, but the current suite misses several critical boundaries:

1. **Persistence:** Android sandbox, browser storage, restart survival, interrupted writes, concurrent saves, corrupt data, and migration.
2. **Real game flow:** Existing profile → start game → win/loss → return home → restart; profile/session economy reconciliation.
3. **Queue exhaustion:** Bonus moves, second chance, ice hits, holds, and a board with no valid active shot.
4. **Determinism:** Published PRNG vectors, separate-process hashes, VM-versus-web sequences, full real-session replay including all actions.
5. **Calendar:** ISO week-year and DST boundaries; daily sharing across UTC midnight.
6. **Feature integration:** Actual weekly score recording, codex discovery, season reward delivery, pity retry, streak-modified level validity.
7. **Accessibility:** Semantics, keyboard interaction, reduced motion, runtime settings changes, large text, small screens, RTL, and actual screen readers.
8. **Release:** Installed release persistence, merged APK/AAB permissions, signing identity, and offline startup.
9. **Performance:** Low-end-device frame times, memory growth during long endless sessions, and worst-case generation.

Some property tests also provide weaker guarantees than their names suggest. For example, the “tile invariant” test constructs tiles with at least two factors and checks that they have at least two; it does not exercise reducer transitions. Same-process replay-hash tests cannot reveal cross-process hash instability.

---

# Recommended remediation sequence

## Release blockers

1. Replace the split/global profile ownership with one injected, initialized profile.
2. Fix platform-specific persistence and make saves ordered, recoverable, and observable.
3. Unify durable currency, lives, hammers, streaks, and reward transactions.
4. Fix empty-queue recovery and route ice hits through common end-of-turn logic.
5. Fix SplitMix conversion and replace runtime hashes used in deterministic gameplay.
6. Ensure sensory settings—including reduced motion—actually control active gameplay.

## Next milestone

7. Repair replay format and weekly calendar identity; version deterministic rules and replay compatibility.
8. Connect or remove unfinished codex, weekly score, pity, theme, and season-pass functionality.
9. Replace misleading solver/lookahead/certification claims with tested guarantees.
10. Correct star thresholds, reward labels, second-chance copy, and daily share identifiers.
11. Add semantic board interaction and test responsive layouts and assistive technology.

## Ongoing quality work

12. Split the large gameplay screen and establish a single event-playback architecture.
13. Harden release verification for APK and AAB, signing, versions, and privacy policy.
14. Add end-to-end and cross-platform regression coverage before expanding content.
15. Calibrate difficulty through representative playtests and trustworthy simulations; the observed 12% bot win rates alone do not establish human difficulty.

The immediate priority is **data integrity and recoverable game flow**. New levels or retention features would amplify player harm until those foundations are corrected.