# Phase 01 plan: Runner fundamentals

_Planning task `PLAN-01`. Written 2026-12-23 by a `claude-fable-5-2` (effort max) planning session at repository
HEAD `a731e76` on `dev/fourward-autonomy`, after `GATE-00` passed. Nothing described here is built yet._

Short names: **MASTER** is `MASTER_PROMPT.md`; 01 to 13 are the other documents of
`Fourward_Development_Pack_V5_3/`; **TD-nnn** and **A-nnn** are entries of `docs/TECHNICAL_PLAN.md`; **KI-nnn**
is an entry of `docs/KNOWN_ISSUES.md`; **D-nnn** is an entry of `development/autonomy/DECISIONS.md`; **ARCH** is
`docs/ARCHITECTURE.md`. The exact fields of every task (description, scope, acceptance, evidence) are in
`development/autonomy/evidence/PLAN-01/proposed_tasks.json` and are returned to the supervisor unchanged.

## 1. Deliverable and gate

**Deliverable** (05): "Greybox, one placeholder racer, lane movement, jump/slide, camera, individual speed,
collision and finish. Define tick-based interfaces; establish a lightweight pitch-style HUD shell early; build
representative corridor stress scene with fake skyline and crowd tiers."

**Gate `GATE-01`** (criteria as stored in the task ledger):

| ID | Criterion |
|---|---|
| G1 | 10 consecutive clean finishes (automated run log as evidence) |
| G2 | Responsive input (measured input-to-motion latency recorded) |
| G3 | Stable view and recoveries (camera and collision-recovery tests) |
| G4 | Baseline frame-time and stress-scene report recorded in `docs/PERFORMANCE_REPORT.md` |
| G5 | All phase tasks PASSED with independent review; no open critical or major issue for this phase |
| G6 | Godot import and automated tests pass on the gate snapshot (exact commands and output recorded) |
| G7 | Performance measured for this phase and recorded in `docs/PERFORMANCE_REPORT.md` against `docs/PERFORMANCE_BUDGETS.md`; no unresolved regression and no relaxed budget |
| G8 | `docs/DEVELOPMENT_STATUS.md` is accurate; no unverified claims; no future-backlog scope, extra maps or modes |
| EXT1 | Lower-spec reference hardware measurement (external: no second machine) |

Further Phase 01 duties from the pack and from Phase 00, all covered below: 08 section 7 ("Phase 01–02: use
temporary models but establish the target HUD anchors, theme skeleton, real rank/speed/FLOW binding and
camera"); 09 (renderer comparison "in Phase 00/01" on a representative stress scene; budgets set from the
stress prototype; exported-build benchmarks); MASTER 16 ("define tick-based action IDs and input/state
interfaces at movement stage"); the hand-offs of section 2.

## 2. Starting state and what Phase 00 hands over

Verified by reading in this session: there is no game code. `scripts/` holds the boot placeholder and the
benchmark harness; `project.godot` has no input action; the test run has 14 suites and 142 tests; ARCH section 4
holds twelve proposed interfaces that only compile. Each hand-off has an owner here:

| Hand-off | Source | Owner task |
|---|---|---|
| Implement the tick, input, state and event interfaces with the first movement code | ARCH section 4; TD-001 to TD-005 | 1, 2, 3 |
| Golden values of the seeded generator; determinism on one machine | A-021, A-022; KI-013 (Jolt is not the authority, TD-004) | 1, 3 |
| Confirm TD-004 on the first course: step cost, replay cost, sweep against hand-computed cases | TD-004 item 6 | 2, 3 |
| Confirm the tick rate by measurement (60 proposed, 120 the alternative) | TD-002 item 7; A-024, A-025 | 8 |
| Moment of tick 0; first values of `RaceEvent.type`; `JUMP` and `JUMP_CONTEXT` | ARCH section 4.10 | 3 (tick 0, events), 1 (the two jump bits) |
| Input map as decided additions; race and menu input apart; tighter settings test | KI-017, TR-15, TD-024, KI-038 | 4 |
| How the application shell starts; a scene reachable in an exported build | TD-021, ARCH section 2.3, KI-026 | 4 |
| Place of the shared `UserArgs` parser | KI-040, layer rule R9 | 4 |
| First asset through the scripted Blender pipeline | TD-019 item 5, KI-014, A-027, TR-08 | 6 |
| Theme skeleton, HUD anchors, 720p readability, ultrawide check | TD-009, TR-14, A-036 | 7 |
| First run of `tools/dev/export` by a worker | KI-030 | 8 |
| Memory source that works in a release build | KI-027 | 9 |
| Renderer comparison repeated for all four configurations | `docs/RENDERER_DECISION.md` section 12; TD-017 | 10 |
| Budgets confirmed or refined on an exported release build; reserved share measured | `docs/PERFORMANCE_BUDGETS.md` section 6; A-041; KI-029 | 11 |
| Full-race metrics that needed a race | KI-023 | 11 |
| Stale state statements in five documents; `docs/GAME_DESIGN.md` (owned by Phase 01) | KI-032 to KI-037; `docs/DEVELOPMENT_ROADMAP.md` section 3 | 1 (KI-032 to KI-034), 10 (KI-037), 11 (KI-036), 12 (KI-035, `docs/GAME_DESIGN.md`) |

## 3. Conventions that bind every Phase 01 task

1. **Layers.** TD-001 to TD-008 and the rules R1 to R12 of ARCH section 3 apply. The simulation folders
   (`scripts/core`, `movement`, `race`) hold no node, clock, device or unseeded random call; task 1 adds the
   architecture suite that enforces it. A script that extends `Node` never lives in a simulation folder: the
   script of the race screen lives in a presentation folder, and task 4 records the resulting refinement of
   the layout rule of ARCH section 1.4.
2. **Tick rate is data.** No test hard-codes a tick count: counts are derived from `SimulationConfig`. The
   kinematic, collision and determinism suites run at 60 and at 120 ticks per second. Recorded input scripts
   store seconds and are converted at load; pinned hashes are stored per rate. Task 8 can then change the
   default rate by a data change.
3. **Tunables are typed Resources** with the starting values of the pack (TD-007); a data test compares each
   default with a table that cites the pack clause.
4. **Registers are appended.** A new decision is a new `TD` entry, a new assumption a new `A` entry; a setting
   added to `project.godot` is named by its `TD` entry in the same task (TD-024).
5. **Documents.** Each task updates ARCH for the modules it builds (state column of section 5 with its evidence
   path), adds one row to a "Phase 01 task log" table in `docs/DEVELOPMENT_STATUS.md` (task 1 creates the
   table; columns as in the Phase 00 log), and updates the `docs/KNOWN_ISSUES.md` entries it closes or opens.
6. **Tests.** `tools/dev/import` runs before `tools/dev/run_tests`. The default run stays under 60 s (TD-022);
   longer runs go behind an argument and their output is stored as evidence. Simulation tests step ticks
   directly. A rendered fact is never claimed from a headless run.
7. **Evidence.** `development/autonomy/evidence/<task-id>/COMMANDS.md` holds every command with its real
   output. Captures follow `docs/VISUAL_REFERENCE_MAP.md` section 4 and are labelled as temporary assets where
   they show any. Benchmarks follow `docs/BENCHMARKING.md`. No file holds personal data (public remote, D-003).
8. **Engine APIs** are checked against `.godot/engine_docs` (`tools/dev/godot_docs`) before use (KI-025).
9. **Rendered runs** need an unlocked desktop (KI-022). A task that cannot render reports a hardware blocker.

## 4. Definitions fixed before anything is measured

These remove judgement from G1 to G3. A builder cannot change them; a reviewer applies them as written.

### 4.1 Clean finish (G1)

A **clean finish** is one race from the first countdown tick to a validated crossing of the finish gate in
which: every checkpoint is passed in order; the racer takes no hit and enters no recovery; progress never
stalls outside the countdown; no proxy is overlapped by the racer volume at the end of any tick; the engine
logs no error; and a second run of the same set-up and inputs gives the same state hash at every 60th tick
and at the finish. **Ten consecutive** means ten different recorded input scripts on the greybox course, run
one after another in one process without a restart, all clean. It is evidenced twice: headless through
`RaceSimulation` (task 3) and in the rendered race screen with race-to-race reset (task 4). Recovery scenarios
(minor hit, major hit, fall) are a separate set; each must also reach a validated finish.

### 4.2 Responsive input (G2)

The pack gives no number. This plan fixes an engineering target before measuring, anchored to the tick: the
engine-internal delay may not exceed two ticks at the proposed rate (33.3 ms), which is under a quarter of the
tightest timing window of 01 (0.15 s).

- **L1.** No press is lost or doubled, including a press shorter than one tick and two presses in one frame.
- **L2.** A press is in the `InputFrame` of the first tick stepped after the frame that received it, and the
  lane change, jump or slide starts in that tick.
- **L3.** On an exported release build on the reference PC, 1920x1080, VSync off, frame cap 120: the p99 of
  the time from `Input.parse_input_event` to the end of the first drawn frame in which the drawn racer has
  moved is at most **33.3 ms**, over at least 300 seeded injections spread over tick and frame phase. Where
  an injection cannot be spread over the frame phase, the full frame interval of the condition is added to
  every sample as a labelled allowance, and the verdict is taken on that value.
- **Tick-rate rule (TD-002 item 7).** If 60 ticks per second meets L3 it is confirmed. If not, 120 is
  measured; the rate that meets L3 becomes the default through a new `TD` entry. If neither meets it, the
  input path has a defect that is fixed inside task 8; the target is never widened.
- Recorded without a target: the editor binary, a 60 FPS cap, an uncapped run, the per-stage breakdown.
  **Not measurable here and reported as unverified:** device, operating system and display latency, and how
  the response feels to a person (KI-007).

### 4.3 Stable view (G3)

Measured on a camera model that tests step directly, with the frame intervals 1/60, 1/120 and 1/165 s and one
seeded irregular sequence, at 12 and 18 m/s:

- **V1.** Parameters start inside the ranges of MASTER 6 (7 to 9 m behind, 4 to 5 m above, vertical FOV 60 to
  65 degrees, pitch 15 to 22 degrees down) and are data.
- **V2.** The racer's projected position stays inside the band x 0.35 to 0.65 and y 0.55 to 0.85 of the
  viewport (y measured from the top) while grounded, through lane changes across all five lanes; at the apex
  of a normal jump it stays on screen with a margin of at least 10 % of the height.
- **V3.** In a normal jump the camera moves vertically by at most half of the racer's height change and
  settles within 0.5 s of landing with at most 0.05 m of overshoot. A slide changes the camera height by at
  most 0.1 m. After a lane change the camera settles within 0.5 s with at most 0.11 m of overshoot.
- **V4.** Sampled at equal times, the camera path of every frame interval differs from the 1/120 s path by at
  most 0.05 m and 0.5 degrees.
- **V5.** A minor recovery causes no discontinuity. At a respawn the camera either cuts in one frame or
  catches up within 0.5 s; in no frame is the racer outside the viewport.
- **V6.** With collision avoidance on, the camera is never inside tier A geometry of the test fixtures.
- **V7.** Every point of the track surface from 10 m to 80 m ahead of the racer, across all five lanes,
  projects inside the viewport, and each hazard of the greybox course is inside the frame while it is between
  27 m and 2 m ahead of the racer (1.5 s at 18 m/s; MASTER 6: "enough look-ahead to read obstacles").

### 4.4 Structural decisions of the plan

- **Application start.** `application/run/main_scene` is not changed. The boot scene stays the entry and
  hands over: without arguments to the application shell, which starts the greybox race; with
  `--run=<target>` to a registered target (at least the race and the benchmark scene), which also works in an
  exported build and replaces the `override.cfg` step of TD-027 (KI-026). `--smoke-frames` keeps printing
  `BOOT_OK`. Task 4 records the mechanism as a `TD` entry.
- **`UserArgs`** moves from the tools layer to `scripts/app` so that presentation code may use it (KI-040).
- **Course.** One hand-authored greybox course as a typed resource: one route of at least 600 m, five lanes of
  2.2 m, low barricades, overhead signs, full blockers, one gap, one blocker on a linear tick schedule, at
  least three checkpoint stages, a finish gate, recovery anchors. Curves, lane-count changes, branches and
  generated courses belong to Phases 03 and 04; the world mapping still goes through one centreline function.
- **Racers.** The simulation handles one to four racers with independent speed and non-blocking bodies. The
  playable race has one racer; the other slots are driven by recorded input scripts where a test, the HUD or
  the stress scene needs rivals. No AI is built (Phase 04).
- **Debug tools.** Phase 01 builds the read-only tools of its systems: collision display (task 4), state
  read-out with the effective ticks of each tunable and frame statistics (task 8). Tools that change the
  simulation wait for the host request interface of Phase 05 (layer rule R9); tests set state up directly.
  The latency instrument of task 8 is not a debug tool: it is an instrument of the tools layer beside the
  benchmark harness, because it must run in an exported release build, where the debug module is not loaded
  (TD-014).
- **Fixed places.** The script of the race screen lives in `scripts/app` (`scripts/race` is a simulation
  folder and holds no Node script); recorded input scripts are data beside the course under
  `resources/maps/`; the ten-finish command is
  `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=<file>`.
- **FLOW panel.** The bottom-left panel is anchored and themed, and bound to view-model fields that have no
  source until Phase 02. It shows its empty state and never an invented number.

## 5. Decomposition

Twelve tasks. Eleven are foundation work that 11 section C and D-027 assign to Fable (core runner,
movement, timing, rendering and performance, asset and UI integration, anything under `scripts/core` or
`project.godot`). The closing documentation task is class S, the least expensive suitable class (D-027), and
is reviewed like every S build.

| # | Task id | Class | Major | Visual | Prerequisites | Deliverable |
|---|---|---|---|---|---|---|
| 1 | `01-sim-core-movement` | F0 | yes | no | `PLAN-01` | Core types (`SimulationConfig`, `InputFrame`, `RaceEvent`, identifiers, seeded streams, hash, canonical bytes); `MovementConfig` with the pack defaults; the kinematic integrator without hazards: eased speed with cap, lane change with one queued shift, airborne change, jump with buffer and coyote time, slide; architecture, data and golden-value suites; repair of KI-032 to KI-034 |
| 2 | `01-collision-recovery` | F0 | yes | no | 1 | Collision proxies with tags and a linear tick schedule; swept test over one tick; shape change in a slide; minor, major and fall recovery with protection and no repeated hit at the recovery place; hand-computed cases at 12 and 18 m/s; seeded no-tunnelling tests |
| 3 | `01-race-simulation` | F0 | yes | no | 2 | `RaceSimulation` with set-up, step, copy, snapshot, restore and hash; course resource and the greybox course; stages, checkpoints, finish gate with fraction; countdown and tick 0; ranking; first events and `RaceEventBus`; recorded input scripts; determinism suite; headless run log of ten consecutive clean finishes; headless step and replay cost |
| 4 | `01-playable-race-loop` | F0 | yes | no | 3 | Input map in `project.godot`; sampler, input contexts; `SimulationDriver` with interpolation; application shell and boot hand-over; race screen with course visuals built from the course data, a stand-in racer and a simple chase camera; scripted-input mode; rendered ten-finish log; debug module with a read-only collision display |
| 5 | `01-follow-camera` | F0 | yes | no | 4 | Follow camera of MASTER 6 with the criteria V1 to V7, collision avoidance through Jolt queries, reduced-motion flag, captures and a framing comparison with `17_live_race.png` |
| 6 | `01-placeholder-racer-rig` | F2 | yes | no | 4 | Temporary rigged racer through the pipeline of TD-019, animation set chosen by simulation state, four colour variants |
| 7 | `01-hud-shell` | F2 | yes | yes | 5, 6 | Theme skeleton and the corner layout of 08 section 5 on real rank, time, progress and speed; countdown; captures at three sizes with comparison sheets |
| 8 | `01-input-latency-tick-rate` | F0 | yes | no | 4 | Latency instrument in the tools layer, the measurements of section 4.2, the first export through `tools/dev/export`, the boot hand-over verified in the exported build, step and replay cost inside the frame, the `TD` entry on the tick rate; debug read-out of state and frame statistics |
| 9 | `01-stress-corridor` | F2 | yes | no | 5, 6, 7, 8 | Representative corridor inside the benchmark harness: course kit (tier A), facades and crowd tiers (tier B), skyline layers (tier C), scheduled hazard, four rigged racers on the real simulation, HUD, capped effects; presets, tier test, release-build memory source |
| 10 | `01-renderer-repeat` | F2 | yes | no | 9 | TD-017 applied unchanged to the four configurations on the new corridor; dated addendum to `docs/RENDERER_DECISION.md`; `TD` entry |
| 11 | `01-performance-baseline` | F2 | yes | no | 8, 10 | `docs/PERFORMANCE_REPORT.md` entry 2 on an exported release build; budgets confirmed or refined; reserved share measured; full race and consecutive races |
| 12 | `01-status-docs` | S | no | no | 11 | Gate-ready status document, consolidated known issues, `README.md`, `docs/GAME_DESIGN.md`, roadmap state columns (KI-035) |

Why these cuts:

- **1, 2, 3 split the simulation by what can be proven alone.** Free movement is checked against closed-form
  kinematics; collision and recovery against hand-computed sweeps; the race against determinism and finishes.
  The interfaces of ARCH section 4 are implemented with their first user, as that section asks.
- **4 is the first playable state** and the only task that writes `project.godot` for input. It carries a
  simple chase camera so that 5 can replace it with a reviewed one, and a stand-in racer so that 6 can fail
  on the unproven `.glb` import (A-027) without blocking the camera, the latency work or the gate items G1
  to G3.
- **5 and 8 each own one gate criterion** (G3 view, G2 input) with its measurement, so each review reads one
  claim. 8 also takes the decision that TD-002 left to Phase 01.
- **7 is the only `visual` task.** The HUD layout is defined by pitch pages 2 and 6 and persists to the final
  slice, so it is compared with the references now. Its criteria judge anchors, hierarchy, panel shape,
  palette, real binding and the clear centre; portraits, the licensed display type, FLOW values and module
  icons belong to Phases 02, 07 and 09 and are listed as differences, not judged. Task 5 produces a framing
  comparison without the visual flag, because its content is greybox. The rig and the corridor are temporary
  or prototype content and are labelled so in every capture.
- **9, 10, 11 repeat the Phase 00 order**: instrument, then renderer, then budgets, each reviewed before the
  next measures on it.
- **12 closes the phase** and may not change a decision, budget or measured value.

## 6. Ordering

```
PLAN-01
  └─ 1 sim-core-movement ─ 2 collision-recovery ─ 3 race-simulation ─ 4 playable-race-loop
        4 ─┬─ 5 follow-camera ─────────┐
           ├─ 6 placeholder-racer-rig ─┴─ 7 hud-shell ─┐
           └─ 8 input-latency-tick-rate ───────────────┼─ 9 stress-corridor ─ 10 renderer-repeat ─┐
                                                       └──────────────────────────────────────────┴─ 11 performance-baseline ─ 12 status-docs ─ GATE-01
```

Read the graph as prerequisites: 7 needs 5 and 6; 9 needs 5, 6, 7 and 8; 11 needs 8 and 10. Task 9 also needs
task 8, because the tick rate and the hand-over in an exported build are settled before the corridor is built
on them.

The supervisor runs one writer at a time, so the graph only states what must exist first. Rules behind it:
simulation before presentation (every rule is testable without a scene, TD-013); the playable loop before
anything that is measured on it; the tick rate confirmed (8) before the corridor (9) runs the simulation and
before the baseline (11) measures its cost; the renderer confirmed (10) before budgets are set on it. Tasks 1
to 3 need no rendered run, so they proceed even if the desktop is locked.

## 7. How each gate criterion will be evidenced

| Gate | Produced by | Evidence the gate reviewer can check and repeat |
|---|---|---|
| G1 | 3, 4 | `finish_runs.jsonl` of task 3 (ten scripts, clean by section 4.1, hashes equal on the repeat) with its one-line command; the rendered log of task 4; the recovery scenario tests |
| G2 | 8 | `latency/INDEX.md` with the result files of every condition, the L1 to L3 verdicts, and the `TD` entry on the tick rate; the tests of L1 and L2 in the default run |
| G3 | 5, 2, 3 | `tests/camera/` (V1 to V7) and `tests/movement/` recovery suites in the default run; camera captures and sequence sheets; recovery scenarios finishing |
| G4 | 9, 10, 11 | `docs/PERFORMANCE_REPORT.md` entry 2 traceable to indexed result files of the exported release build; the corridor capture; the renderer addendum |
| G5 | supervisor; 12 | A review record for each of the eleven major builds and for the S build; `PLAN-01` is examined at the gate (rule of D-008 and D-012; KI-041) |
| G6 | every task; 12 | `COMMANDS.md` of task 12 with the import and test output on the final tree; the supervisor's own checks |
| G7 | 11 | Entry 2 against each budget; comparison tool output against the Phase 00 entry and the budget file; budgets changed only by the derivation of `docs/PERFORMANCE_BUDGETS.md` section 6, old values kept |
| G8 | every task (log row); 12 | The rewritten head of `docs/DEVELOPMENT_STATUS.md` with a gate-readiness matrix; unverified items labelled |
| EXT1 | 11 | Recorded as unverified with a labelled proxy; never claimed |

## 8. Risks and mitigations

| # | Risk | Mitigation |
|---|---|---|
| P1 | Usage and the mission end (2027-01-03) bound how far the phase gets; twelve tasks need about 30 to 40 sessions with reviews | Dependency order gives a testable state after every task; tasks 1 to 3 are independent of rendering; no criterion is weakened to finish sooner (D-016) |
| P2 | The tick rate changes in task 8 after earlier tasks pinned values | Convention 2: counts derived from data, suites at both rates, hashes per rate; task 8 has the test folders in scope |
| P3 | 60 ticks per second misses L3 | The rule of section 4.2 names the alternative and forbids widening the target |
| P4 | Own collision code has edge cases (TR-01) | Sweep by construction, hand-computed cases at base speed and cap, seeded no-tunnelling tests, proxy-against-mesh test in task 4, debug collision display |
| P5 | Runs are not reproducible (TR-02) | Scalar arithmetic, fixed iteration order, architecture suite, determinism suite with snapshot, restore and replay from task 3 on |
| P6 | The editor import of a scripted `.glb` fails (A-027) | Task 6 is isolated behind the stand-in racer; the run-time glTF load is the recorded fallback (TR-08); a failure is a KI entry and a blocker of tasks 7 and 9 only |
| P7 | The visual review of the HUD shell judges it as final art | Criteria name what is judged and what later phases own; captures carry the temporary-asset label; nothing is declared final |
| P8 | The representative corridor breaches a provisional budget | Budgets are never relaxed: the corridor is fixed, or the budget is refined only by a new derivation (section 6 of the budgets document), or the gate is recorded as blocked |
| P9 | Exported builds: wrapper denied again, a renderer flag refused, no memory value | Task 8 tries the wrapper once and records the outcome; the engine export command of A-042 is the verified path; a configuration that cannot start exported is measured on the editor binary, labelled and never mixed into one table |
| P10 | Rendered runs stop (locked desktop) | Hardware blocker, never headless numbers; tasks 1 to 3 continue |
| P11 | The default test run outgrows 60 s | Budget stated per task; long runs behind an argument |
| P12 | Scope creep into AI, FLOW, branches or generation | Section 4.4 and section 10 name what waits; the input-script generator, if one is used, is a test tool whose output is committed as recorded scripts |
| P13 | An S-class worker writes an inaccurate status document | Acceptance demands a command or evidence path per statement; the build is reviewed by Fable; it may not edit decisions, budgets or measured values |
| P14 | Shared documents are edited by many tasks | Append-only registers and one log row per task (conventions 4 and 5); one writer at a time |

## 9. External, blocked and unverified items

Reported as they are and never counted as done: lower-spec and midrange hardware (EXT1, KI-003, KI-004);
device, operating-system and display latency and perceived feel (KI-007); physical controllers; platform
profilers (KI-006); licensed fonts (KI-008: the HUD shell uses the engine font, emboldened and slanted, and
lists the display type as an open difference); lightmap bake evidence for a renderer replacement
(`docs/RENDERER_DECISION.md` section 12); network rates and championship scenarios (Phases 05 and 06).

## 10. Out of scope for Phase 01

Powerstep, perfect actions, tricks, FLOW values, boost and Overdrive (Phase 02); rails, slipstream, branches,
curves, segment definitions (Phase 03); generated courses and the baseline bot (Phase 04); networking, the
match state machine, start on a shared future tick, finish grace (Phase 05); cards (Phase 06); the four
athletes, final animation and AI (Phase 07); production scenery (Phase 08); menus, final HUD art, commentary
(Phase 09); settings, rebinding screens, audio (Phases 09 and 10). Nothing of `10_FUTURE_BACKLOG.md`. No
change to the supervisor, `tools/dev`, the design pack, `CLAUDE.md`, `.gitignore` or `.gitattributes`.

## 11. Effort estimate

Twelve builds at one to four sessions each, twelve independent reviews and the gate review: about 30 to 40
sessions, plus repair cycles. This is a planning figure, not a measurement.
