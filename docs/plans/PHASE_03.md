# Phase 03 plan: Advanced traversal

_Planning task `PLAN-03`. Written 2026-12-27 by a `claude-opus-5-5` (effort max) planning session (the Fable
fallback of D-028) at repository HEAD `4dfbb29` on `dev/fourward-autonomy`, after `GATE-02` passed (PASS on
2026-12-26 at 23:49:20Z, `reviews/GATE-02-2.json`). Nothing described here is built yet._

Short names as in `docs/plans/PHASE_02.md`: **MASTER** is `MASTER_PROMPT.md`; 01 to 13 are the documents of
`Fourward_Development_Pack_V5_3/`; **TD-nnn**, **A-nnn** are entries of `docs/TECHNICAL_PLAN.md`; **KI-nnn** of
`docs/KNOWN_ISSUES.md`; **D-nnn** of `development/autonomy/DECISIONS.md`; **ARCH** is `docs/ARCHITECTURE.md`.
The exact fields of every task are those returned to the supervisor as `proposed_tasks`; the table of section 5
summarises them. Commands and outputs of this session: `development/autonomy/evidence/PLAN-03/COMMANDS.md`.

## 1. Deliverable and gate

**Deliverable** (05): "Grinding, transfers, drafting, routes and technical shortcuts; start with 5–8 authored
segments."

**Gate `GATE-03`.** The two criteria of 05 (split into three rows so that each has one owner) and the standing
criteria that every phase gate of this mission carries (`tasks.json`, `GATE-03`):

| ID | Criterion |
|---|---|
| G1 | The safe baseline route and the technical route both finish (automated runs), by the definition of section 4.1 |
| G2 | No checkpoint skip (validation tests), by the definition of section 4.2 |
| G3 | No impossible input (validation tests), by the definition of section 4.3 |
| G4 | All phase tasks PASSED with independent review; no open critical or major issue for this phase |
| G5 | Godot import and automated tests pass on the gate snapshot (exact commands and output recorded); the default test run stays under 60 s |
| G6 | Performance measured for this phase on an exported release build and recorded in `docs/PERFORMANCE_REPORT.md` against `docs/PERFORMANCE_BUDGETS.md`; no unresolved regression and no relaxed budget (05; 09) |
| G7 | `docs/DEVELOPMENT_STATUS.md` accurate; no unverified claims; no future-backlog scope, extra maps or modes |
| EXT1 | External: lower-spec hardware (KI-003); human feel of rails, routes and drafting (KI-007) |

**Further Phase 03 duties from the pack**, all owned in section 5:

- 01: "Rail grinding and parkour" (whole section); "Slipstream / overtaking" (whole section); "Perfect actions"
  rows *Rail grind* (10) and *Perfect route transition* (20); "Inputs": the airborne priority of Space starts with
  the grind hop; "Baseline movement": "support segment curves, lane count changes and route transitions";
  "HUD and audiovisual feedback": the GRIND callout; "Acceptance tests" bullets 1 (for the new windows), 3 (for the
  new sources), 5 (rail entry, transfer, exit, fall, rejoin), 6 (slipstream) and 7 (with the new sources).
- 03: "Build 5–8 greybox templates first"; "Route types and tradeoffs" (main, elevated, risky; the power route
  needs a card and is Phase 06); "Segment data and assembly" (definitions, the first reachability checker; the
  generator, manifest and seed sweep are Phase 04); "Progress and finish" (whole section); "Hazard readability"
  (broken track, rail transfer cue); "Map acceptance" bullets 1, 3 (without the power route), 4 (without card
  builds) and 5.
- MASTER 6 (the camera "smoothly follows curves and branches"), MASTER 8 ("Alternative routes rejoin ... No bypass
  of required checkpoints or finish validation. At least one safe baseline route through every layout"), MASTER 15
  (the route display of the debug tools), MASTER 16 (the living document `TRACK_SEGMENT_GUIDE.md`).
- 06 experiment "Are routes meaningful?" without cards; 09 "benchmark ... on elevated branches and during
  four-player late-race effects".
- The Phase 03 rows of ARCH section 5: Movement ("rails, transfers, route connectors"), Race ("RaceProgressTracker:
  branches and checkpoints across them"), Camera ("curves and branches"), FLOW and skills ("SkillActionValidator:
  grind, transfers, slipstream, route transitions"), Track generation ("segment definitions, registry, 5 to 8
  authored segments, first reachability checker"); TD-005 consequences ("Branch lengths need mapping tests so that
  ranks do not jump at a merge").

## 2. Starting state and what Phase 02 hands over

Verified in this session (COMMANDS sections 1 to 3): the deterministic 60 tick/s simulation with the FLOW economy
(`SNAPSHOT_VERSION` 5), the greybox course (one straight route of 760 m, finish at 720 m, three checkpoints, 70
proxies, 41 skill opportunities and one marked launch), 14 Phase 01 scripts and the Phase 02 safe and skilled
scripts with pinned hashes, the race screen, follow camera, placeholder rig, HUD with FLOW panel and callouts,
effects, 18 synthesised cues, the benchmark harness with the stress corridor. `MotionState` already carries
`route_id` (always 0) and the modes `GROUNDED`, `AIRBORNE`, `SLIDING`, `RECOVERING`; `RaceCourse` is "one
straight route ... Phase 03 adds curves and branches" (ARCH 4.16); `centerline_transform` is the one place where
track-local coordinates become world coordinates (TD-005). `scripts/track_generation` does not exist.

| Hand-off | Source | Owner task |
|---|---|---|
| The default test run reads 59.3 to 60.2 s against its rule of 60 s; no Phase 03 suite fits | KI-066 | 1 |
| Branches, checkpoints across them, lane counts, elevation; the curved centreline | TD-005; ARCH 4.16, 5 | 2 (simulation), 8 (curves are presentation only) |
| `GrindState`, rails, transfers, route transitions in the validator | 01 "Implementation contracts"; ARCH 5 | 3 |
| Slipstream, through the passive-gain path of the meter | 01; `docs/FLOW_SYSTEM.md` | 4 |
| `TrackSegmentDefinition`, registry, 5 to 8 segments, first reachability checker | 03; ARCH 5 | 5, 6 |
| The row of `02-flow-audio-cues` in `docs/FLOW_SYSTEM.md` section 13 | KI-072 | 3 (the first task that extends that file) |
| The safe placement after a major hit is not shown on a course | KI-050 | 5 (a standing major hazard), 8 (its capture) |
| Camera avoidance pull-in step; head above the V2 band on a ramp | KI-048, KI-067 | 8 |
| The open deferred item `02-phase02-performance-fix1-2`: 287 against 285 draw calls (R19 item 3) | KI-071; D-030; `DEFERRED.md` | 9 (the root-cause fix of the effects), 11 (re-measured and judged) |
| FLOW tunables of the Phase 01 corridor race and of `latency_cost.gd`; the budgets with the FLOW items | KI-064, KI-069 | 11 |

## 3. Conventions that bind every Phase 03 task

1. **Phase 01 and 02 conventions carry over** (`docs/plans/PHASE_01.md` section 3, `docs/plans/PHASE_02.md`
   section 3): the layers and rules R1 to R12 of ARCH section 3 (`scripts/track_generation` is layer S; task 5
   records its place in the order core, movement, flow, race, track_generation in a TD entry and adds it to the
   architecture scan); the tick rate is data and every simulation suite runs at 60 and 120 ticks/s; tunables are
   typed Resources whose defaults a data suite checks against a table that cites 01, 03 or the TD entry;
   registers are appended (the next free numbers are TD-057, KI-073); engine APIs are checked in
   `.godot/engine_docs`; rendered runs need an unlocked desktop (KI-022).
2. **Server-shaped.** Every route change, grind, transfer, draft and reward is decided inside
   `RaceSimulation.step` from ticks, inputs, track-local positions and swept geometry, never from a world position,
   a camera or a client claim (01 "Implementation contracts"; TD-005). Every new field is part of `RacerState` or
   `MotionState` and of the canonical bytes; the snapshot version rises with each layout change and old bytes are
   refused; restore and replay never pay twice.
3. **Every grant and every refusal carries a reason** in the bounded skill log (Phase 02 convention 3). New event
   types are appended to `RaceEvents.ORDER`; none is renamed.
4. **Regression anchor.** The greybox course and the stress corridor are single-route courses and stay
   bit-identical in behaviour: the free-run and hazard-run pins of `MotionState`, the finish ticks and fractions
   of the 14 Phase 01 scripts (3794 at 60 ticks/s for the ten clean ones) and of the Phase 02 safe and skilled
   scripts (3794 and 3442 at 60, 7589 and 6885 at 120). A race pin (a state hash) changes only by the re-pin
   procedure of `docs/TESTING_GUIDE.md` section 9.3, with old and new values and the reason in the evidence; a
   finish tick or fraction never changes.
5. **Test time.** After task 1, every task records `run_msec` before and after its work; the default run stays
   under 60 s. Long sweeps go behind `-- --long` or into a tool whose JSONL output is kept as evidence.
6. **Documents.** `docs/TRACK_SEGMENT_GUIDE.md` (created by task 5) holds the segment data, ids and authoring
   rules; `docs/FLOW_SYSTEM.md` the rules of rails, transitions and slipstream as built; each task extends ARCH
   sections 4 and 5, adds its TD entries and one row of a "Phase 03 task log" in `docs/DEVELOPMENT_STATUS.md`
   (task 1 creates the table), and updates the `docs/KNOWN_ISSUES.md` entries it opens or closes.
7. **No speculative infrastructure.** Nothing for cards, the power route, the generator, the manifest, AI,
   networking or final art is built (section 10); data fields that only a later phase fills are not added.

## 4. Definitions fixed before anything is measured

A builder cannot change these; a reviewer applies them as written. "Clean" is the Phase 01 definition: a
validated finish with 0 hits, falls, recoveries, stalled ticks, overlap ticks and engine errors. "Both rates" is
60 and 120 ticks/s; "both speeds" is the base speed of 12 m/s and the cap of 18 m/s (`RaceSetup.speed_scales`, as
the Phase 01 script `clean_18`). **The Phase 03 course** is the fixed course that task 5 assembles from the eight
templates of section 4.6.

### 4.1 Safe baseline route and technical route finish (G1)

- **Safe baseline run:** a recorded script on the Phase 03 course that stays on the main route, avoids every hazard
  with a safe action outside every perfect window, never holds E, never presses Shift, never enters a rail, a
  branch or a shortcut, and finishes clean at both rates. **Safe cap run:** the same rules at 18 m/s, clean at both
  rates (03: "Author tests for at least one baseline path at maximum supported speed without needing cards").
- **Technical run:** a recorded script on the same course, seed and baseline tunables, with no cards, that takes
  every technical alternative of the course: the elevated branch at the U06 fork through its technical connector,
  the rail entry of R02, the rail transfer of R03, the marked drop of R04 and its rejoin, and the F01 shortcut;
  it uses the skill actions the course offers and finishes clean at both rates. The grind, the transfer and the
  route transitions are each credited once per opportunity id.
- **Recovery run:** the technical script with one crash on the elevated branch (a hit or a fall); the racer
  recovers on its route or at a validated anchor behind it, rejoins and reaches a validated finish (03 map
  acceptance: "demonstrated with rejoin and recovery").
- **Pass:** every run reaches a validated finish (every checkpoint in order, then the finish gate) as stated, the
  effective forward speed never exceeds 18 m/s, a repeat gives equal hashes, the committed scripts replay to the
  same finishes in a default-run test, and the comparison tool exits 0. **The technical clean finish is strictly
  earlier than the safe one at both rates** (the deliverable names technical *shortcuts*; 03: "shorter time if
  executed correctly"). The times of the safe, technical, risky-shortcut and recovery runs and the FLOW by source
  are recorded in `docs/BALANCE_NOTES.md` beside the illustrative branch timings of 03 (06 "Are routes
  meaningful?"); a dominant or useless route is a balance finding with a tuning proposal, never a redefinition of
  this gate. Scripts are pressed by a pilot tool, never by an AI.

### 4.2 No checkpoint skip (G2)

On every template alone and on the Phase 03 course, on every route, at both rates and both speeds:

- **C1 Gates in order on every route.** A racer advances its stage only by crossing the gate of its own stage, on
  the route it is on, in order. A gate of another route, or a later gate, changes nothing.
- **C2 Connectors stay in the stage.** No fork, merge, drop, rail entry, rail exit, rail transfer or route
  transition moves a racer to a position of another stage. `problems()` of the course refuses such a connector with
  a named reason (negative fixture), and no run ever makes such a move.
- **C3 Rails.** A gate crossed while grinding counts like a gate crossed on foot; rail hopping never skips a gate
  and never re-opens a paid opportunity id.
- **C4 Recovery.** A hit or fall on any route puts the racer at a validated anchor at or behind its last valid
  mapped progress and never beyond its next gate; stage and paid ids are unchanged.
- **C5 Finish.** A racer finishes only by crossing the finish gate, after every checkpoint in order, on a route that
  the finish gate spans; the finish gate spans every route that reaches it.
- **C6 Seeded fuzz.** At least 2,000 seeded random input sequences per rate over the whole course and every route
  (E, Shift and JUMP_CONTEXT included): an independent observer that knows only the gate positions recomputes the
  stage from the per-tick trace of route and position and agrees with the simulation in every tick; no run
  finishes without every checkpoint; the FLOW of each run stays at or below the bound of its distinct
  opportunities (Phase 02 E4).
- **C7 No rank jump at a merge.** Mapped progress is monotonic along every route and continuous across every fork
  and merge: across a route change it differs from the value before by at most the progress of that tick's
  movement. Two racers that reach a merge in the same tick from different routes rank by the rules of TD-005
  without a jump.

### 4.3 No impossible input (G3)

On every template alone and on the Phase 03 course, on every route, at both rates and both speeds:

- **I1 Reachability.** From every state that a racer can be in after it has passed the previous hazard row safely
  (the reachable set of route, lane, mode and timers), the next row has a safe continuation with baseline movement
  only: lane changes of 0.16 s with the queue cap, jump, slide, buffers; no E, no Shift, no card. Proven by the
  first reachability checker of task 6 (03 "graph connectivity with reachability simulation at baseline movement
  ... conservative timing buffers at speed cap ... safe spawn recovery validation"), whose every reported safe path
  is replayed in `RaceSimulation` without a hit.
- **I2 Feasible sequences.** No row requires a lane change, jump or slide that the movement cannot complete between
  the previous safe action and the latest safe initiation (slide duration, jump air time, landing, lane-change
  duration), and no tick requires two contradictory actions (jump and slide); JUMP_CONTEXT consumes one action per
  press.
- **I3 Windows.** Every authored window (perfect dodge and slide, trick, landing, rail entry, rail transfer, route
  transition) is at least its data value rounded to ticks and at least one tick wide, opens in a state of the
  reachable set and closes no later than the last safe initiation; an input inside it succeeds, a safe input
  outside it gives no bonus, a late input collides normally (01 acceptance bullet 1).
- **I4 Branch preview.** For every fork, at 18 m/s, the distance from its preview marker to its commit point (the
  last lane-change start that still selects a route) gives a racer in any lane time to reach the lane range of
  every route of the fork: (commit − preview) / 18 m/s ≥ `min_reaction_seconds` + (the largest number of lane
  changes needed) × 0.16 s. `min_reaction_seconds` is data; its plan value, at least 0.5 s, is recorded with its
  reason in a TD entry by task 5 (03: "Branch preview arrows ... provide enough reaction time at maximum speed").
- **I5 Rails and connectors.** Every rail entry is reachable by a baseline jump or a route entry from the reachable
  set; every transfer is reachable inside its window; every exit leads to a surface or to a validated fall
  recovery; a rail never forces a hit (its required clearance holds); every technical connector has a baseline
  alternative (03: "All mandatory access points have baseline alternative").
- **I6 Recovery anchors.** Every anchor of every route lies at or behind the progress it serves and never beyond
  the next gate; a racer placed there with its protection is not hit again during it and has a safe continuation
  before the next row (01 "Prevent repeated collision at the same recovery location").
- **I7 Negative fixtures.** Deliberately broken templates or courses are refused, each with its named reason: an
  unsolvable row, a sequence of I2 that cannot be completed, a window of zero ticks, a rail entry out of jump
  reach, a transfer that needs a lane change faster than 0.16 s, an anchor beyond a gate, a preview shorter than I4,
  a neighbour whose entrance does not match the exit before it, and the connector of C2.

### 4.4 Rules taken from 01 as starting data (all tunable, TD-007)

- **Rail grind.** Rails are authored course data on a route: s range, lateral line, height profile, entry volumes
  with s, lateral and height tolerances, a minimum entry speed, a rail speed cap, required clearance, the target
  exit, and transfer connectors between rails with a window. Snap only inside the entry tolerance with suitable
  velocity, from a valid jump or a route entry. On the rail forward travel continues, at most at the rail cap; a
  lane input changes nothing except at a marked transfer connector; Space (JUMP_CONTEXT) is the grind hop, first in
  the airborne priority of 01 (grind hop, then the landing window, then the trick window), one action per press.
  Exit at the designated end, by a hop, or by a fall with the fall recovery. Reward: **10 base FLOW** once per rail
  id after the designated section is completed or the racer exits cleanly; none after a fall. 01 gives no numbers
  for tolerances, entry speed, rail cap or transfer window: task 3 records plan values with reasons in a TD entry.
- **Perfect route transition.** An authored technical connector (a rail transfer, or a connector of the route
  graph marked technical) traversed with its timing and clearance condition pays **20 base FLOW** once per id; a
  traversal outside the condition still moves the racer if it is physically possible, without the bonus.
- **Reward rules of Phase 02 apply unchanged:** stable `(race, player, opportunity, action)` keys in the ledger,
  reward groups, the per-hazard cap of 40 after the multiplier, the combo multiplier by the tier before the
  increment, no reward at a full meter except combo progress (`docs/FLOW_SYSTEM.md`).
- **Slipstream.** A racer behind a rival on the same route, with a forward gap of 2 to 8 m and a lateral offset of
  at most 0.8 m, earns **3 FLOW/s after 0.5 s** of continuous draft, at most **12 FLOW per continuous encounter**;
  a new encounter needs **2 s outside the eligible range**; no reward through walls (a solid proxy between them),
  across routes or levels, or behind anything but a racer; passive: no combo step and no refresh of the combo
  grace; nothing at a full meter. It is decided from the states of all racers after the movement of the tick,
  independent of slot order, and adds no speed (01 gives FLOW only).
- **Slipstream guards (task 4), at both rates:** **D1** accrual and cap: no FLOW in the first 0.5 s, then 3 FLOW/s,
  exactly 12 per continuous encounter, with the boundaries tested on both sides (gaps 2 and 8 m, lateral 0.8 m);
  **D2** renewal: no new encounter before 2 s outside the range, and a leader-swapping loop over 60 s pays at most
  12 per encounter so separated; **D3** zero across routes or levels at overlapping track-local positions, through
  a solid proxy, and behind a hazard; **D4** passive: the combo and its grace never change, and a full meter gets
  nothing; **D5** order independence: permuting the slots gives every racer the same FLOW; **D6** a snapshot
  restore or replay inside an encounter pays nothing twice, and a solo race is unchanged.

### 4.5 The route model (TD-005, binding for tasks 2 to 8)

- A course holds **routes**: the main route 0 and branches, each with its own length, lane count (2 to 5, lane width
  2.2 m), elevation profile (simulation data, used by drops) and a centreline shape that only the presentation
  reads (`centerline_transform` stays the one world mapping; a curve changes nothing in the step).
- **Connectors** move a racer between routes inside a tick: a **fork** (a lane range of route A continues as route
  B with a lane map, chosen by the lane at the fork), a **merge** (the end of route B continues on route A with a
  lane map) and a **drop** (route B ends above route A; the racer becomes airborne, its height re-based by the
  elevation difference). A lane change stops at the edge of the racer's route.
- **Gates** (checkpoints and finish) have a position on every route that is active at that stage boundary.
  **Progress anchors** (forks, merges, gates) give positions on different routes one shared mapped progress;
  mapped progress is piecewise linear and monotonic between consecutive anchors along each route.
- **Recovery anchors** belong to routes. A respawn never moves a racer beyond its next gate or ahead of its last
  valid mapped progress.
- The change is additive: every existing caller of `RaceCourse` (race screen, camera, visuals, debug, benchmark,
  capture) keeps compiling and behaving unchanged until task 8 draws several routes.

### 4.6 The eight segment templates

From the 28 templates of 03, in district order, so that every Phase 03 mechanic appears once and Phase 04 can
extend the set. Each is a `TrackSegmentDefinition`; the scene field stays empty, the greybox is drawn from data.

| # | 03 id | District | Role in Phase 03 |
|---|---|---|---|
| 1 | S01 Start platform | Station | Five lanes, start grid, warm-up rows |
| 2 | U05 S-curve | Railway | Curved centreline; a qualified Powerstep sequence beside a safe line |
| 3 | U06 Viaduct split | Railway | Fork with branch preview: the main route and the entry to the elevated 3-lane branch through a technical connector |
| 4 | R02 Rail entry | Rooftop | Elevated branch: tagged grind entry and a normal path; main route: ordinary rows |
| 5 | R03 Rail transfer | Rooftop | Two rails and the one transfer between them (01: "Begin with two rails and one transition"); a gate on both routes |
| 6 | R04 Drop and roll | Rooftop | Marked drop back to the main route with its perfect landing; the merge; a standing major hazard for KI-050 |
| 7 | F01 Skyline fork | Finale | Risky 2-lane shortcut beside the safe route; rejoin |
| 8 | F02 Finish straight | Finale | Final boost opportunity; the finish gate across all routes |

The main route of the assembled course takes 45 to 75 s at 12 m/s (03: 600 to 900 m baseline). Every route has
recovery anchors; at least one checkpoint gate lies inside the elevated branch, so a gate on two routes is tested.

## 5. Decomposition

Twelve tasks. Simulation, movement, FLOW, generation, visual integration and performance are Fable work by 11
section C and D-027 (F classes; the supervisor routes them to the D-028 fallback while the Fable scope is capped).
Task 1 (tests only) and task 10 (cues under the approved interface of TD-056) are bounded work (O); task 12 is
documentation (S). Every task is reviewed (D-008).

| # | Task id | Class | Major | Visual | Prerequisites | Deliverable |
|---|---|---|---|---|---|---|
| 1 | `03-test-time-budget` | O | no | no | `PLAN-03` | Default run at most 50 s with every proof kept (KI-066); the Phase 03 task log |
| 2 | `03-route-graph` | F0 | yes | no | 1 | Routes, connectors (fork, merge, drop), lane counts, elevation, gates on every route, shared progress anchors, recovery on branches, course validation (C1, C2, C4, C5, C7) |
| 3 | `03-rail-grinding` | F0 | yes | no | 2 | `GrindState`, rails, grind hop, transfers, technical connectors; grind 10 and route transition 20 in the validator (C3); KI-072 |
| 4 | `03-slipstream` | F1 | yes | no | 2 | Drafting through the passive gain with its guards D1 to D6 |
| 5 | `03-segment-templates` | F1 | yes | no | 3 | `scripts/track_generation`: definitions, registry, assembler, the eight templates and the Phase 03 course, `docs/TRACK_SEGMENT_GUIDE.md` |
| 6 | `03-traversal-validation` | F0 | yes | no | 5 | The first reachability checker; the G2 and G3 suites, the guard tool and its control |
| 7 | `03-route-runs` | F1 | yes | no | 4, 6 | Safe, safe cap, technical and recovery scripts; the comparison tool (G1); 06 route experiment in `docs/BALANCE_NOTES.md` |
| 8 | `03-route-visuals-camera` | F2 | yes | yes | 7 | Greybox drawing of curves, routes, rails and previews; the course playable from the shell; the camera across curves and route changes; route display; captures |
| 9 | `03-traversal-feedback` | F2 | yes | yes | 8 | GRIND, transfer and route-transition callouts, rail lean and sparks, draft indicator, progress binding; FLOW effects in at most three multimeshes per racer (KI-071) |
| 10 | `03-traversal-audio-cues` | O | yes | no | 3, 4 | Synthesised cues for grind, transfer, route transition and draft |
| 11 | `03-phase03-performance` | F2 | yes | no | 7, 9, 10 | Entry 4 of `docs/PERFORMANCE_REPORT.md` on exported builds with the traversal items; Phase 03 budget section; the deferred item re-judged; KI-064, KI-069 |
| 12 | `03-status-docs` | S | no | no | 11 | Gate-ready status with the matrix G1 to G7 and EXT1, known issues, `docs/GAME_DESIGN.md`, roadmap, README |

Why these cuts:

- **1 first**, because the default run has no room (KI-066), and it changes tests only, never what they prove.
- **2 is the graph without rails**: every rule of routes, gates and progress can be proven on small fixture
  courses with plain running, jumping and falling; rails (3) then add one motion mode and two reward sources on
  top, so each review reads one set of rules against 01 and 03. Slipstream (4) needs only the route identity of 2
  and is reviewed alone.
- **5 after 3**, because the templates need routes, rails and connectors as data; **6 owns G2 and G3** and **7 owns
  G1**, each with one tool, after every source exists (the Phase 02 pattern of tasks 6 and 7). Defects that 6 finds
  in templates or rules are fixed inside 6; 7 records its scripts on the validated course, so they are not broken
  by later fixes.
- **8 after 7**: its captures of grinds, transfers and drops play the committed scripts of 7. **9** is the feedback
  on top of the drawn course; it also owns the root-cause fix of the deferred draw-call item, because it adds the
  grind sparks to the same effect pools and must not add draw calls (KI-071). **10** keeps audio out of the visual
  review. **11** measures last, on final content, effects and cues.
- **Curves** are presentation only (TD-005), so they belong to 8; the simulation of 2 never reads them.

## 6. Ordering

```
PLAN-03 ─ 1 test-time ─ 2 route-graph ─┬─ 3 rail-grinding ─ 5 segment-templates ─ 6 traversal-validation ─┐
                                       └─ 4 slipstream ───────────────────────────────────────────────────┤
          ┌───────────────────────────────────────────────────────────────────────────────────────────────┘
          └─ 7 route-runs ─ 8 route-visuals-camera ─ 9 traversal-feedback ─┐
             10 traversal-audio-cues (after 3 and 4) ──────────────────────┼─ 11 phase03-performance ─ 12 status-docs ─ GATE-03
```

Read it as prerequisites: 7 needs 4 and 6; 10 needs 3 and 4 and may run anywhere after them; 11 needs 7, 9 and 10.
Simulation before presentation; gate evidence after every source; measurement after the final content.

## 7. How each gate criterion will be evidenced

| Gate | Produced by | Evidence the gate reviewer can check and repeat |
|---|---|---|
| G1 | 7 (on 2 to 6) | `route_comparison.jsonl` (per run and rate: route ids taken, finish tick and fraction, hashes, FLOW by source, clean flags, technical minus safe time) from one command that exits 0 only if 4.1 holds; the replay test of the committed scripts in the default run; `docs/BALANCE_NOTES.md` |
| G2 | 2, 3 (own rules), 6 | Default-run suites C1 to C7; `traversal_guards.jsonl` of the guard tool with its one-line command and summary; the run with an injected gate-skipping connector that must exit 1 |
| G3 | 5 (safe options), 6 | Default-run suites I1 to I7; the reachability report in the guard tool output; each negative fixture with its named reason; the cross-check replay of the checker's paths |
| G4 | supervisor; 12 | A review record for every build task; `PLAN-03` examined at the gate |
| G5 | every task; 12 | Import and test output on the final tree, `run_msec` under 60 s |
| G6 | 9 (effects fix), 11 | Entry 4 against entry 3 with the comparison tool, the Phase 01 file with the R19 accounting, the Phase 02 and the new Phase 03 additions files; rules written before the runs; the deferred item re-judged; no budget changed except by the derivation of `docs/PERFORMANCE_BUDGETS.md` section 6 |
| G7 | every task (log row); 12 | The rewritten head of `docs/DEVELOPMENT_STATUS.md` with its matrix and a consistency check |
| EXT1 | 7, 11, 12 | Reported unverified: lower-spec hardware; the feel of rails, transfers, drafting and branch choice |

## 8. Risks and mitigations

| # | Risk | Mitigation |
|---|---|---|
| P1 | The default run crosses 60 s (59.3 to 60.2 s now; Phase 03 adds many suites) | Task 1 first with a target of 50 s; convention 5 for every later task; long sweeps in tools |
| P2 | The route graph changes the behaviour of single-route courses | Additive model (4.5); the regression anchor of convention 4 in every simulation task |
| P3 | A connector, rail or recovery skips a checkpoint | Gates on every route, the stage-preserving rule C2 refused by `problems()`, the fuzz with an independent observer (C6), negative fixtures |
| P4 | Ranks jump at a merge | Shared progress anchors (4.5), continuity tests (C7), the four-racer run of task 7 |
| P5 | Rail and transfer windows are impossible at 18 m/s or trivially wide | Windows derived from speed and tolerance; I3 and I5 at both speeds and rates; plan values with reasons in a TD entry |
| P6 | Snapshot changes and drafting change the hashes of every race with rivals (captures, scripted runs, stress race) | Re-pin procedure with old and new values (convention 4); finish ticks of solo scripts never change; the perf task records the effect on the stress race |
| P7 | The reachability checker and the simulation disagree | Every safe path that the checker reports is replayed in `RaceSimulation` (I1); a disagreement is a defect fixed in task 6 |
| P8 | The technical route is not faster than the safe one | Task 7 tunes the segment data with recorded evidence; the definition of 4.1 is never redefined (06: "iterate movement and track before expanding content") |
| P9 | The camera cuts or clips at route changes and elevated structures | Task 8: no cut at a route change, V1 to V7 on curves, forks, merges, drops and rails; KI-048 judged |
| P10 | The traversal items breach the performance budgets, and the deferred draw-call item stays open | Root-cause fix of the effect draw calls in task 9; rules written before the runs in task 11; a remaining gap is recorded as an OPEN deferred item (D-030), never relaxed |
| P11 | Scope creep into cards, the power route, the generator, AI or final art | Section 10; convention 7 |
| P12 | Usage and the mission end (2027-01-03) | Each task leaves a testable, launchable state; no criterion is weakened to finish sooner (D-016) |

## 9. External, blocked and unverified

Human feel of rails, transfers, drafting, branch choice and timing windows (KI-007); physical controllers
(KI-044); lower-spec and midrange hardware (KI-003, KI-004); licensed fonts (KI-008). Reported as such, never
counted as done.

## 10. Out of scope for Phase 03

The power route and anything that needs a card (Phase 06); the seeded generator, manifest, hazard schedule from a
manifest, pickups and tokens on the course, the seed sweep and the fallback course (Phase 04); the baseline bot
(Phase 04) and AI (Phase 07); networking and reconciliation (Phase 05); the branch-aware route graphic of the HUD
and the loading screen (Phase 09); the 25 to 30 templates, production segment scenes, district art and the
captures C08 and E02 as acceptance (Phase 08); athlete grind animation (Phase 07). Nothing of
`10_FUTURE_BACKLOG.md`. No change to the supervisor, `tools/dev`, the design pack, `CLAUDE.md`, `.gitignore` or
`.gitattributes`.

## 11. The open deferred item and the issues this phase owns

- **`02-phase02-performance-fix1-2`** (OPEN, D-030): the highest draw calls of `density_4_scale1_warm3` read 311 on
  the exported release build `perf_phase02_fix3`; less the Phase 02 additions (+24) that leaves 287 against the
  Phase 01 limit 285 (R19 item 3; KI-071). Phase 03 covers it naturally: task 9 adds grind sparks to the same
  effect pools and draws the effects of a racer in at most three multimeshes (the next fix named by KI-071), and
  task 11 re-measures R19 item 3 on new builds. It is closed only by that measurement; otherwise it stays OPEN and
  visible in `docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md` and the gate matrix (task 12).
- KI-066 (task 1), KI-072 (task 3), KI-050 (tasks 5 and 8), KI-048 and KI-067 (task 8), KI-064 and KI-069
  (task 11).

## 12. Effort estimate

Twelve builds at one to four sessions each (task 11 like the Phase 02 performance lineage, possibly more), twelve
reviews and the gate review: about 30 to 42 sessions plus repair cycles. A planning figure, not a measurement.
