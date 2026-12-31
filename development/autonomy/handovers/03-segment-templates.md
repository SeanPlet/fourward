# Handover: 03-segment-templates

## Goal
`scripts/track_generation` (layer S, after `scripts/race`): `TrackSegmentDefinition`, a segment registry, an
assembler (ordered segment ids -> multi-route `RaceCourse` of task 03-route-graph, stable ids from segment
position and local id), the eight templates of docs/plans/PHASE_03.md section 4.6 as data under
resources/maps/segments/, the fixed Phase 03 course, docs/TRACK_SEGMENT_GUIDE.md, TD entry (layer order,
`min_reaction_seconds`), the architecture scan. Evidence: development/autonomy/evidence/03-segment-templates/
(COMMANDS.md, SEGMENTS.md).

## STATE AT THE SUPERVISOR CHECKPOINT OF SESSION 1 (66 % context): NO FILE OF THE TASK IS WRITTEN YET
Session 1 was reading and design only. Nothing under scripts/, tests/, resources/ or docs/ was changed.
- Baseline, unchanged tree at HEAD dda06cf: `tools/dev/run_tests` exit 0, `TESTS_SUMMARY suites=135 tests=983
  failed=0`, `TESTS_DURATION run_msec=59474`, `TESTS_HELD files=73 changed=0`, `TESTS_LONG held_back=19`.
  **This is `run_msec` BEFORE the task (write it into COMMANDS.md section 1).** `tools/dev/import` not run yet.
- **TIME IS THE FIRST PROBLEM: the default run has about 0.5 s of room under the 60 s rule** (task
  03-slipstream measured 59247 to 59950 ms on this tree). New suites must stay under about 0.8 s in total AND
  room must be made inside the write scope (tests/race, tests/flow, tests/data, tests/architecture,
  scripts/race), without dropping a proof, a rate or a speed. Slowest suites in scope: tests/race/
  test_recorded_scripts.gd 5659 ms, test_race_simulation.gd 2271, test_race_progress.gd 2154,
  test_race_determinism.gd 1734, test_course_safe_options.gd 1107, test_route_progress.gd 1071,
  tests/flow/test_trick_landing.gd 1044, test_flow_speed.gd 1031, test_skilled_vs_safe.gd 992. Levers named
  by 03-slipstream (its COMMANDS.md 12.1): set-ups cost 1.42 s in total (`RaceSetup.problems()` runs
  `RaceCourse.problems()`, which builds every proxy, and `RaceSimulation.setup` builds them again: about
  0.3 s), `CleanFinishChecker.observe` 1.87 s, `copy_state_to` 2.45 s, hashing 2.42 s. Aim: at least 1.5 s
  cut before adding suites; record before/after per suite in COMMANDS.md. Long sweeps go behind `-- --long`.

## DO NOT READ AGAIN (they cost 60 % of session 1)
The handovers of 03-route-graph, 03-rail-grinding and 03-slipstream; docs/plans/PHASE_03.md; pack 01 and 03;
scripts/race/{race_course,route_graph,course_route,race_setup,race_simulation}.gd; scripts/movement/
{grind_rail,rail_transfer,route_connector,recovery_anchor,collision_proxy,launch_ramp,ground_profile}.gd;
scripts/flow/{skill_opportunity,skill_opportunity_set,launch_opportunity,launch_judge}.gd;
tests/race/{test_course_safe_options,recording_pilot,race_kit}.gd. The facts needed from them are below.

## SESSION 1 END STATE (returned partial on the supervisor's wrap-up at 75 % context)
- Written in session 1: this handover and evidence COMMANDS.md section 1 (the baseline run, as printed).
  **No file under scripts/, tests/, resources/ or docs/ exists or changed for this task yet.**
- Found after the checkpoint (already answers part of item 1 and 2 of the list below):
  - tests/architecture/test_layer_rules.gd line 18: `LAYERS` ALREADY holds `"track_generation": "S"`, so
    the folder is scanned as layer S (R1, R2, R5) as soon as it exists. Still to do there: the R12 ORDER.
    `Scan.order_findings(root, order)` of tests/architecture/architecture_scan.gd (line 330) judges only
    the folders of `order` ("core, movement, flow, race ... the phase plans place `upgrades`,
    `track_generation` and `ai` when they exist"): grep `order_findings\(` and the order constant in
    tests/architecture/test_layer_rules.gd and test_architecture_scan.gd, append `track_generation` after
    `race`, add the new scripts to `KNOWN_SIMULATION_SCRIPTS` (line 41) if that list is meant to grow, and
    add a fixture or a check that a script of scripts/race naming a class of scripts/track_generation is
    a finding. ARCH section 1.2 holds the same layer table (the suite compares both): check its row.
  - `SkillActionId.OPPORTUNITY_ID_BITS` is 32: the global ids `(position + 1) * 1000 + local` fit.

## STILL TO READ (small, essential; in this order)
1. tests/architecture/architecture_scan.gd and test_layer_rules.gd: where the layer list and order live, how
   a new layer S folder is added to the scan, what layer S may call (is `load()` / `ResourceLoader`
   allowed?). ARCH section 3 (rules R1 to R12) and the last TD entry (TD-059; next free **TD-060**), last
   KI (KI-076; next free **KI-077**), last ARCH section (4.28; next **4.29**), `IMPLEMENTED` list of
   tests/architecture/test_interface_document.gd (every new `class_name` needs an ARCH `gdscript` block
   equal to its public declarations, or must stay out of that list: check how the test decides).
2. resources/maps/greybox_course.tres (text format, `shape_keys`, `start_lanes`), resources/obstacles/*.tres
   (which shape has the tag `major`; tests/race/route_kit.gd adds a key "M" = standing major blocker: grep
   `"M"` there), KI-050 in docs/KNOWN_ISSUES.md (grep `KI-050 \|` with `-o` and `.{0,1500}`: "the safe
   placement after a major hit is not shown on a course"), `OPPORTUNITY_ID_BITS` in
   scripts/core/skill_action_id.gd (global ids up to 9999 must fit).
3. tests/data/test_course_data.gd (pattern of a data suite; `LAYOUT_PROPERTIES`), tests/flow/
   write_opportunities.gd (pattern of a tool that writes .tres data with `ResourceSaver`).

## DESIGN DECIDED IN SESSION 1 (implement this; record the decisions in TD-060)
### A. The marked drop of R04 (the hard point; decided after reading the launch and connector code)
Facts: (1) a perfect landing is paid only by `LaunchJudge` (scripts/flow, READ-ONLY here), which opens a
launch only on `MovementIntegrator.LAUNCHED` = a grounded racer runs over the lip of a `LaunchRamp`;
(2) KI-073 / `RaceCourse._skill_route_problems`: skill opportunities and launches lie on route 0 only, and
the span ramp start .. landing end must keep 1 m from every connector end; (3) a `DROP` connector makes the
racer airborne (height re-based) but opens no launch, so the landing of a drop connector cannot be a judged
perfect landing; (4) `LaunchOpportunity.lands_on` needs the landing on the route of the ramp.
**Decision: R04 holds the merge and the marked drop as two elements, both with existing rules, no change of
the simulation:** the main route (route 0) climbs in R04 by its elevation profile from 0 to the height E of
the elevated branch (E = 2.4 m), the elevated branch joins it level by a `MERGE` connector ("the merge"),
the standing major hazard (KI-050) stands on that terrace, then comes the marked drop: over the stretch
[a, b] the elevation of route 0 falls from E to 0 while a `LaunchRamp` in the three middle lanes rises by E
(`start_s` a, `lip_s` b, `lip_height_m` E, small `launch_speed_mps`, e.g. 1.0), so the deck is level in the
world and ends E above the surface: a drop with the trick window and the perfect landing of 01 on its
eligible landing surface beyond b (lanes of the ramp), and the landing penalty without the press. The two
outer lanes follow the slope: the baseline bypass. The `DROP` connector kind stays unused by this course
(it is proven on the fixture of 03-route-graph); say so in TD-060 and the guide, with the reasons (1)-(4).
Rejected: a drop connector whose arrival fakes `LAUNCHED` in `RaceSimulation.step` (a rule change of FLOW
outside docs/FLOW_SYSTEM.md, which is not in scope); a drop that arrives on a ramp (breaks the 1 m rule).
Air time of the drop with g = 33.33 m/s2 (jump apex 1.5 m, 0.6 s): (v + sqrt(v^2 + 2 g E)) / g = 0.41 s for
v = 1, E = 2.4: 7.4 m at 18 m/s; the landing surface must be longer (e.g. 16 m).

### B. Classes (scripts/track_generation, typed, no node / clock / unseeded random)
- `TrackSegmentDefinition` (Resource): `id: StringName` (&"S01" ...), `title`, `district: StringName`,
  `scene: PackedScene = null` (stays empty), `length_m` (of its main piece), `stage_range: Vector2i` (local:
  (0, number of gates inside)), `finish_gate: bool` (its last gate is the finish), `start_lanes:
  PackedInt32Array` (only a start segment), `allowed_next: Array[StringName]`, `difficulty: int`,
  `traversal_seconds` (= length / 12, checked), `max_supported_speed_mps = 18`, `collision_bounds: AABB`
  (authored, checked to hold every track), `entrance_transform`, `exit_transform: Transform3D`,
  `centerline_s`, `centerline_heading_deg` (presentation knots of the curve; the exit transform must equal
  their integral), validation metadata (`validation_version`, `validated_speeds_mps`,
  `validated_tick_rates`), and the content lists, all in LOCAL coordinates and LOCAL ids, reusing the
  existing Resource classes with `route_id` = index of the track: `tracks: Array[SegmentTrack]`,
  `connectors: Array[RouteConnector]` (from_route / to_route = track indices), `previews:
  Array[BranchPreview]`, `rails: Array[GrindRail]`, `rail_transfers: Array[RailTransfer]`, `anchors:
  Array[RecoveryAnchor]`, `opportunities: Array[SkillOpportunity]` (track 0 only, KI-073; `proxy_ids` hold
  local ids `(row + 1) * 10 + lane` of the track rows), `launches: Array[LaunchOpportunity]`. `problems()`
  names every defect; derived: `entrance_ports()`, `exit_ports()` (branch, lane count, lane offset, height).
- `SegmentTrack` (Resource): the piece of one route inside a segment: `branch: StringName` (&"main",
  &"elevated", &"shortcut"), `lane_count`, `lane_offset` (index of its lane 0 in the lane grid of the main
  route = the lane indices of entrance and exit), `length_m`, `enters: bool`, `leaves: bool` (false: it
  starts at a fork / ends at a merge of this segment), `elevation_s`, `elevation_m`, `row_s`, `row_cells`,
  `gate_s` (one local position per gate of the segment; empty if the track is not active there).
- `BranchPreview` (Resource): `connector: int` (index of the fork), `marker_s` (local, on the track the fork
  leaves), `min_reaction_seconds = 1.0` (PLAN VALUE for TD-060; reason: the plan floor is 0.5 s, a single
  prepared reaction; a fork is a choice between routes made while steering, so the floor is doubled; 18 m of
  track at the cap; tunable). Rule I4, checked by `problems()` with a named reason: `(commit - marker) / 18
  >= min_reaction_seconds + most lane changes needed x 0.16`, commit = fork point minus the way of one lane
  change at the cap.
- `SegmentRegistry` (RefCounted): `add(definition)` refuses a duplicate id; `problems()` refuses an unknown
  neighbour in `allowed_next` and reports the problems of every definition; `get_definition(id)`, `ids()`.
- `SegmentCourseLayout` (Resource; the fixed Phase 03 course is one: resources/maps/phase03_course.tres):
  `course_id`, `segment_ids`, `countdown_seconds`, `time_limit_seconds`, `lane_width_m`, `shape_keys`,
  `shapes`, `run_out_m`.
- `TrackAssembler` (RefCounted): `assemble(layout, registry) -> CourseAssembly`; `assemble_alone(id, ...)`
  wraps one template with a generated lead-in (a plain stretch with the start lanes and one plain fork per
  extra entering branch, rising to the port height) and a generated finish (one plain merge per branch still
  open, then the finish gate); a template with `start_lanes` gets no lead-in, one with `finish_gate` no
  finish. Neighbour check with named reasons: the exit ports of segment k equal the entrance ports of k + 1
  in branch (route), lane count, lane offset (indices) and height, and `allowed_next` holds the id.
  Global ids: `(position + 1) * 1000 + local id` for opportunities, tricks, landings, rails, transfers,
  transitions and reward groups (local ids 1 to 999); proxy ids stay `RaceCourse.proxy_id_on(route, row,
  lane)` (rule of the course; say so in the guide).
- `CourseAssembly` (RefCounted): `course: RaceCourse`, `problems`, `placements` (segment id, position, route
  and start s of each track, world entrance transform), `previews` in course coordinates, the centreline
  knots of route 0, `to_bytes()` (CanonicalWriter over every field in a fixed order) and `fingerprint()`
  (`SimHash.hash_bytes`). Determinism test: two assemblies give equal bytes; no pinned hash in a test
  (tasks 6 and 7 tune the data); the hash goes into SEGMENTS.md.

### C. The course (main about 680 m = 56.7 s at 12 m/s; S01 60, U05 90, U06 80, R02 90, R03 90, R04 100,
F01 100, F02 70; finish gate inside F02, run-out behind it)
- S01 Station: 5 lanes, start grid, warm-up rows. U05 Railway: curve knots (S-curve, same heading at the
  exit), three dodge opportunities in a row for a Powerstep chain beside one lane that stays free; gate 0.
- U06 Railway: preview marker, technical `FORK` of main lanes [2,3,4] to branch &"elevated" (3 lanes,
  `lane_offset` 2), transition id, the branch rises 0 -> 2.4 m after the fork.
- R02 Rooftop: elevated: one rail with its entry volume and free lanes beside it; main: ordinary rows.
- R03 Rooftop: elevated: two rails in adjacent lanes and the one transfer; gate 1 on both routes.
  (The course then has three rails and one transfer; the data test asks for the two rails and the transfer
  of R03 and the rail entry of R02.)
- R04 Rooftop: section A above (main climbs, `MERGE`, standing major hazard, marked drop, landing surface).
- F01 Finale: plain `FORK` of main lanes [0,1] to &"shortcut" (2 lanes, shorter than the main stretch
  between its ends, denser rows), `MERGE` back; gate 2 on both routes; anchors on both.
- F02 Finale: a last slide and dodge opportunity (final boost), the finish gate.
- Anchors on every route; first proxy of a branch at least 18 m behind its fork; rows at least
  `2 x 0.16 x 18 + racer length` apart; 1 m clearance of everything from connector ends
  (`RouteGraph.CONNECTOR_CLEARANCE_M`); anchors 1 m clear of proxies; every gap has an anchor behind it.

### D. Tests (tests/track_generation/, found by tests/run_all.gd one folder deep; keep them tiny)
`test_segment_registry.gd` (eight files, ids, districts, roles; duplicate id; unknown neighbour),
`test_course_assembly.gd` (equal bytes on a repeat, id formula, `course.problems()` empty for the course and
each template alone, a set-up at 60 and 120 ticks/s works, neighbour mismatch refused per reason),
`test_segment_safe_options.gd` (every proxy of every route of each template alone and of the course, 12 and
18 m/s, 60 and 120 ticks/s: per route a one-route view course with the lanes and rows of that route, a
`MovementParams` of a `MovementConfig` copy with that `lane_count`, `MovementIntegrator.new(params)`,
`HazardField.new(view.build_proxies(), simulation)`, the pilot tests/race/recording_pilot.gd
(`Pilot.new(view, params, seed)`, `restart`, `decide(state)`), a `GroundProfile` with the ramps for route 0,
runs as `run_past` of tests/race/test_course_safe_options.gd: start 1 s before the proxy in its lane, no
HIT_MINOR / HIT_MAJOR / FELL until 3 m beyond), `test_phase03_course.gd` (every element of the description).
Architecture: add scripts/track_generation to the scan. Negative fixtures are built in the test from a
duplicated definition.

## Facts of the code (so the files above need no second reading)
- `RaceCourse` exports: course_id, lane_count 5, lane_width_m 2.2, route_length_m, finish_s, checkpoints,
  start_lanes, countdown_seconds, time_limit_seconds, shape_keys, shapes, row_s, row_cells, anchors,
  opportunity_set (`SkillOpportunitySet`: course_id, opportunities, launches), routes (`CourseRoute`:
  length_m, lane_count 2..5, gate_stages, gate_s, elevation_s, elevation_m, row_s, row_cells; `create(...)`),
  connectors, elevation_s, elevation_m (route 0), rails, rail_transfers. Proxy ids: route 0 `(row + 1) * 10 +
  lane`; branch `route * 100000 +` that. `problems()` checks everything (rows in order, gates 1 m apart,
  anchors, gaps with an anchor behind and no proxy between, opportunity set, launches, rails) and
  `RaceSetup.problems()` adds the tick rules; a proxy must end before `finish_s`.
- `RouteConnector.create(kind, from_route, from_s, to_route, to_s, from_lanes, to_lanes)`; FORK: `to_s` 0,
  to_route listed after from_route; MERGE / DROP: `from_s` == length of the branch, all its lanes,
  consecutive lanes to consecutive lanes; `technical`, `transition_id`, `transition_group_id`,
  `transition_window_seconds` 0.3. One fork in and one merge or drop out per branch. Fork and merge join
  equal elevations. A branch needs a position for every gate whose progress lies between its ends, and an
  anchor. A connector must not lead into another stage.
- `GrindRail.create(id, group, route, lane, start_s, end_s, entry_s, level_height)` (entry volume = entry_s
  +- 2 m inside the rail; rail 0.8 m high is entered by a jump); `RailTransfer.create(id, group, from, to,
  at_s)` (window 0.3 s x cap 18 = 5.4 m on both rails; adjacent lanes; a lane change from the window end
  must end on both rails); rails end before the finish, keep 1 m from connector ends, no solid proxy in
  their clearance; ids are one name space with opportunity ids; groups are not launch groups.
- `SkillOpportunity`: id, action (DODGE / SLIDE), route_id (0), approach_s, clearance_s, lanes,
  target_lanes (dodge), surfaces [&"ground"], proxy_ids, group_id. `LaunchOpportunity`: ramp (`LaunchRamp`:
  id, route_id, lanes, start_s, lip_s, lip_height_m, launch_speed_mps), landing_id, landing_lanes,
  landing_start_s (>= lip), landing_end_s, trick_offset_seconds 0.05, group_id; no proxy on the ramp or the
  landing surface, no anchor on the ramp. The greybox opportunities were written by
  tests/flow/opportunity_author.gd / write_opportunities.gd (derive approach and clearance the same way).
- Safe-option run of the existing suite: `state.reset_to_lane(lane, params.lane_center(lane))`, `state.s`,
  `state.forward_speed = params.base_speed`, `integrator.step_on_course(state, InputFrame.create(tick,
  pilot.decide(state), 0), 1.0, tick, field, course.anchors, report, ground)`; `Kit.load_movement(speed)`,
  `Kit.load_simulation(rate)`, `Kit.RATES` (60, 120).
- Hygiene: tabs, at most 100 columns (a tab counts 4), typed GDScript, snake_case files; `tools/dev/import`
  after adding a `class_name`. Filtered run: `tools/dev/run_tests -- --filter=<path part>` (about 8 s, 0.5k
  tokens); a whole run prints about 15k tokens: use it rarely. Documents read by tests:
  docs/ARCHITECTURE.md, docs/TECHNICAL_PLAN.md, docs/FLOW_SYSTEM.md.

## EXACT NEXT ACTION
1. Read the three items of "STILL TO READ" (nothing else).
2. Write scripts/track_generation/ (section B), `tools/dev/import`, then the eight templates and the layout
   (a writer tool under tests/track_generation/ that saves the .tres files with `ResourceSaver` from one
   GDScript table is the pattern of the repository), then the suites of section D with filtered runs.
3. Make room in the default run (section "TIME"), then one whole run; record `run_msec`.
4. Documents: docs/TRACK_SEGMENT_GUIDE.md (each template, the data fields, the id scheme, the authoring
   rules), TD-060 (layer order core, movement, flow, race, track_generation; `min_reaction_seconds`; section
   A; ids), ARCH (sections 3, 4.29, 5), KNOWN_ISSUES (KI-050 changed; new KI for what stays open),
   DEVELOPMENT_STATUS (row in "Phase 03 task log"), evidence COMMANDS.md and SEGMENTS.md.
5. Final `tools/dev/import` and `tools/dev/run_tests` (failed=0, `run_msec` under 60000).
