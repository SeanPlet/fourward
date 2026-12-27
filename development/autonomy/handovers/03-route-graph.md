# Handover: 03-route-graph (session 1)

## Goal
Route graph in the deterministic simulation (docs/plans/PHASE_03.md 4.5; rows C1, C2, C4, C5, C7 of 4.2):
routes (main 0 + branches, own length, lanes 2..5, elevation), connectors fork/merge/drop, gates on every
active route, shared mapped progress, recovery on branches, course validation with named reasons, snapshot
version 6. Greybox and stress corridor stay single-route and bit-identical.

## State
- Reading done (plan, 01, 03, ARCH 3/4.16/5, TD-005, race_course, race_simulation, movement_integrator,
  motion_state, race_progress_tracker, racer_state, hazard_field, ground_profile, movement_params, tests
  test_motion_state_bytes, test_free_run, test_interface_document). NO CODE CHANGED YET.
- run_msec before: not yet measured (run tools/dev/run_tests first and record it).

## Design decided (implement exactly this)
- MotionState byte layout UNCHANGED (acceptance: free-run/hazard-run pins unchanged). New state only in
  RacerState: `mapped_progress: float` (metres of main route, P) after `stage_progress`; SNAPSHOT_VERSION 6;
  restore refuses route_id not a route of the course.
- New classes: `RouteConnector` (scripts/movement, Resource: kind FORK/MERGE/DROP, from_route, from_s,
  to_route, to_s, from_lanes, to_lanes), `RouteNetwork` (scripts/movement, RefCounted: lane counts per route,
  connectors by source route, lane offset, lateral shift, drop height), `CourseRoute` (scripts/race, Resource:
  route_id = index+1, length_m, lane_count, gate_stages, gate_s, elevation_s, elevation_m, row_s, row_cells),
  `RouteGraph` (scripts/race: topology, stages, P knots, problems()).
- RaceCourse additive fields: routes, connectors, elevation_s/elevation_m (route 0). Empty = old behaviour.
- Fork targets s=0 of its branch; merge/drop leave from the branch end (from_s == length). Each branch: one
  entry (fork), one exit (merge/drop). Lane maps: consecutive lanes to consecutive lanes (uniform shift);
  merge/drop map all lanes of the branch.
- Route choice at a fork: `lane_to` after the lateral move of the tick; connector applies only if
  height >= -LANDING_TOLERANCE and not RECOVERING. s' = to_s + (s - from_s); lateral += shift; lanes += offset;
  queued shifts truncated at the route edge. Drop: height += dh (>0); grounded/sliding -> _leave_ground.
- Integrator: per-route lane count (`lanes`) in all lane geometry; network via `_init(params, network=null)`;
  connector applied between (D) sweep (on start route) and (E). StepReport.connector_index.
- P: route 0 identity; branch piecewise linear knots (0,P_entry),(gates, P_k),(L,P_exit); exact at knots.
- Tracker: `advance(racer, s0, tick, connector = -1)`; path pieces across a connector; per-route gates;
  stage_progress from P (route 0 bit-identical fast path).
- Anchors: fall stays route-local (own route, s <= ground_lost_s); stage filter: anchor.s <= gate of stage on
  its route, else P(anchor) <= P_k.
- Validation reasons (named): connector into another stage (stage by gate counts), gate missing on an active
  route (active: P_entry < P_k < P_exit), overlapping connectors (connector ends on a route < 1 m apart),
  lane map out of range, anchor beyond a gate (to define precisely; see open problems), elevation step without
  a connector (equal-s knots with different heights; fork/merge with unequal elevations), plus clearance:
  no proxy/ramp within 1 m of a connector end, gates >= 1 m from connector ends.
- centerline_transform: route 0 unchanged; branch = straight parallel placeholder offset by entry shift,
  y = elevation (task 8 adds curves).

## Decisions resolved in session 1
- "anchor beyond a gate" (named reason) := an anchor whose mapped progress lies at or beyond the finish
  gate (generalises the route-0 rule "anchor must lie between the start and the finish gate" to every
  route; no stage could use it). Run-time filter already keeps every respawn at or behind the stage gate.
- Branch-route proxies: CourseRoute rows use the course shape keys; ids route*100000 + (row+1)*10 + lane
  (route 0 ids unchanged).
- Proxies/ramps within 1 m of a connector end (either route, any lane) are refused (sweep of a
  route-change tick runs on the start route; this makes that exact).

## Open problems
- SkillActionValidator uses s0/lateral0 of the tick; check it is safe in a route-change tick (opportunities
  stay on route 0 in this task; add a known issue if not handled).
- Every race hash pin changes with version 6 (26 files name state_hash/SNAPSHOT_VERSION): follow
  docs/TESTING_GUIDE.md section 9.3 (old, new, reason) and keep finish ticks/fractions unchanged.
- Default run has ~7.9 s headroom (52095 ms): new suites must stay small (few short fixture races).

## Progress log
- Session 1: baseline recorded (evidence COMMANDS.md section 1: run_msec 52095, 872 tests, failed 0).
- Session 1: added scripts/movement/route_connector.gd (enum Kind FORK/MERGE/DROP, create(),
  lane_map_problems(from_lane_count, to_lane_count) with "out of range", "consecutive", "every lane" reasons),
  scripts/movement/route_network.gd (`_init(lane_counts, lane_width, connectors, drop_heights)`, static
  lane_center(lane, lanes, width), route_count, lane_count, connector_count, crossed(route, s0, s1, lane)
  with s0 < point <= s1 and lane in range, kind_at/to_route_at/from_s_at/to_s_at/lane_offset_at/
  lateral_shift_at/drop_height_at) and tests/movement/test_route_network.gd (4 tests, pass, 28 ms).
  Imported (classes registered). Full run before the line-wrap fix: 876 tests, 1 failure = hygiene
  100-column rule on two new lines; wrapped; hygiene filter now passes. Full run not repeated.
  Not yet done for these classes: ARCH section 4 blocks and the IMPLEMENTED list of
  tests/architecture/test_interface_document.gd (add both when documenting).
- Filtered runs: `tools/dev/run_tests -- --filter=<text>` (text matches the suite path).

## Next action (in this order, small checkpointed steps)
1. Integrator: `_init(params, network: RouteNetwork = null)`; per-route `lanes` in every lane function
   (`_press_lane`, `_move_lateral`, `_stumble` turn-back only to a lane of the route, `_free_lane`, `_fall`,
   `_crash`, landing `ramp_under`, `_follow_ramp`); connector between (D) and (E); StepReport.connector_index.
   Run tests: free-run/hazard-run pins must stay unchanged.
2. scripts/race/course_route.gd, RaceCourse fields (routes, connectors, elevation_s/m) + lane_center_on,
   build_route_network, centerline_transform for branches; scripts/race/route_graph.gd with problems().
3. Tracker (per-route gates, P, path pieces), RacerState.mapped_progress, SNAPSHOT_VERSION 6, restore route
   check, RaceSimulation wiring and stage anchors; re-pin race hashes (TESTING_GUIDE 9.3).
4. Fixture suites tests/race/test_route_*.gd at 60/120 Hz and 12/18 m/s; negative fixtures; C7 test; write
   evidence progress_continuity.txt.
5. Docs: ARCH 4 blocks (+ IMPLEMENTED list in tests/architecture/test_interface_document.gd) and 5 rows,
   TD-057, KNOWN_ISSUES, DEVELOPMENT_STATUS Phase 03 task log row, TESTING_GUIDE 9.3 re-pin list.
