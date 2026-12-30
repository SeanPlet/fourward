# Handover: 03-rail-grinding

## Goal
Rails, GrindState, grind hop, rail transfers, technical connectors, rewards rail grind 10 and perfect route
transition 20 (docs/plans/PHASE_03.md section 4.4; row C3 of 4.2), snapshot version 7, data suite, FLOW_SYSTEM.md
extension, KI-072 closed. Evidence: development/autonomy/evidence/03-rail-grinding/ (COMMANDS.md, RAIL_WINDOWS.md).

## STATE (SESSION 1 END: returned partial on the supervisor's wrap-up at 82 % context)
- **NO CODE, TEST OR DOCUMENT CHANGED.** Session 1 was reading and design only. Files written: this handover and
  evidence `development/autonomy/evidence/03-rail-grinding/COMMANDS.md` (section 1: the one command run).
- The only check run: `tools/dev/import` on the unchanged tree of HEAD 9935af8: exit 0
  (`first_scan_filesystem` DONE, `loading_editor_layout` DONE, no error line).
- `run_msec` before the task: **NOT measured yet** (`tools/dev/run_tests` was not run in session 1; the last
  figure of task 03-route-graph was 55569 ms, 125 suites, 911 tests, failed=0). Measure it FIRST in session 2,
  before any code change, and write it into COMMANDS.md section 2. New suites must stay small (about 4 s of the
  60 are left): few short fixture races, no hash per tick.
- The design below is complete and decided: session 2 starts writing code at once, without reading the files of
  the "Reading DONE" list again (open a file only at the place that is being edited).
- Reading DONE (do not read again, the facts needed are below): plan 03, pack 01, handover of 03-route-graph,
  docs/FLOW_SYSTEM.md sections 0 to 16, scripts/movement/{movement_integrator,motion_state,step_report,
  route_network,route_connector,movement_params}.gd, scripts/race/{race_simulation,racer_state,race_course,
  route_graph,race_progress_tracker,race_events,race_setup,course_route}.gd, scripts/flow/{skill_action_validator,
  launch_judge,launch_state,launch_opportunity,skill_opportunity,skill_opportunity_set,skill_log,skill_log_entry,
  flow_config,flow_change}.gd, scripts/core/skill_action_id.gd, tests/race/{route_kit,race_kit,test_route_skills}.gd,
  tests/data/{test_flow_defaults,default_table}.gd, tests/architecture/test_interface_document.gd.
- NOT yet read (read only when the step needs it): docs/FLOW_SYSTEM.md from line 1162 (sections 17.4 to 19),
  scripts/movement/{collision_proxy,hazard_field}.gd (height fields of a proxy, for the clearance check),
  tests/movement/test_collision_proxy.gd (it holds the StepReport field list), tests/data/test_course_data.gd
  (`LAYOUT_PROPERTIES`), tests/flow/test_flow_state.gd (sizes 395/456/1665, refused versions), the ARCH blocks.

## Facts of the code that the design uses
- Layers (R12): core < movement < flow < race. `MotionState` bytes must NOT change (free-run/hazard-run pins);
  its `Mode` enum is written as u8, so appending `GRINDING` (MODE_COUNT 5) keeps the layout.
- `MovementIntegrator._advance`: (A) slide end, (B) presses, (C) actions, (D) move + sweep, connector block,
  (E) landing/ground/fall, (F) buffers and recovery. `was_airborne` is taken after (C). `step_on_course(state,
  input, multiplier, racing_tick, hazards, anchors, report, ground)`; `_init(params, network = null)`.
  Free bits: `1 << 14` and up (`ROUTE_CHANGED` is `1 << 13`).
- `RaceSimulation.step` per racer: `_flow.before_movement`; JUMP_CONTEXT of an open launch ->
  `_validator.take_air_press` (a taken press is removed from the input: `_air_input`); `step_on_course`;
  ROUTE_CHANGED re-bases `s0`/`lateral0`; harm -> `_flow.crash`; `after_movement` (perfect actions);
  `after_launch`; queued grants; `_flow.after_movement`; `_tracker.advance`; finish -> `_flow.finish`,
  `finish_launch`; flow events through `_add_flow_events(pending, tick, slot, changes)` which maps
  `FlowChange.kind` -> `RaceEvents.FLOW_TYPES[kind]` (so a new event type = a new `FlowChange.Kind` appended +
  the type appended to `RaceEvents.ORDER` and `FLOW_TYPES`).
- A grant: `FlowEconomy.grant(flow, SkillEvent.skill(key, group_id, RewardGroup.Kind.HAZARD, base)) -> paid`;
  pattern of reasons in `LaunchJudge._grant` (had_key -> `duplicate`; key not entered -> `ledger_full`/`invalid`;
  `_paid == 0 and full` -> `meter_full_combo_only`; else `granted`) with a `FlowChange.Kind.PERFECT_ACTION`
  (amount = opportunity id, cause = outcome tag, key). Records: `SkillLogEntry` appended to `_economy.get_log()`.
- Action codes in use: 1 dodge, 2 slide, 3 powerstep, 4 cashout, 5 trick, 6 landing. NEW: 7 rail grind,
  8 route transition.
- Register numbers free: TD-058, KI-075, ARCH section 4.27. `resources/maps/greybox_course.tres` must write every
  export of `RaceCourse` (add the new ones empty) and `LAYOUT_PROPERTIES` of tests/data/test_course_data.gd names them.
- Every race hash pin changes with a layout change: re-pin by docs/TESTING_GUIDE.md section 9.3 (old value, new
  value, reason, confirmed by a second run); files: tests/race/test_recorded_scripts.gd (28),
  test_race_determinism.gd (4), tests/app/test_scripted_race_runs.gd (2), tests/flow/test_recovery_with_flow.gd (2),
  test_skilled_vs_safe.gd (8), sizes and refused versions in tests/flow/test_flow_state.gd. Finish ticks and
  fractions must NOT change.
- Hygiene: tabs, at most 100 columns, typed GDScript, snake_case files, every `class_name` registered
  (`tools/dev/import` after adding one). ARCH section 4 `gdscript` blocks must equal the public declarations of
  every class listed in `IMPLEMENTED` of tests/architecture/test_interface_document.gd.

## DESIGN DECIDED (implement exactly this; record it as TD-058)
### Data (all in scripts/movement, Resources, defaults = plan values checked by tests/data/test_rail_defaults.gd)
- `GrindRail` (grind_rail.gd): authored: `id` (opportunity id of its rail grind, one name space with skill
  opportunities, launches, landings, transfers, transitions), `group_id`, `route_id`, `start_s`, `end_s`,
  `lane` (the lateral line is the centre of this lane of its route, so a racer that leaves the rail is in a lane),
  `height_s`/`height_m` (knots of the height above the route surface, linear between, level beyond; empty = 0 m),
  `entry_s` (centre of its entry volume). Export group "Plan values (TD-058)": `entry_s_tolerance_m` 2.0,
  `entry_lateral_tolerance_m` 0.55, `entry_height_tolerance_m` 0.3, `min_entry_speed_mps` 9.0,
  `speed_cap_mps` 18.0, `required_clearance_m` 1.8 (check the standing height of MovementConfig and use it).
  `height_at(s)`, `problems()`.
- `RailTransfer` (rail_transfer.gd): `id` (opportunity id of its perfect route transition), `group_id`,
  `from_rail_id`, `to_rail_id`, `at_s` (the marked connector: the window opens here on the from-rail);
  plan value `window_seconds` 0.3. The window is the stretch `[at_s, at_s + from_rail.speed_cap_mps *
  window_seconds)` of the position at the START of a tick (derived from speed, stateless; at the cap it is
  `window_seconds` long, slower racers get longer).
- `RouteConnector` gains: `technical: bool = false`, `transition_id: int = 0`, `transition_group_id: int = 0`,
  `transition_window_seconds: float = 0.3` (plan value).
- `GrindState` (grind_state.gd, RefCounted, in `RacerState.grind`, written after `launch`; 7 x s64 = 56 bytes;
  NONE = -1): `rail_id`, `transfer_id` (in progress) [both written by the integrator]; `entry_tick`,
  `exit_rail_id`, `exit_kind` (0 none, 1 end, 2 hop), `jump_tick` (race tick of the last jump start or hop),
  `transition_id` (technical connector crossed in the air, unresolved until the landing) [written by the judge].
  `read_from` refuses: a value below NONE, a transfer without a rail, entry_tick set without a rail or the
  reverse, exit_kind outside 0..2, exit rail without kind or the reverse, rail and exit rail both set.
- `RailField` (rail_field.gd, RefCounted, built at set-up like `HazardField`): `_init(rails, transfers,
  lane_counts: PackedInt32Array, lane_width)`; per rail packed arrays; `index_of(id)`, `id_at`, `route_at`,
  `lane_at`, `lateral_at`, `end_s_at`, `speed_cap_at`, `height_at(index, s)`, `entry(route_id, s, lateral, lane_to,
  start_height, height, vertical_speed, forward_speed) -> index or NONE`, `transfer(rail_index, s0, direction) ->
  transfer index or NONE`, `missed_transfer(rail_index, direction)`, `transfer_id_at`, `transfer_target_at`,
  `transfer_index_of(id)`.
- `RaceCourse` gains `rails: Array[GrindRail]`, `rail_transfers: Array[RailTransfer]`, `build_rail_field()`.
- `FlowConfig` gains `rail_grind_flow = 10` and `route_transition_flow = 20` in the first pack group (+ the two
  lines in resources/flow/flow_config.tres, + two rows in tests/data/test_flow_defaults.gd, 37 -> 39, citing the
  rows "| Rail grind | Enter tagged rail from valid jump/route and complete designated section or exit cleanly. |
  10 |" and "| Perfect route transition | Successfully traverse authored technical connector with
  timing/clearance condition. | 20 |" of 01).

### Movement (MovementIntegrator; everything guarded by `_rails != null and grind != null`, so a course without
rails moves as before, to the bit)
- `_init(params, network = null, rails: RailField = null)`; `step_on_course(..., ground = null, grind: GrindState
  = null)`. New mode `MotionState.Mode.GRINDING`. New bits: `GRIND_STARTED 1<<14`, `GRIND_ENDED 1<<15` (left at the
  designated end), `GRIND_HOPPED 1<<16`, `TRANSFER_STARTED 1<<17`, `GRIND_TRANSFERRED 1<<18`, `GRIND_LOST 1<<19`
  (knocked off by a hit, always with HIT_MINOR/HIT_MAJOR), `TRANSFER_MISSED 1<<20` (a lane press towards a
  transfer of the rail outside its window). `StepReport` gains `rail_id` (the rail entered, or left),
  `transfer_id` (started, completed or missed), `crossed_in_air` (the racer was AIRBORNE during the move of a
  ROUTE_CHANGED tick).
- **Entry (snap)**, checked after the connector block and before (E), only if not GRINDING at the start of the
  tick (after (C)), mode GROUNDED or AIRBORNE (not SLIDING, not RECOVERING), no hit in this tick,
  `recovery_ticks_left <= 0`: a rail of the racer's route with `|s - entry_s| <= entry_s_tolerance_m`,
  `|lateral - lane centre| <= entry_lateral_tolerance_m` and `lane_to == rail.lane` (not moving away),
  `vertical_speed <= 0` (not rising), `start_height >= 0` (not falling below the surface),
  `start_height >= H - tol` and `height <= H + tol` with `H = height_at(s)` (swept in height: no tunnelling at any
  rate), `forward_speed >= min_entry_speed_mps`. A GROUNDED racer enters a rail whose height is within the
  tolerance of the surface ("route entry"); an AIRBORNE one comes down on it ("valid jump"). Snap: mode GRINDING,
  height H, vertical speed 0, lateral = lane centre, lane_from = lane_to = lane, lane change ended, queued shifts,
  jump and slide buffers and coyote cleared, forward speed = min(speed, cap), `grind.rail_id` set. (E) is
  skipped in every tick that is GRINDING after (C) or that snapped.
- **On the rail**: forward target = min(base x multiplier, speed cap, rail cap), speed clamped to the rail cap;
  height = rail height (in a transfer: linear between the two rail heights by the lane change progress); no
  `_try_jump`, no `_try_slide`; JUMP (W) only fills the jump buffer; SLIDE only its buffer.
- **Grind hop**: a JUMP_CONTEXT press in a GRINDING tick, in (C): mode AIRBORNE, vertical speed = jump speed,
  jump buffer cleared (the press is used once), `grind.rail_id = NONE`, a running transfer goes on as an airborne
  lane change; bit GRIND_HOPPED; the air move of (D) runs in the same tick, as for a jump.
- **Lane press on a rail**: starts a transfer only if no transfer runs and a transfer of the rail in that
  direction has `at_s <= s(start of tick) < at_s + cap x window`: lane_to = target lane, TRANSFER_STARTED,
  `grind.transfer_id`; the lateral move is the normal lane change (`lane_change_ticks`, first move in the press
  tick); on completion `grind.rail_id` = target rail, `transfer_id = NONE`, GRIND_TRANSFERRED (`report.rail_id` =
  the rail left). Every other lane press on a rail is dropped (no queue); towards a transfer outside its window
  it is TRANSFER_MISSED.
- **Designated end**: `s >= end_s` after the move, not in a transfer: GRIND_ENDED; height of the end at most the
  landing tolerance -> GROUNDED at 0, else AIRBORNE with vertical speed 0 and coyote time (an edge).
- **A hit while grinding**: the racer is knocked off first (AIRBORNE, vertical speed 0, grind cleared,
  GRIND_LOST), then the stumble or crash of Phase 01. Course checks make it impossible on a valid course
  (required clearance).
- Falls are the falls of Phase 01: a racer that left a rail (hop or elevated end) and comes down where the
  course has no ground is placed at an anchor of its route at or behind `ground_lost_s` (stage filter unchanged).

### Race step and rewards (new `GrindJudge` in scripts/flow, owned by `SkillActionValidator`, like `LaunchJudge`)
- JUMP_CONTEXT priority (01 "Inputs"): a racer that is grinding at the start of the tick -> the press is the
  grind hop and the launch windows are not asked; else an open launch -> landing window, then trick window
  (unchanged); else the jump of the movement. One action per press. A rail entry while a launch is open closes
  the launch as a controlled landing that is not on the eligible surface (trick paid if pressed,
  `perfect_landing`/`not_eligible`, no penalty): `LaunchJudge.after_launch` treats GRIND_STARTED like LANDED.
- The judge runs only if the course has rails or technical connectors (`RaceSimulation` keeps a flag; greybox
  untouched), after `after_launch`: `after_movement(tick, slot, grind, flow, motion, bits, report)`, and
  `finish(...)` at the finish.
- Rail grind (key: race, slot, rail id, action 7; group of the rail, kind HAZARD; base `rail_grind_flow`):
  decided when the racer is safe after leaving the rail: GRIND_ENDED and on the ground in that tick -> now;
  GRIND_ENDED or GRIND_HOPPED in the air -> pending (`exit_rail_id`, `exit_kind`) until LANDED without harm or a
  snap on a rail (clean exit) -> paid; a hit or fall first -> record `hit`/`fell`, nothing; finish -> `finished`.
  GRIND_TRANSFERRED -> the rail left is paid (clean exit), then the transfer's route transition. GRIND_LOST ->
  `hit`. A paid id is `duplicate` for ever (ledger); a grind that ended in a fall leaves the id unpaid, and a
  later clean grind of that rail is its first payment (decision: no attempt list; recorded in TD-058).
- Perfect route transition (key: race, slot, transition id, action 8; base `route_transition_flow`): a rail
  transfer pays when it completes (GRIND_TRANSFERRED; its timing condition is the window, its clearance
  condition the arrival on the target rail unharmed; a hit during it -> `hit`); TRANSFER_MISSED -> record
  `outside_window`. A technical route connector pays when the racer crossed its point in the air
  (`report.crossed_in_air`) from a jump or hop whose take-off tick lies in the last
  `seconds_to_ticks(transition_window_seconds)` ticks up to and including the crossing tick, and then lands
  (LANDED or a rail snap) without harm: pending in `transition_id`; crossed on the ground -> `not_airborne`;
  in the air from an earlier jump -> `outside_window`; harm before the landing -> `hit`/`fell`; finish ->
  `finished`. The racer is moved in every case.
- Outcomes `rail_grind`, `route_transition` (also the tags of their `perfect_action` events, magnitude = id);
  reasons `granted`, `meter_full_combo_only`, `duplicate`, `ledger_full`, `invalid`, `hit`, `fell` (new),
  `finished`, `outside_window`, `not_airborne` (new).
- New event types appended to `RaceEvents.ORDER`/`FLOW_TYPES` and `FlowChange.Kind`: `grind_started` (magnitude
  rail id; tag `jump`, `route` or `transfer`), `grind_ended` (rail id; tag `completed`, `hop`, `transfer`, `minor`
  or `major`), `transfer_started` (transfer id; tag `left` or `right`).
- `SNAPSHOT_VERSION` 7. `restore` refuses: version 6 and older; mode GRINDING without a rail of the racer's
  route and a rail without mode GRINDING; a rail, transfer or transition id that the course does not have;
  `entry_tick`/`jump_tick` at or after the restored tick.
- Course checks (`RaceCourse.problems`, each with a named reason): unknown route; lane outside the route; `start_s
  < end_s` inside the route; entry volume inside the rail's stretch (`start_s <= entry_s <= end_s`); knots in
  order and finite, heights >= 0; tolerances and speeds positive and finite; two rails of one route and lane
  that overlap; an id that stands twice in the one id name space, or a group that is a launch group; a rail
  nearer than 1 m to a connector end (`graph.clearance_problems`); required clearance: a solid proxy (not a
  gap) in the lane of the rail (and of the target rail over a transfer) whose reach meets the stretch and whose
  height range meets `[H, H + required_clearance_m]` ("a rail never forces a hit"); transfer: both rails exist,
  same route, adjacent lanes, window inside both rails. `RaceSetup.problems` (it knows the tick and the lane
  change time): the window of a transfer plus the way of one lane change at the cap ends inside the target
  rail; every entry volume and window is at least one tick wide at the speed cap.

### Tests and evidence planned
- Fixture tests/race/rail_kit.gd (open course of `Kit.load_open_course`, 5 lanes, checkpoints 60 and 120, finish
  180): rail 701 lane 1 from 30 to 80 at 0.8 m (gate 0 at 60 inside it), rail 702 lane 2 from 40 to 100 at 0.8 m,
  transfer 711 from 701 to 702 at 50 m, a gap in lane 2 after 88 m with an anchor behind it (fall after a hop),
  ground-level rail 703 in lane 0 from 130 to 150 (route entry), branch route 1 (2 lanes, fork from lanes 3 and 4
  at 110 m marked technical with transition 721, merge at 142 m, gate 1 at 10 m of the branch, an anchor).
- Suites, each at 60/120 ticks/s and 12/18 m/s: tests/movement/test_rail_field.gd; tests/race/test_rail_entry.gd
  (snap at each boundary, none just outside: s, lateral, height, speed; rising, sliding, recovering, below the
  surface); test_rail_grinding.gd (lane input, transfer window first/last tick and the ticks beside, wrong
  direction, hop, cap, the three exits, anchor of a fall, gates while grinding in order, priority of
  JUMP_CONTEXT with a ramp before a rail); test_rail_rewards.gd (10 once, nothing after a fall, 20 with the
  condition and none outside, caps/ledger/combo, reasons, respawn/restore/replay); test_rail_validation.gd (named
  negatives); snapshot tests (bytes, refusals, version 6 refused); tests/data/test_rail_defaults.gd.
- Tool tests/race/rail_windows_tool.gd -> evidence RAIL_WINDOWS.md (entry, transfer and transition windows in
  ticks at 12/18 m/s and both rates, each confirmed by the integrator).
- Docs: FLOW_SYSTEM.md (header note naming the audio cues of 02-flow-audio-cues and section 13 row marked done =
  KI-072 closed; new section 20 "Rails and route transitions"; sections 0, 1, 8, 9, 10, 12, 13, 16.4), ARCH
  (4.27 + refined blocks + section 5 rows), TD-058, KNOWN_ISSUES (KI-072 closed, section J row, new KI for what
  stays open: Powerstep on a tagged route transition is not built; rails are not drawn until task 8),
  TESTING_GUIDE (9.1, 9.3 re-pin table, 9.6 tool), DEVELOPMENT_STATUS Phase 03 task log row, COMMANDS.md.

## EXACT NEXT ACTION (session 2)
1. `tools/dev/run_tests` on the unchanged tree: record `run_msec` before (COMMANDS.md section 2). (`tools/dev/import`
   was run in session 1: exit 0.)
2. Step A, additive, nothing else changes: scripts/movement/grind_rail.gd, rail_transfer.gd, grind_state.gd,
   rail_field.gd; `tools/dev/import` (registers the four classes); unit suite tests/movement/test_rail_field.gd
   (height profile, entry test at each boundary, transfer window half-open, lookups);
   `tools/dev/run_tests -- --filter=test_rail_field`, then `-- --filter=tests/hygiene/`.
3. Step B: `MotionState.Mode.GRINDING` (MODE_COUNT 5), the integrator (`_init(params, network, rails)`,
   `step_on_course(..., ground, grind)`, the bits `1 << 14` to `1 << 20`), `StepReport` (`rail_id`, `transfer_id`,
   `crossed_in_air`; tests/movement/test_collision_proxy.gd holds its field list);
   `tools/dev/run_tests -- --filter=tests/movement/`: the free-run and hazard-run pins must hold unchanged.
4. Step C: `RouteConnector` technical fields, `RaceCourse.rails`/`rail_transfers`/`build_rail_field` + checks
   (+ greybox .tres and `LAYOUT_PROPERTIES`), `RacerState.grind` + bytes, `FlowConfig` (+ .tres + two table rows),
   `FlowChange.Kind` + `RaceEvents` (three types), `GrindJudge` + validator hooks + `LaunchJudge` (GRIND_STARTED
   like LANDED, not eligible), `RaceSimulation` (wiring, priority of JUMP_CONTEXT, `SNAPSHOT_VERSION` 7, restore
   checks), `RaceSetup.problems` rules. Then `tools/dev/import` and the full run: only hash pins, the sizes of
   tests/flow/test_flow_state.gd, the event catalogue test and the ARCH document test may fail; finish ticks
   and fractions must be unchanged. Keep that output as evidence `repin_first_run.txt` (old and new values).
5. Step D: re-pin (TESTING_GUIDE 9.3), ARCH blocks (new section 4.27 + refined blocks + `IMPLEMENTED`), green run.
6. Step E: fixture tests/race/rail_kit.gd and the suites of "Tests and evidence planned"; bite runs (mark
   `MUTATION`, revert, grep); the tool and RAIL_WINDOWS.md.
7. Step F: TD-058, FLOW_SYSTEM.md (KI-072), KNOWN_ISSUES, TESTING_GUIDE, DEVELOPMENT_STATUS row, COMMANDS.md;
   final `tools/dev/import` + `tools/dev/run_tests` with `run_msec` under 60000.
Update this file after every step (what is written, what ran green, what is unverified).
