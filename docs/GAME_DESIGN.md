# Game design as built

_First version, written by task `01-status-docs` on 2026-12-25 at repository HEAD `71e8c7abd177` for the Phase 01
gate. **Extended by task `02-status-docs` on 2026-12-26 at repository HEAD `10729bc1cef6` with the systems of Phase 02
(sections 10 to 15), the paragraph on tests of defaults before section 0 and sections 0, 2, 3, 5, 6, 7, 8 and 9
brought up to date; section 16 is the former closing section 10, renumbered and updated.** It describes **only what exists after
Phase 02**, as built, and each system names its tests or evidence. Nothing of Phases 03 to 10 is described as built:
rails, slipstream, tokens on the course, cards, AI, athletes, networking, menus, music, voices and Metro Madness do not
exist. Later phases add their systems here, each with the clauses it implements and its deliberate deviations
(`docs/DEVELOPMENT_ROADMAP.md` section 3). The FLOW rules in full, with the test of each, are
[`docs/FLOW_SYSTEM.md`](FLOW_SYSTEM.md); the balance measurements are [`docs/BALANCE_NOTES.md`](BALANCE_NOTES.md)._

Short names: **MASTER** is `Fourward_Development_Pack_V5_3/MASTER_PROMPT.md`; 01, 03, 04, 08, 09 are the other
documents of the pack; **TD-nnn** and **A-nnn** are entries of `docs/TECHNICAL_PLAN.md`; **KI-nnn** is an entry of
`docs/KNOWN_ISSUES.md`. A **pack value** is a number that the pack gives; a **plan value** is a number that the pack
does not give and that a decision fixed as a starting value (data, not final). Every tunable below is a typed Resource
or a data file. A test compares the defaults with a table that cites their source for **movement and collision**
(`tests/data/test_movement_defaults.gd`), the **simulation** (`test_simulation_defaults.gd`), the **camera**
(`test_camera_defaults.gd`), the **course** (`test_course_data.gd`), the **hazard shapes** (`test_obstacle_data.gd`), the **FLOW economy and the skill
rules** (`test_flow_defaults.gd`) and the **cues** (`test_audio_cue_defaults.gd`).
The **input** values (`InputSettings`) and the **HUD** values (`HudConfig`) are not checked against a cited table: the
tests of those two areas use the defaults, change them in cases, or check that they lie in a range, and their values
here were read from the files.

## 0. What the player gets today

One greybox race, alone: a 3 s countdown, then a run of 720 m over a straight course of five lanes with five kinds of
hazard, one marked ramp, three checkpoints and a finish gate, seen from a follow camera, with a temporary rigged
racer and a HUD. **Since Phase 02 the race has a skill loop: a perfect dodge or slide, a Powerstep (E held on a lane
change) and the one trick and landing earn FLOW, a combo multiplies it, and Shift spends FLOW on a boost or, at 100,
an Overdrive** (sections 10 to 15). The FLOW panel, the callouts, the effects, the camera feedback and the first
synthesised cues show it. Rivals exist only as recorded input scripts in tests, the HUD tests and the stress corridor.
It is a base for mechanics, timing and performance measurements, **not** a representation of the finished look or
feel, and nobody has played the skill loop: its feel is unverified (KI-007). Its assets are temporary (MASTER 1A) and
every capture of it carries that label.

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
| Defaults (TD-035) | Lane: A/D or arrows, left stick, D-pad. Jump: W or up arrow. Contextual jump: Space, controller A. Slide: S or down arrow, controller B. Powerstep E / left bumper and boost Shift / right trigger **act since Phase 02** (sections 11 and 12); active card Q / X, standings Tab / Y and options Esc / Menu are in the map with their bits or signals and **do nothing yet** (Phase 06, 09 and 10) |
| Plan values (TD-037, `InputSettings`) | `stick_dead_zone` 0.5; `stick_release_ratio` 0.6; `lane_repeat_delay_seconds` 0.0 (repeat off); `lane_repeat_interval_seconds` 0.2; action dead zone in the input map 0.5 |
| Tests and evidence | `tests/input` (20 tests: L1, no press lost or doubled), `tests/app/test_race_screen.gd` (L2 on the real screen with injected events), `tests/project/test_project_settings.gd`; latency `development/autonomy/evidence/01-input-latency-tick-rate/` |

Deviations and limits:

| Deviation or limit | Why | Entry |
|---|---|---|
| `jump` (W, up arrow) has no controller binding; the controller has one jump button, A, which is `jump_context` | 01 gives the controller "A" for jump and contextual actions together | TD-035 |
| `JUMP` and `JUMP_CONTEXT` both start a normal jump on the ground. In the air over the one marked launch `JUMP_CONTEXT` goes first to the landing window, then to the trick window (section 13); the grind hop (Phase 03) and the card jump (Phase 06) of the priority list of 01 do not exist and take nothing | The contextual actions that exist are the trick and the landing | TD-028 item 3, TD-050 |
| Space also stays `ui_accept` and `ui_select`; the context decides which one acts | Built-in actions are not changed | TD-035 item 5, TD-037 item 7 |
| Rebinding is not built | Phase 10 | KI-017 |
| Controller events are tested as injected events only; whether a controller button activates a focused control is unverified | No physical controller | KI-007, KI-044 |

## 3. Movement

| | |
|---|---|
| Pack clauses | 01 "Baseline movement" and "Inputs"; MASTER 6 (lanes, jump/slide) |
| Built | `MovementIntegrator` (`scripts/movement`): eased forward speed with cap, lane change with one queued shift, airborne lane change, jump with buffer and coyote time, slide; one tick in the order A to F of TD-028 item 2 (an action starts in the tick whose `InputFrame` holds its press) |
| Tests and evidence | `tests/movement` (19 suites, 169 tests), `tests/data/test_movement_defaults.gd` (table with the pack clause of each value) |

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
change ends exactly on the lane centre; the jump is an exact parabola with its apex at `jump_apex_m`; the speed multiplier is an
argument of the integrator, 1 in Phase 01 and, since Phase 02, the strongest active FLOW source (section 12). The one
ramp of the greybox course is ground that the racer follows and leaves at the lip (section 13).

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
| Events | `race_started`, `checkpoint_passed`, `hit`, `fell`, `recovered`, `finished`, `race_ended`; since Phase 02 also the FLOW events of section 10 |
| Restart | After a race the screen goes to the menu context and shows the Restart button (section 8); a press starts the next race in place with a new `RaceSimulation` and every node reused, so the node count does not grow and the press is no jump of the next race (`RaceScreen.start_race`; TD-037 item 7, TD-040 item 7; `tests/app/test_race_screen.gd`). The scripted runs start the next race themselves and show no button |
| Clean finish | Defined in `docs/plans/PHASE_01.md` section 4.1; every recorded clean script ends at tick 3794 with fraction 0.537312303970785 at the base speed of 12 m/s |

Deviations and limits:

| Deviation or limit | Why | Entry |
|---|---|---|
| The countdown of 3 s is a plan value; 08 asks for an authoritative countdown without a length | | TD-033 item 1 |
| The speed of a racer is the strongest active FLOW source times its `RaceSetup.speed_scales` entry, capped at 18 m/s (`RaceSetup.speed_multipliers` of Phase 01 was replaced; the entry of KI-065 is closed by this row) | The strongest-multiplier rule of 01 needs the FLOW state (section 12) | TD-045 (supersedes TD-033 item 3) |
| The start on a shared future tick and the finish grace of 12 s are not built | Match state machine, Phase 05 | TD-033 item 2 |
| Rivals are recorded input scripts; no AI; racers do not interact | Phase 04 and 07 | `docs/plans/PHASE_01.md` section 4.4 |
| Two racers can share a lane in the stress race | Scripts, not rules | KI-057 |

## 6. Camera

| | |
|---|---|
| Pack clauses | MASTER 6 (7 to 9 m behind, 4 to 5 m above, vertical FOV 60 to 65 degrees, pitch 15 to 22 degrees down; "enough look-ahead to read obstacles") |
| Built | `FollowCameraModel` (a model without a node that tests step with any frame interval), `FollowCamera` (a `Camera3D`), `FollowCameraAvoidance` (one sphere cast with Jolt against tier A geometry), reduced-motion flag, cut at a placement |
| Tests and evidence | `tests/camera` (5 suites, 34 tests: V2 to V7 and, since Phase 02, the boost view and the launch view), `tests/data/test_camera_defaults.gd` (V1); `development/autonomy/evidence/01-follow-camera/` (`stable_view_report.txt`, captures, framing comparison with `17_live_race.png`) |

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
| Boost field of view (+1.5 degrees in a boost, +3.0 in an Overdrive) and a hit shake (0.06 m over 0.35 s) are built in Phase 02 and obey the reduced-motion flag; offscreen indicators for rivals outside the view are built; the values are in section 15 | Fulfils TD-038 item 7 | TD-052 |
| On the ramp of the marked launch the head of the racer projects above the ground band of V2 | Found by the launch probe of task `02-trick-landing`; judged with the feel work of the camera | KI-067 |

## 7. Racer visual (temporary)

A rigged placeholder racer made by a Blender script (`assets/characters/placeholder_racer.glb`), nine named clips chosen
from simulation state by `RacerClipSelector`, four colour variants on one mesh, skeleton and animation set (TD-039; 08
section 7: "use temporary models"). **It is a temporary asset, is not compared with the pitch and is never final art**
(MASTER 1A). Tests: `tests/racers` (5 suites, 28 tests; the fifth, `test_racer_effects.gd`, is the FLOW effects of section 15). Limits: KI-053, KI-054, KI-055.

## 8. HUD shell

| | |
|---|---|
| Pack clauses | 08 section 5 (corner layout of the live race: rank and order top left, race and time top right, FLOW bottom left, speed bottom right, countdown centre only before GO), 08 section 3 (palette), 08 section 7 ("Phase 01–02: use temporary models but establish the target HUD anchors, theme skeleton, real rank/speed/FLOW binding and camera") |
| Built | One `Theme` (`resources/ui/fourward_theme.tres`); view models fed by state copies and confirmed events; rank panel with ordered rows, race label, time, a slim progress bar with checkpoint ticks, speed in km/h, the countdown, an end panel (FINISH, the time and, in the playable race, a Restart button), and the FLOW panel, which **since Phase 02 is bound to the FLOW state** (section 15) and keeps its empty state, with no invented number, until the first grant |
| Tunables (`resources/ui/hud_config.tres`) | `go_seconds` 1.0; `swap_seconds` 0.18; `speed_digits` 3; since Phase 02 `callout_seconds` 1.2 (at most 2.0) and `speed_line_count` 16 (at most 32) |
| Tests and evidence | `tests/ui` (6 suites, 29 tests; the FLOW suites are in section 15); `development/autonomy/evidence/01-hud-shell/` (captures at 1920x1080, 1280x720 and 2560x1080, comparison sheets with pitch pages 2 and 6 and `17_live_race.png`) |

Deviations and limits: the font is the engine font, emboldened and slanted, because licensed fonts cannot be obtained
(KI-008); there are no portraits or module icons (Phases 07 and 09). The one control is the **Restart button** of the end panel: after a race of the playable game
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
disabled in normal production clients. Read-only: a collision display (F3), a state read-out with frame
statistics (F4) and, since Phase 02, a skill read-out (F5: FLOW, combo, boost, Powerstep, speed sources, approach
timing and the skill log; section 15), loaded only in a debug build (`OS.is_debug_build()`,
`scripts/debug/debug_tools.gd`; TD-036, TD-014). The three keys are the whole of the tunables. The rest of the clause
(force start and finish, set points, spawn obstacles, cards, upgrades, speed, checkpoint teleport, AI, simulated
latency and loss, network statistics, seed and manifest regeneration, a combo reset) is not built: the tools that change the
simulation wait for the host request interface of Phase 05 and the other systems of the clause for their phases.
Tests: `tests/debug` (`test_collision_display.gd`, `test_state_readout.gd`).

## 10. FLOW meter, combo and crash (Phase 02)

| | |
|---|---|
| Pack clauses | 01 "FLOW economy" ("One race-local meter, 0–100", the combo tiers, "Combo grace initially 5 s", "A crash resets combo and removes 50% current FLOW", "Tokens grant +2 FLOW each"), "Prevent double-dipping" (the stable `(race, player, opportunity, action)` key, the reward group of one hazard clear, "Per-hazard total FLOW after multiplier capped at 40", the shared launch/landing cap of 25, "No reward when meter full except combo progress"); 01 "Implementation contracts" (every reward decided from ticks and inputs, never from a client claim) |
| Built | `scripts/flow` (layer S between `movement` and `race`): `FlowConfig`, `FlowComponent` (meter, combo, grace, the ledger of paid keys), `FlowEconomy` (the rules, one per race, durations converted once for the tick rate), `RewardGroup`, `SkillLog`. The FLOW part of a tick runs inside `RaceSimulation.step` for each racer in slot order; the FLOW state is part of `RacerState`, of the canonical bytes and of the snapshot, so a restore or a replay cannot pay a key twice (`SNAPSHOT_VERSION` is 5: it rose with the layouts of the meter, the dodge and slide, the Powerstep and the launch) |
| Tests and evidence | `tests/flow/test_flow_state.gd`, `test_flow_combo.gd`, `test_flow_caps_ledger.gd`, `test_flow_crash.gd`, `test_recovery_with_flow.gd`; `tests/data/test_flow_defaults.gd` (every value below against a table that cites its clause); `docs/FLOW_SYSTEM.md` sections 1 to 4, 7 to 10 |

Tunables (`resources/flow/flow_config.tres`; class `FlowConfig`):

| Tunable | Value | Source |
|---|---|---|
| `meter_max_flow` | 100 | pack, 01 |
| `combo_tier_starts`, `combo_multiplier_cap` | 0, 3, 6, 9, 12 (multipliers x1 to x5); cap 5 (data may set x3 or x2) | pack, 01 |
| `combo_grace_seconds` | 5.0 s (300 ticks at 60 per second) | pack, 01 |
| `group_cap_flow`, `launch_group_base_cap_flow` | 40 after the multiplier; 25 base | pack, 01 |
| `crash_deduction_percent` | 50 | pack, 01 |
| `token_flow` | 2 | pack, 01 (the rule is proven by a unit test; **no token exists on any course**, Phase 04) |
| `skill_log_capacity` | 512 | plan value (the pack gives no bound of the log) |

Rules as built: the multiplier is that of the tier before the increment; a grant is clipped at the top of the meter and
at 40 after the multiplier; at a full meter a grant pays no FLOW and still steps the combo; a key that is in the ledger
pays nothing again, whether the cause is a repeat after a recovery, a restore or a replay. **Crash** means every hit and
every fall: it resets the combo, removes 50 % of the current FLOW once per recovery (the respawn of a fall deducts no
second time), discards the Powerstep chain and its charge, and ends a running boost or mini-turbo, which starts the
cooldown; there is no invulnerability from boosting. The finish and a new race reset the transient FLOW state.

Deviations and limits:

| Deviation or limit | Why | Entry |
|---|---|---|
| A grant is decided after the movement of its tick, and the FLOW part of a tick has its own fixed order | The pack gives no place of FLOW inside a tick; the sources reward a clearance that the movement decides | TD-044 item 2 |
| The log of skill decisions is bounded (512) and part of no hash | Plain data for tests and the read-out; the pack asks only that each event logs its reason | TD-044 items 7 and 8 |
| Every hit and every fall is a crash (minor ones included); a crash also ends a running boost or mini-turbo, which starts the cooldown; the meter keeps the floor of half of its value (81 keeps 40; 1 keeps 0), so a crash never costs less than 50 % | A plan rule of `docs/plans/PHASE_02.md` section 4.3; the pack names a crash and the 50 % without these details, and FLOW is a whole number | TD-046 items 1 and 2 |
| FLOW events and snapshot versions 2 to 5 | The canonical bytes carry the FLOW state; the events are on the race event bus | TD-047, TD-048, TD-049, TD-050 |
| Tokens and the passive-gain rule have no source | Tokens belong to Phase 04 | `docs/plans/PHASE_02.md` section 10 |

## 11. Perfect dodge, perfect slide and Powerstep (Phase 02)

| | |
|---|---|
| Pack clauses | 01 "Perfect actions" (the dodge and slide rows: a valid action in a 0.20 s window before the last safe initiation, the obstacle cleared fully, 15 FLOW; "Track authors mark valid opportunities with unique IDs"; "Calculate timing relative to the last safe initiation based on current speed, lane transition duration, jump/slide envelope and obstacle motion"), 01 "Powerstep" (E held on a lane change, +10 per unique qualified transition, the chain of 1.8 s, the tiers, the cashout on release, "Limit cashout to once per 1.5 s", "no empty-chain boosts", "Compare simplified variant where cashout grants FLOW only") and "Prevent double-dipping" (one reward group for a Powerstep and a perfect dodge of the same hazard) |
| Built | `SkillOpportunity` (a typed Resource: stable id, action, approach and clearance, lanes, reward group), `SkillOpportunitySet`, `SkillState` (one attempt per opportunity), `SkillActionValidator` (the last safe initiation by sweep, the window, the matching, the reasons); the Powerstep of `FlowEconomy` and `PowerstepState`. The greybox course has **41 opportunities**: 22 slides (every overhead sign) and 19 dodges (`resources/maps/greybox_opportunities.tres`) |
| Tests and evidence | `tests/flow/test_skill_opportunities.gd`, `test_perfect_windows.gd` (hand-computed windows at 12 and 18 m/s, both rates), `test_perfect_rules.gd`, `test_powerstep_rules.gd`, `test_powerstep_chain.gd`; `development/autonomy/evidence/02-perfect-dodge-slide/WINDOWS.md`; `docs/FLOW_SYSTEM.md` sections 14 and 15 |

Tunables (`flow_config.tres`):

| Tunable | Value | Source |
|---|---|---|
| `perfect_dodge_flow`, `perfect_slide_flow` | 15, 15 | pack, 01 |
| `perfect_window_seconds` | 0.20 s (12 ticks at 60, 24 at 120) | pack, 01 |
| `powerstep_flow` | 10 per unique qualified transition | pack, 01 |
| `powerstep_chain_gap_seconds` | 1.8 s | pack, 01 |
| `powerstep_max_transitions` | 3 | pack, 01 |
| `powerstep_tier_multipliers`, `powerstep_tier_seconds` | x1.08 for 0.8 s, x1.15 for 1.2 s, x1.25 for 1.8 s (Powerstep, Hyperstep, Gold Step) | pack, 01 |
| `powerstep_lockout_seconds` | 1.5 s after the mini-turbo ends | pack, 01 |
| `powerstep_challenge_window_seconds` | 0.40 s | plan value (01 names a "configured challenge window" without a number) |
| `powerstep_commitment_factor`, `powerstep_commitment_seconds` | 0.97 for 0.3 s after the lane change of a skid | plan values ("slight forward speed commitment") |
| `powerstep_cashout_variant` | `MINI_TURBO_AND_FLOW` (the default of 01), confirmed by the A/B of 06 experiment 2 | TD-051 |
| `powerstep_flow_only_cashout_flow` | 8, 24, 60 (the other variant, kept as data) | plan values |

Rules as built: a perfect action is judged once, when it starts, against the last safe initiation computed from the
actual speed, lane path and obstacle motion, and it pays only after the rear of the racer has cleared the hazard; the
first matched action on an opportunity is the racer's only attempt on it for the whole race. A Powerstep skid is a lane
change that starts with E held; it is a normal lane change that then costs a small speed commitment, so an empty weave
with E held is slower than running straight. It qualifies only on a dodge opportunity, started inside the challenge
window, with E held up to the tick in which it qualifies; it pays 10, or 15 once if it is also a perfect dodge (one
reward group, one combo step, one chain charge). A release of E cashes the chain out as a mini-turbo of its tier; a
release without a chain changes nothing, and one inside the lockout or while a mini-turbo runs is refused with its reason.

Deviations and limits:

| Deviation or limit | Why | Entry |
|---|---|---|
| 01 has **no perfect jump**: the 29 hazards that are low barricades, a gap, or a full blocker with no free lane beside it are no opportunity | The table of 01 names a perfect dodge and a perfect slide only | TD-048 |
| An opportunity is live from 12 m before the reach of its hazard (`APPROACH_M`) | A plan value that holds more than the window, a lane change and the way to the last safe initiation at 12 to 18 m/s | TD-048 |
| The challenge window of 0.40 s, the commitment (0.97 for 0.3 s) and the three FLOW-only values are plan values | 01 gives none of them | TD-049 item 1 |
| E must stay down from the skid up to the tick of qualification; a later release ends that Powerstep and the dodge is paid as one without E | 01: "Complete qualified transition while modifier held" | TD-049 item 3 (amended by task `02-powerstep-chain-fix1-1`) |
| A release that is refused while a chain exists consumes the chain | Keeping it would let a player bank a mini-turbo through the lockout | TD-049 item 7 |
| **Powerstep has no measurable time value on the greybox course**: the chain finishes 0.06 points behind perfect dodges without E (`docs/BALANCE_NOTES.md` section 3.2) | A balance finding with proposals; no tunable changed; the feel is unverified | TD-051, KI-007 |
| Route transitions of the Powerstep (technical routes) and its athlete animation are not built | Phase 03 and Phase 07 | `docs/plans/PHASE_02.md` section 10 |

## 12. Boost, Overdrive and the speed sources (Phase 02)

| | |
|---|---|
| Pack clauses | 01 "Boost and Overdrive" ("Shift activates a boost only when enough FLOW and no boost/cooldown is active. Normal boost: 40–99 FLOW, spend 40, +20% speed for 1.5 s. Full 100: activate Overdrive, spend all 100, +25% for 1.8 s, reset combo", "Initial common post-boost cooldown 0.5 s", "strongest active speed multiplier, not unrestricted multiplication; cap effective forward speed", "avoid stacking durations by repeated triggers", "No passive invulnerability or automatic obstacle clearing"); MASTER 6 (speed cap 18 m/s) |
| Built | `BoostState`, the boost rules of `FlowEconomy`; `FlowEconomy.strongest_multiplier` over the active sources (boost, Overdrive, mini-turbo); `RaceSetup.speed_scales`; the cap and the eased acceleration of the integrator |
| Tests and evidence | `tests/flow/test_flow_boost.gd`, `test_flow_speed.gd`, `test_flow_crash.gd`, `test_skill_guard_boost.gd`; `docs/FLOW_SYSTEM.md` sections 5 and 6 |

Tunables (`flow_config.tres`): `boost_threshold_flow` 40, `boost_spend_flow` 40, `boost_multiplier` 1.2,
`boost_seconds` 1.5 s, `overdrive_threshold_flow` 100, `overdrive_spend_flow` 100, `overdrive_multiplier` 1.25,
`overdrive_seconds` 1.8 s, `boost_cooldown_seconds` 0.5 s; every one is a pack value of 01. The speed cap stays 18 m/s
(`movement_config.tres`).

Rules as built: a press of Shift is judged before the movement of its tick and is refused with a logged reason while
a boost, an Overdrive or the cooldown runs, during a recovery, and below 40 FLOW (a refusal changes neither speed nor
FLOW); at 100 FLOW the press is an Overdrive and resets the combo; from 40 to 99 it is a boost that keeps it. Sources
never multiply: the strongest one sets the target speed, the integrator eases towards it, and the speed never exceeds
18 m/s. Repeated presses never extend a duration, and a boost protects from no hit.

| Deviation or limit | Why | Entry |
|---|---|---|
| A press in a recovery is refused | A plan rule; the pack names none | TD-045 item 5 |
| A change of the multiplier changes the target speed, never the speed of a tick | The eased acceleration of 01 | TD-028 item 8, TD-045 item 3 |
| The largest effective speed of every configuration measured is 14.4 m/s (boost) or 15.0 m/s (Overdrive) | Measured by the comparison tool, not a rule: the cap of 18 m/s is never approached | `docs/BALANCE_NOTES.md` section 3.3 |
| Uptime under a multiplier is high on the baseline run: 60.2 % of the racing ticks, at most 2.27 s in a row | A watch item for playtests, not a defect; no tunable changed | `docs/BALANCE_NOTES.md` section 3.3, proposal 2 |

## 13. The marked launch: trick and landing (Phase 02)

| | |
|---|---|
| Pack clauses | 01 "Perfect actions" (aerial trick: "One press during a marked ramp/drop trick window (initial 0.30 s); credit after controlled landing", 10; perfect landing: "Press Space in last 0.15 s before eligible surface contact; land safely", 15, with "a small landing penalty" without it), 01 "Inputs" (the airborne priority of `JUMP_CONTEXT`), "Prevent double-dipping" (the shared launch group cap 25) |
| Built | `LaunchRamp`, `LaunchOpportunity` and `LaunchJudge`: one ramp at 642 to 648 m in lane 0 of the greybox course (lip 0.8 m, take-off 10 m/s upward) and an eligible landing surface from 648 to 672 m; `LaunchState` in `RacerState` |
| Tests and evidence | `tests/movement/test_launch_ramp.gd`, `tests/flow/test_trick_landing.gd` (16 tests), `tests/camera/test_launch_view.gd`; `docs/FLOW_SYSTEM.md` section 16; `development/autonomy/evidence/02-trick-landing/` |

Tunables (`flow_config.tres`): `trick_flow` 10, `perfect_landing_flow` 15, `trick_window_seconds` 0.30 s (18 ticks at
60), `landing_window_seconds` 0.15 s (9 ticks) (pack values); `landing_penalty_speed_factor` 0.85 and the trick offset
after the take-off of 0.05 s (plan values).

Rules as built: running over the lip on the ground is a launch; the trick is one press in its window, credited only
after a controlled landing, and the perfect landing one press in the last 0.15 s before contact on the eligible
surface; one press is used by one action, and a press both windows would take is the landing's. Without a perfect
landing the racer keeps 0.85 of its forward speed; a landing elsewhere pays and costs nothing; a hit or a fall during
the launch closes it unpaid. An ordinary jump on flat track opens no launch.

| Deviation or limit | Why | Entry |
|---|---|---|
| The penalty factor 0.85 and the trick offset 0.05 s are plan values | 01 names "a small landing penalty" without a number | TD-050 item 3 |
| One launch in one race; the ramp stands in lane 0 where none of the 14 recorded Phase 01 scripts reaches, so their finish ticks are unchanged | The deliverable asks for "one trick/landing opportunity" | TD-050 |
| The grind hop and the card jump of the priority list are not built | Phase 03 and Phase 06 | TD-050 |
| The head of the racer on the ramp lies above the ground band of V2 | Judged with the camera feel work | KI-067 |
| The trick animation of the athlete is not built | Phase 07 | `docs/plans/PHASE_02.md` section 10 |

## 14. Exploit guards and the skilled run (Phase 02, gate criteria G1 to G3)

| | |
|---|---|
| Pack clauses | 05 gate of Phase 02 ("Empty weaving and repeated action spam award zero; skilled baseline run beats safe run; collision recovery works"); 01 "Prevent double-dipping"; 06 experiments 1 to 3 |
| Built | Test kits and two tools, no game code: the guard suites E1 to E5 of `docs/plans/PHASE_02.md` section 4.1 (empty weave with and without E held, action spam every tick and at seeded intervals, repeated opportunity after a recovery and a restore, seeded fuzz of 5 s sequences, empty boosts), recovery with FLOW (section 4.3), a safe and a skilled recorded script for the greybox course, and the comparison tool |
| Tests and evidence | `tests/flow/test_skill_guard_weave.gd`, `test_skill_guard_spam.gd`, `test_skill_guard_repeat.gd`, `test_skill_guard_fuzz.gd`, `test_skill_guard_boost.gd`, `test_recovery_with_flow.gd`, `test_skilled_vs_safe.gd`; tools `tests/flow/skill_guards.gd` and `tests/flow/skill_comparison.gd`; logs `skill_guards.jsonl` and `skill_comparison.jsonl` in `development/autonomy/evidence/02-skill-gate-suites/`, `02-skilled-vs-safe/` and `02-status-docs/` |

As measured by the comparison tool on the final tree of this task (`development/autonomy/evidence/02-status-docs/skill_comparison.jsonl`):
the safe run finishes clean at 60.242 s with FLOW 0, no boost and no perfect action; the skilled run finishes clean at
54.380 s at 60 ticks per second, an improvement of 9.73 %, which lies inside the target band of 06 (5 to 12 %); at 120
ticks per second the improvement is 9.73 % as well. The skilled run makes 19 boosts and spends 760 of the 775 FLOW it
earns; its largest effective speed is 14.4 m/s. These are the numbers of one scripted pilot on one course and one seed,
not a statement about players: whether the skill loop feels good is unverified (KI-007).

| Deviation or limit | Why | Entry |
|---|---|---|
| The skilled run is a recorded script pressed by a pilot tool, not an AI or a person | 05 asks for a "skilled baseline run"; scripts are the plan's definition | `docs/plans/PHASE_02.md` section 4.2, TD-051 |
| Combo tiers x4 and x5 never change a grant under the per-hazard cap of 40; a boost threshold of 80 gives no boost on this course; a grace below 2.5 s leaves the band | Balance findings with proposals, no tunable changed | `docs/BALANCE_NOTES.md` sections 3.3 and 4 |
| The logs count the perfect actions by kind but not the FLOW granted per source | A `flow_granted` event carries the reason, not the source | `docs/BALANCE_NOTES.md` section 5 |

## 15. Feedback: the FLOW panel, callouts, effects, camera, cues and the read-out (Phase 02)

| | |
|---|---|
| Pack clauses | 01 "HUD and audiovisual feedback" (the FLOW meter shows value, ready state, Overdrive state and combo tier; PERFECT DODGE, PERFECT SLIDE, TRICK, CLEAN LANDING and GOLD STEP text; "Brief feedback, no giant notifications over hazards"; Powerstep sparks and a small three-pip feedback; "tier colour plus shape/label communicates state"; reduced flashes, effects, speed lines and camera shake), 01 "Developer HUD", 08 section 5 (FLOW bottom left) and section 7 ("real rank/speed/FLOW binding"), MASTER 6 (the "slight boost FOV" and the "unobtrusive offscreen indicators"; the camera shake and its reduction are the item "Reduced flashes, effects, speed lines, camera shake" of 01 "HUD and audiovisual feedback" above), MASTER 10 and 13 (original audio) |
| Built | `FlowViewModel` and `HudFlowPanel`; `HudCalloutModel` with its stack and rows; `HudBoostOverlay`; `RacerEffectsModel` and `RacerEffects` (sparks, pips, trails, accent band); the field-of-view spring and the shake of `FollowCameraModel`; `OffscreenIndicators` and the HUD markers; `SkillReadout` (F5, debug builds); `AudioManager` with `AudioCueSynth`, a capped voice pool and 18 synthesised cues. All of it reads copies of the race state and confirmed events and writes no simulation state |
| Tests and evidence | `tests/ui/test_flow_view_model.gd`, `test_flow_hud.gd`, `test_hud_feedback.gd`; `tests/racers/test_racer_effects.gd`; `tests/camera/test_boost_view.gd`; `tests/audio/test_audio_cues.gd`; `tests/data/test_audio_cue_defaults.gd`; `tests/app/test_simulation_driver.gd` (KI-056); `development/autonomy/evidence/02-flow-hud-feedback/` (`CAPTURES.md`, captures) and `02-flow-audio-cues/CUES.md`; `docs/FLOW_SYSTEM.md` section 19 |

Tunables and values:

| Tunable | Value | Source |
|---|---|---|
| FLOW panel | ten segments, a marker after the fourth; "READY" from 40, "OVERDRIVE READY" at 100; width 512 px on a canvas of 1080 | plan values (TD-054) |
| Callouts | five (PERFECT DODGE, PERFECT SLIDE, TRICK, CLEAN LANDING, GOLD STEP), each with its own label and shape; at most three at once; `callout_seconds` 1.2 (at most 2.0) | pack text; plan values |
| Effect caps | sparks 24 (6 with reduced effects), trail 20, accent band 20, pips 3 | plan values (TD-053) |
| Screen | `speed_line_count` 16 (at most 32); an edge flash of 0.3 s at the start of an Overdrive | plan values |
| Camera | `boost_fov_degrees` 1.5, `overdrive_fov_degrees` 3.0, `fov_rate` 6.0; shake 0.06 m for 0.35 s at 17 and 23 Hz | plan values (TD-052); the base field of view 62 degrees stays inside the pack range |
| Cues | 18 streams made at run time from `resources/audio/feedback_cues.tres`, 44,100 Hz, 16-bit mono, every peak at most 0.70 of full scale, priorities SKILL, ALERT and HAZARD, `voice_cap` 8, default bus `Master` | plan values (TD-056) |

Rules as built: the panel stays in its empty state until the first grant of the race; a refused grant publishes no
event, so it shows no callout and plays no cue; the effects are fixed pools that replace their oldest particle; the
reduced-effects and reduced-motion flags turn off the shake, the flash, the speed lines, the trails, the accent band
and the widening of the field of view, and cap the sparks, while the pips, the panel and the callouts stay.

Deviations and limits:

| Deviation or limit | Why | Entry |
|---|---|---|
| Every shape, colour and size of the panel, the callouts and the effects is **temporary**; the font is the engine font | Final HUD art and display type belong to Phase 09 and KI-008 | TD-054, KI-008 |
| The sounds are synthesised by project code; no recording, no music, no voice exists | Licensed or recorded audio cannot be obtained; the cues are original | TD-056, KI-008, `docs/ASSET_LICENSES.md` |
| What a person hears or sees is unverified; the cues are tested headless and ran with the real driver in a rendered race that began no cue | No human playtest | KI-007 |
| A lane change is drawn in the frame of its first tick or the next; the drawing stays as it is | A decision, not a defect: it follows the interpolation of TD-002 | TD-055 (closes KI-056) |
| The GRIND callout, slipstream feedback and the host/prediction mismatch of the developer HUD are not built | Phase 03 and Phase 05 | `docs/plans/PHASE_02.md` section 10 |
| The performance gate of Phase 02 is **not passed**: under the render-scale 2.0 proxy the FLOW corridor stays inside its budget up to density 4, and one peak of draw calls at density 4 exceeds the Phase 01 limit (287 against 285 after the additions) | Recorded and deferred by D-030; the effects are to be drawn with fewer, steadier draw calls | KI-071, `docs/PERFORMANCE_REPORT.md` entry 3 |

## 16. What is measured, and where it stops

The delay from input to the first drawn frame that shows it, the cost of a step and of a replay, and the frame time
of the stress corridor were measured on the reference PC (Phase 01; `docs/PERFORMANCE_REPORT.md` entry 2); entry 3
measures the stress corridor with the FLOW simulation, effects and cues on an exported release build, and the gate
that it serves is not passed (KI-071). The balance numbers of section 14 are those of one scripted pilot. Not measured
and not claimed: device and display latency, how anything feels or sounds, lower-spec or midrange hardware, a
controller in hand.
