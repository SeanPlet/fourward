# Game design as built

_First version, written by task `01-status-docs` on 2026-12-25 at repository HEAD `71e8c7abd177` for the Phase 01
gate. It describes **only what exists after Phase 01**, as built, and each system names its tests or evidence. Nothing
of Phases 02 to 10 is described as built: FLOW, Powerstep, perfect actions, tricks, boost, rails, slipstream, cards,
AI, athletes, networking, menus, audio and Metro Madness do not exist. Later phases add their systems here, each with
the clauses it implements and its deliberate deviations (`docs/DEVELOPMENT_ROADMAP.md` section 3)._

Short names: **MASTER** is `Fourward_Development_Pack_V5_3/MASTER_PROMPT.md`; 01, 03, 04, 08, 09 are the other
documents of the pack; **TD-nnn** and **A-nnn** are entries of `docs/TECHNICAL_PLAN.md`; **KI-nnn** is an entry of
`docs/KNOWN_ISSUES.md`. A **pack value** is a number that the pack gives; a **plan value** is a number that the pack
does not give and that a decision fixed as a starting value (data, not final). Every tunable below is a typed Resource
or a data file. A test compares the defaults with a table that cites their source for **movement and collision**
(`tests/data/test_movement_defaults.gd`), the **simulation** (`test_simulation_defaults.gd`), the **camera**
(`test_camera_defaults.gd`), the **course** (`test_course_data.gd`) and the **hazard shapes** (`test_obstacle_data.gd`).
The **input** values (`InputSettings`) and the **HUD** values (`HudConfig`) are not checked against a cited table: the
tests of those two areas use the defaults, change them in cases, or check that they lie in a range, and their values
here were read from the files.

## 0. What the player gets today

One greybox race, alone: a 3 s countdown, then a run of 720 m over a straight course of five lanes with five kinds of
hazard, three checkpoints and a finish gate, seen from a follow camera, with a temporary rigged racer and a HUD
shell. Rivals exist only as recorded input scripts in tests, the HUD tests and the stress corridor. It is a base for
mechanics, timing and performance measurements, **not** a representation of the finished look or feel. Its assets are
temporary (MASTER 1A) and every capture of it carries that label.

## 1. Time and determinism

| | |
|---|---|
| Pack clauses | 01 "Implementation contracts" ("Simulate movement ... with authoritative ticks"), 04 "Authority and replication"; MASTER 15 and 16 (tick-based action ids and interfaces at movement stage) |
| Built | `SimulationConfig` (`scripts/core`), `InputFrame`, `RaceEvent`, `SimHash`, canonical bytes and seeded `RandomStreams`; the simulation folders hold no node, clock, device or unseeded random call (suite `tests/architecture`) |
| Tunables (`resources/movement/simulation_config.tres`) | `ticks_per_second` 60; `max_ticks_per_frame` 4; `max_replay_ticks` 30 |
| Tests and evidence | `tests/core` (8 suites), `tests/data/test_simulation_defaults.gd`, `tests/race/test_race_determinism.gd`; headless ten-finish command (hashes equal on a second run); latency measurement confirming 60 (TD-041) |

The state of a race at a tick is a pure function of the set-up and the `InputFrame`s of the ticks before it; a state
can be copied, snapshotted, restored and hashed. 60 ticks per second was a proposal (TD-002) and is confirmed by the
measurement of `docs/plans/PHASE_01.md` section 4.2 on the exported release build (TD-041); the suites run at 60 and at
120. Determinism is shown on the reference PC for the project's own code; Jolt is **not** an authority for any
gameplay result (TD-004), and the determinism of Jolt itself is unverified (KI-013).

## 2. Input

| | |
|---|---|
| Pack clauses | 01 "Inputs" (table of actions, "Digital lane changes are discrete with configurable repeat and dead zone; do not let stick noise repeatedly trigger", "only consume one action per press") |
| Built | The ten actions in `project.godot` (TD-035); `RaceInputSampler` takes events as they arrive and gives one `InputFrame` per stepped tick (TD-037); two input contexts keep race and menu input apart; `SimulationDriver` is the one place where frame time enters the game |
| Defaults (TD-035) | Lane: A/D or arrows, left stick, D-pad. Jump: W or up arrow. Contextual jump: Space, controller A. Slide: S or down arrow, controller B. Powerstep E / left bumper, boost Shift / right trigger, active card Q / X, standings Tab / Y, options Esc / Menu: the last five are in the map with their bits or signals and **do nothing yet** (Phase 02 and later) |
| Plan values (TD-037, `InputSettings`) | `stick_dead_zone` 0.5; `stick_release_ratio` 0.6; `lane_repeat_delay_seconds` 0.0 (repeat off); `lane_repeat_interval_seconds` 0.2; action dead zone in the input map 0.5 |
| Tests and evidence | `tests/input` (20 tests: L1, no press lost or doubled), `tests/app/test_race_screen.gd` (L2 on the real screen with injected events), `tests/project/test_project_settings.gd`; latency `development/autonomy/evidence/01-input-latency-tick-rate/` |

Deviations and limits:

| Deviation or limit | Why | Entry |
|---|---|---|
| `jump` (W, up arrow) has no controller binding; the controller has one jump button, A, which is `jump_context` | 01 gives the controller "A" for jump and contextual actions together | TD-035 |
| `JUMP` and `JUMP_CONTEXT` both start a normal jump; the airborne priority list of 01 is not built | The contextual actions it ranks do not exist before Phase 02 | TD-028 item 3 |
| Space also stays `ui_accept` and `ui_select`; the context decides which one acts | Built-in actions are not changed | TD-035 item 5, TD-037 item 7 |
| Rebinding is not built | Phase 10 | KI-017 |
| Controller events are tested as injected events only; whether a controller button activates a focused control is unverified | No physical controller | KI-007, KI-044 |

## 3. Movement

| | |
|---|---|
| Pack clauses | 01 "Baseline movement" and "Inputs"; MASTER 6 (lanes, jump/slide) |
| Built | `MovementIntegrator` (`scripts/movement`): eased forward speed with cap, lane change with one queued shift, airborne lane change, jump with buffer and coyote time, slide; one tick in the order A to F of TD-028 item 2 (an action starts in the tick whose `InputFrame` holds its press) |
| Tests and evidence | `tests/movement` (18 suites, 163 tests), `tests/data/test_movement_defaults.gd` (table with the pack clause of each value) |

Tunables (`resources/movement/movement_config.tres`; class `MovementConfig`):

| Tunable | Value | Source |
|---|---|---|
| `base_speed_mps` | 12.0 | pack, 01 |
| `speed_cap_mps` | 18.0 | pack, 01 |
| `lane_width_m`, `lane_count` | 2.2, 5 | pack, 01 and MASTER 6 |
| `lane_change_seconds` | 0.16 | pack, 01 |
| `jump_apex_m` | 1.5 | pack, 01 |
| `slide_seconds` | 0.7 | pack, 01 |
| `jump_buffer_seconds`, `coyote_seconds` | 0.10, 0.08 | pack, 01 |
| `max_queued_lane_shifts` | 1 | plan value (01 asks for "queued adjacent shifts with cap") |
| `jump_air_seconds` | 0.6 | plan value (start speed 10 m/s, gravity 33.3 m/s^2) |
| `acceleration_ease_rate`, `min_acceleration_mps2` | 4.0 per s, 3.0 | plan values ("Forward acceleration is eased") |
| `slide_buffer_seconds` | 0.10 | plan value (the window of the jump buffer) |
| `racer_width_m`, `racer_length_m`, `standing_height_m`, `sliding_height_m` | 0.6, 0.6, 1.8, 0.7 | plan values (racer volume) |

Rules as built: a press is an edge and starts at most one action; a jump or slide press that cannot act yet is kept
for its buffer; a lane press is never kept (it starts a change, queues behind the running one, or is dropped);
opposite lane presses in one tick cancel; the lateral position of each tick is computed, never accumulated, so a lane
change ends exactly on the lane centre; the jump is an exact parabola with its apex at `jump_apex_m`; boosts are an
argument of the integrator and are always 1 in Phase 01.

Deviations and limits:

| Deviation or limit | Why | Entry |
|---|---|---|
| Durations are whole ticks: at 60 ticks per second a lane change takes 10 ticks (0.167 s) and the coyote time 5 ticks (0.083 s) | Tick-based simulation; rounding of TD-002 item 5 | TD-028 |
| No second jump in the air | Double jump belongs to cards (Phase 06) | TD-028 item 6 |
| A route is straight; the world mapping is one centreline function | Curves are Phase 03 | TD-033 item 8 |
| The feel of the response is unverified; a lane change can be drawn one frame later than a jump in some runs | No human playtest; interpolation at fraction 0 | KI-007, KI-056 |

## 4. Collision and recovery

| | |
|---|---|
| Pack clauses | 01 "Baseline movement" (recovery durations, "lane change sweeps physical collision, never teleports through hazards", "Make player-body collisions nonblocking"); MASTER 9 ("Minor: short stumble/momentum loss. Major: crash then safe placement. Fall: validated recovery anchor with penalty. Prevent repeated collision at the same recovery location") |
| Built | `CollisionProxy` boxes with kind tags (`blocks`, `low`, `overhead`, `gap`) and `major`; `ProxySchedule` (a moving proxy as a pure function of the race tick); `HazardField`; swept test of the racer volume over one tick; minor hit (stumble), major hit (crash and safe placement), fall (recovery anchor); protection and a spent proxy so that a hit does not repeat at the place of a recovery (TD-031) |
| Tests and evidence | `tests/movement` (`test_recovery`, `test_lane_change_hits`, `test_sweep_cases` hand-computed at 12 and 18 m/s, `test_no_tunnelling`, `test_slide_volume`, `test_hazard_field`, `test_collision_proxy`); `tests/data/test_obstacle_data.gd`; the three recovery scripts of `resources/maps/greybox_scripts/` finish (`tests/race/test_recorded_scripts.gd`) |

Tunables (`movement_config.tres`):

| Tunable | Value | Source |
|---|---|---|
| `minor_recovery_seconds` | 0.35 | pack, 01 |
| `major_recovery_seconds` | 1.2 | pack, 01 |
| `fall_recovery_seconds` | 1.5 | pack, 01 |
| `recovery_protection_seconds` | 0.75 (until safe if needed) | pack, 01 |
| `minor_hit_speed_factor` | 0.5 | plan value (the pack gives the duration, not the momentum loss) |

Hazard shapes (`resources/obstacles/`, plan values): low barricade 0.4 m deep, 2.0 m across, 0.6 m high; overhead sign
0.4 m deep, 2.0 m across, from 1.0 to 3.0 m above the lane; full blocker 1.0 m deep, 2.0 m across, 3.0 m high; gap
5.0 m long and 2.2 m wide (no ground); scheduled blocker as the full blocker, tagged `major`, resting 0.5 s, then 24 m
towards the start in 2.0 s and back again, without end (`returns = true`, TD-031 item 10; asserted by
`tests/data/test_obstacle_data.gd`).

Deviations and limits:

| Deviation or limit | Why | Entry |
|---|---|---|
| Own swept collision, not Jolt, decides every gameplay result | Determinism and replay (the engine's physics results are not an authority) | TD-004, TD-031 |
| A stumble halves the speed and keeps the place; the pack gives only the duration | Plan value | TD-031 item 9 |
| A slide that ends under an overhead proxy is hit in the first tick that the racer stands | No hold rule is invented | TD-031 item 5 |
| The state remembers one spent proxy, so a course is validated so that a fall cannot repeat (the course refuses a bad layout) | KI-042 | TD-033 item 8 |
| The camera-cut at a safe placement after a major hit is shown on a test fixture; the greybox course never puts a racer sideways | The only `major` proxy has moved on when the racer stands up | KI-050 |

## 5. Race, course and finish

| | |
|---|---|
| Pack clauses | 03 "Progress and finish" and MASTER 8 (stage progress, finish order, no world-position rule); 04 "State machine" (countdown, hard limit of 110 s) and "race event stream"; 08 section 4 "Start grid" (a 3/2/1/GO that clears) |
| Built | `RaceSimulation` (set-up, step, copy, snapshot, restore, hash) for one to four racers with independent speed and non-blocking bodies; `RaceCourse` resource with validation; `RaceProgressTracker` (checkpoints in order, finish crossing with a fraction, live ranking); seven event types on a `RaceEventBus`; recorded input scripts; `CleanFinishChecker` |
| Tests and evidence | `tests/race` (8 suites, 70 tests), `tests/data/test_course_data.gd`; ten clean finishes: headless (`development/autonomy/evidence/01-status-docs/finish_runs.jsonl`) and rendered (`rendered_finish_runs.jsonl` of tasks `01-playable-race-loop`, `01-follow-camera`, `01-placeholder-racer-rig`, `01-hud-shell`) |

Tunables and data (`resources/maps/greybox_course.tres`, TD-033):

| Value | As built |
|---|---|
| Course | `greybox_01`: straight route of 760 m surface, finish gate at 720 m, five lanes of 2.2 m, checkpoints at 190, 370 and 550 m, four recovery anchors, hazards placed in rows of one character per lane |
| `countdown_seconds` | 3.0 (180 ticks at 60 per second); tick 0 is the first countdown tick; nobody moves and every press is dropped in the countdown |
| `time_limit_seconds` | 110.0 (pack, 04: "e.g. 110 seconds") |
| Start lanes of the slots | 2, 1, 3, 0 |
| Events | `race_started`, `checkpoint_passed`, `hit`, `fell`, `recovered`, `finished`, `race_ended` |
| Restart | After a race the screen goes to the menu context and shows the Restart button (section 8); a press starts the next race in place with a new `RaceSimulation` and every node reused, so the node count does not grow and the press is no jump of the next race (`RaceScreen.start_race`; TD-037 item 7, TD-040 item 7; `tests/app/test_race_screen.gd`). The scripted runs start the next race themselves and show no button |
| Clean finish | Defined in `docs/plans/PHASE_01.md` section 4.1; every recorded clean script ends at tick 3794 with fraction 0.537312303970785 at the base speed of 12 m/s |

Deviations and limits:

| Deviation or limit | Why | Entry |
|---|---|---|
| The countdown of 3 s is a plan value; 08 asks for an authoritative countdown without a length | | TD-033 item 1 |
| `RaceSetup.speed_multipliers` stands in for "the strongest multiplier" of 01 | FLOW does not exist | TD-033 item 3 |
| The start on a shared future tick and the finish grace of 12 s are not built | Match state machine, Phase 05 | TD-033 item 2 |
| Rivals are recorded input scripts; no AI; racers do not interact | Phase 04 and 07 | `docs/plans/PHASE_01.md` section 4.4 |
| Two racers can share a lane in the stress race | Scripts, not rules | KI-057 |

## 6. Camera

| | |
|---|---|
| Pack clauses | MASTER 6 (7 to 9 m behind, 4 to 5 m above, vertical FOV 60 to 65 degrees, pitch 15 to 22 degrees down; "enough look-ahead to read obstacles") |
| Built | `FollowCameraModel` (a model without a node that tests step with any frame interval), `FollowCamera` (a `Camera3D`), `FollowCameraAvoidance` (one sphere cast with Jolt against tier A geometry), reduced-motion flag, cut at a placement |
| Tests and evidence | `tests/camera` (3 suites, 26 tests: V2 to V7), `tests/data/test_camera_defaults.gd` (V1); `development/autonomy/evidence/01-follow-camera/` (`stable_view_report.txt`, captures, framing comparison with `17_live_race.png`) |

Tunables (`resources/camera/follow_camera_config.tres`, TD-038):

| Tunable | Value | Source |
|---|---|---|
| `distance_behind_m` | 7.2 | pack range 7 to 9 |
| `height_above_m` | 4.5 | pack range 4 to 5 |
| `vertical_fov_degrees` | 62.0 | pack range 60 to 65 |
| `pitch_down_degrees` | 15.5 | pack range 15 to 22 |
| `lateral_follow_share`, `lateral_rate` | 0.7, 20.0 | plan values |
| `jump_follow_share`, `slide_drop_m`, `vertical_rate` | 0.35, 0.06, 10.0 | plan values |
| `placement_lateral_speed_mps` | 40.0 | plan value (a sideways move faster than this is a placement, so a cut) |
| `focus_height_m`, `avoidance_radius_m`, `avoidance_release_rate`, `collision_mask` | 1.5, 0.3, 4.0, 2 | plan values |

Deviations and limits:

| Deviation or limit | Why | Entry |
|---|---|---|
| The camera never turns (no yaw or roll) and does not follow along the route with a spring | Routes are straight; curves are Phase 03 | TD-038 item 2, KI-048 |
| The framing of the approved live-race picture cannot be reached inside the ranges of MASTER 6; the values stay inside the ranges | MASTER 6 and V1 govern | KI-049 |
| Measured at 16:9 only | | KI-047 |
| The overhead sign and the scheduled blocker can hide the racer for a moment | Greybox hazards have no camera collider by design | KI-051, KI-052 |
| No camera shake and no boost field of view | They need FLOW (Phase 02) and will obey the reduced-motion flag | TD-038 item 7 |

## 7. Racer visual (temporary)

A rigged placeholder racer made by a Blender script (`assets/characters/placeholder_racer.glb`), nine named clips chosen
from simulation state by `RacerClipSelector`, four colour variants on one mesh, skeleton and animation set (TD-039; 08
section 7: "use temporary models"). **It is a temporary asset, is not compared with the pitch and is never final art**
(MASTER 1A). Tests: `tests/racers` (4 suites, 23 tests). Limits: KI-053, KI-054, KI-055.

## 8. HUD shell

| | |
|---|---|
| Pack clauses | 08 section 5 (corner layout of the live race: rank and order top left, race and time top right, FLOW bottom left, speed bottom right, countdown centre only before GO), 08 section 3 (palette), 08 section 7 ("Phase 01–02: use temporary models but establish the target HUD anchors, theme skeleton, real rank/speed/FLOW binding and camera") |
| Built | One `Theme` (`resources/ui/fourward_theme.tres`); view models fed by state copies and confirmed events; rank panel with ordered rows, race label, time, a slim progress bar with checkpoint ticks, speed in km/h, the countdown, an end panel (FINISH, the time and, in the playable race, a Restart button), and the FLOW panel in its **empty state** (it shows no invented number) |
| Tunables (`resources/ui/hud_config.tres`) | `go_seconds` 1.0; `swap_seconds` 0.18; `speed_digits` 3 |
| Tests and evidence | `tests/ui` (3 suites, 19 tests); `development/autonomy/evidence/01-hud-shell/` (captures at 1920x1080, 1280x720 and 2560x1080, comparison sheets with pitch pages 2 and 6 and `17_live_race.png`) |

Deviations and limits: the font is the engine font, emboldened and slanted, because licensed fonts cannot be obtained
(KI-008); there are no portraits, module icons or FLOW values (Phases 02, 07 and 09). The one control is the **Restart button** of the end panel: after a race of the playable game
(`RaceScreen.offer_restart` true) the panel shows FINISH, the time and the button, the button takes the focus, and the
input context is the menu context (TD-037 item 7). Space on the focused button (the case that the test taps) presses it and starts the next race on the same
screen (see section 5). In the scripted runs (`offer_restart` false, set by `GameManager` for `--script-runs`) the
button is not shown. The HUD is a part of TD-040 item 7 (the race screen owns one HUD and keeps the restart button
inside the end panel). Tests: `tests/app/test_race_screen.gd` (`test_a_finished_race_restarts_from_the_button_without_a_new_node`),
`tests/app/test_game_manager.gd` (the playable race offers a restart) and `tests/app/test_scripted_race_runs.gd` (the
scripted mode offers none). The HUD costs about as much p99 as the four racers in the stress corridor (entry 2 of
`docs/PERFORMANCE_REPORT.md` section 14, item 7).

## 9. Debug tools

**Pack clause:** MASTER_PROMPT section 15, the paragraph "Developer-only debug UI" (line 178 of
`MASTER_PROMPT.md`): developer-only tools, among them frame statistics and the route and obstacle collision display,
disabled in normal production clients. Read-only: a collision display (F3) and a state read-out with frame
statistics (F4), loaded only in a debug build (`OS.is_debug_build()`, `scripts/debug/debug_tools.gd`; TD-036,
TD-014). The two keys are the whole of the tunables. The rest of the clause (force start and finish, set points,
spawn obstacles, cards, upgrades, speed, checkpoint teleport, AI, simulated latency and loss, network statistics,
seed and manifest regeneration, Flow and skill event logs, combo reset) is not built: the tools that change the
simulation wait for the host request interface of Phase 05 and the other systems of the clause for their phases.
Tests: `tests/debug` (`test_collision_display.gd`, `test_state_readout.gd`).

## 10. What is measured, and where it stops

The delay from input to the first drawn frame that shows it, the cost of a step and of a replay, and the frame time
of the stress corridor were measured on the reference PC (rows G2 and G4 of the gate-readiness matrix in
`docs/DEVELOPMENT_STATUS.md`). Not measured and not claimed: device and display latency, how anything feels,
lower-spec or midrange hardware, a controller in hand.
