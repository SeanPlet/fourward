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
- Session 2: integrator done: `_init(params, network = null)`, member `_lanes` (route lanes, set at
  tick start and at a route change), helpers `_is_lane/_lane_center/_nearest_lane` (same arithmetic as
  MovementParams), connector block after (D) (`crossed(route, start_s, s, lane_to)`, height >=
  -LANDING_TOLERANCE, not RECOVERING) -> `_take_connector` (ROUTE_CHANGED = 1 << 13; queued shifts
  truncated; drop: height += dh, `_leave_ground` if not airborne); no ground beyond `network.end_s(route)`
  (end of a branch = point of its merge/drop); `_stumble` turns back only to a lane of the route.
  StepReport.connector_index + mapped_start_s (start_s re-based to the new route). RouteNetwork.end_s.
  `tools/dev/run_tests -- --filter=movement`: 183 tests, only failure the StepReport field list test
  (fixed in tests/movement/test_collision_proxy.gd); free-run and hazard-run pins PASS unchanged.
- Session 2 (written, NOT yet imported/tested): scripts/race/course_route.gd (CourseRoute: length_m,
  lane_count, gate_stages, gate_s, elevation_s/m, row_s/cells, create(), static profile_at()),
  scripts/race/route_graph.gd (RouteGraph: problems() with the named phrases "elevation step without a
  connector", "lane map is out of range" (via RouteConnector), "overlapping connectors", "gate missing
  on an active route", "leads into another stage"; topology one fork in/one merge-or-drop out, parent
  listed before; stage_at/entry_stage/gates_of (INF = no gate)/mapped_progress (route 0 identity,
  branch knots)/anchor_usable/build_network/clearance_problems/connector_ends; CONNECTOR_CLEARANCE_M 1).
  RaceCourse: fields routes, connectors, elevation_s/m; route_count, has_route_graph, lane_count_on,
  lane_center_on, proxy_id_on (ROUTE_ID_STEP 100000), build_route_network (null when no routes),
  build_proxies via _place_rows, centerline_transform (route 0 + elevation; branch placeholder line),
  problems(): graph + branch rows + branch proxy bounds + clearance; anchors route-aware ("anchor
  beyond a gate" phrase for branch anchor with P >= finish_s; "route %d has no recovery anchor");
  _skill_route_problems (opportunities/launches on route 0, clear of connector ends).
  RacerState.mapped_progress (after stage_progress, bytes/copy/read). Tracker: _init(course, graph=null),
  get_graph, mapped_progress, advance uses gates of the racer's route + P.
- Session 2: RaceSimulation DONE (SNAPSHOT_VERSION 6, `_route_count`, graph/network/tracker wiring,
  branch stage anchors by graph.anchor_usable, tracker s0 = _report.mapped_start_s on ROUTE_CHANGED,
  restore refuses route_id outside the course). Imported OK. Race + flow suites: only hash pins and
  test_flow_state sizes failed; finish ticks/fractions UNCHANGED. RE-PINNED (old/new in evidence
  repin_first_run.txt): test_recorded_scripts (28), test_race_determinism (4), test_scripted_race_runs
  (2), test_skilled_vs_safe (8, confirmed by a separate run of the comparison tool: evidence
  skill_comparison.jsonl, exit 0, same finishes), test_recovery_with_flow (2), test_flow_state (sizes
  395/456/1665, version 6, refusal test now versions 1..5 incl. layout 5 = without mapped_progress).
  These re-pins are NOT yet confirmed by a green run (step 3 of TESTING_GUIDE 9.3 = the next run).
- Remaining known failure: tests/architecture/test_interface_document.gd: ARCH section 4 blocks of
  RacerState (+mapped_progress), RaceSimulation (SNAPSHOT_VERSION 6), MovementIntegrator (_init with
  network, ROUTE_CHANGED, get_network), StepReport (connector_index, mapped_start_s), RaceCourse
  (ROUTE_ID_STEP, routes, connectors, elevation_s/m, route_count, has_route_graph, lane_count_on,
  lane_center_on, proxy_id_on, build_route_network, centerline_transform(route_id...)),
  RaceProgressTracker (_init(course, graph = null), get_graph, mapped_progress). ARCH headings: 4.12
  movement l.1323, 4.14 collision l.1701, 4.16 race l.2031, 4.25 l.3566, section 5 at l.3745. Add new
  section 4.26 "Routes of task 03-route-graph" with blocks RouteConnector, RouteNetwork, CourseRoute,
  RouteGraph ("Implemented by task `03-route-graph`") and append the 4 names to IMPLEMENTED in
  tests/architecture/test_interface_document.gd.
- Session 2 END STATE: ARCH blocks DONE (refined blocks in 4.4/4.6/4.12/4.14/4.16 + new section 4.26
  "Routes" with RouteConnector/RouteNetwork/CourseRoute/RouteGraph; IMPLEMENTED list extended);
  tests/architecture all pass. Full run (session 2, after re-pins + ARCH): run_msec=53242, tests=876,
  failed=1 = tests/data/test_course_data.gd (greybox .tres must write every export) -> FIXED: added
  `routes = []`, `connectors = []`, `elevation_s/m = PackedFloat64Array()` to
  resources/maps/greybox_course.tres and the 4 names to LAYOUT_PROPERTIES; that suite now passes.
  Full run NOT repeated after that fix (expected 876/0). Re-pins confirmed green in that full run.
- NEXT (in order): (1) done; (2) full tools/dev/run_tests to confirm 0 failures, record run_msec; (3) fixture
  suites tests/race/test_route_*.gd (fork by lane, merge, drop + landing, lane edges, hit/fall/each
  recovery on a branch, C1/C2/C4/C5, C7 continuity + same-tick merge ranking, negative fixtures for the
  6 named reasons, snapshot/restore/replay on branches) at 60/120 Hz and 12/18 m/s; evidence
  progress_continuity.txt; (4) docs: ARCH 5 rows, TD-057 in TECHNICAL_PLAN, KNOWN_ISSUES, DEV_STATUS
  Phase 03 task log row, TESTING_GUIDE 9.3 note; COMMANDS.md with run_msec after.

## Session 3 log
- Full run at session start (code of session 2 unchanged): `tools/dev/run_tests` exit 0, 876 tests,
  failed=0, run_msec=57960 (machine noise: 53242 in session 2; budget 60 s, new suites must stay ~1.5 s).
- Fixture design (tests/race/route_kit.gd, used by the four suites tests/race/test_route_*.gd and the
  tool tests/race/route_progress_report.gd): main 5 lanes, length 300, finish 280, checkpoints 100/200,
  gap "..G.." at 130 + anchor (0,120,2). Route 1: 2 lanes, fork main 40 lanes [3,4]->[0,1], length 75,
  merge main 110, gate 0 at 62, rows L. @15, .M @30 (M = standing major blocker), G. @45, anchor
  (1,36,0). Route 2: 3 lanes, fork main 150 lanes [0,1,2], length 70, elevation 0 -> 3 m at 30, drop
  to main 225, gate 1 at 48, anchor (2,10,1). Route 3: 2 lanes, fork main 250 lanes [0,1], length 45,
  merge main 295 (beyond the finish), finish gate at 30, anchor (3,5,0).
- Suites planned: test_route_connectors (fork by lane, merge map, drop+landing, lane edges, hit/fall/
  recoveries on a branch), test_route_progress (P static, tour trace with independent stage observer,
  C1/C2/C4/C5/C7, same-tick merge ranking), test_route_validation (6 named negatives), test_route_snapshots.
- CHECKPOINT (session 3, supervisor checkpoint): the fixture was COMPRESSED after the note above; the
  values that count are the tables of tests/race/route_kit.gd (WRITTEN): main 190 m, checkpoints 64/124,
  finish 176, main gap lane 2 @84 + anchor (0,76,2), extra main anchor (0,30,0) (index 5), main
  elevation 0 -> 0.5 m from 100 to 110. Route 1: 2 lanes, 50 m, fork main 24 lanes [3,4], merge main
  70, gate 0 @42, rows "L." @8, ".M" @20 (M = standing major blocker, key added by the kit), "G." @34,
  anchor (1,27,0). Route 2: 3 lanes, 44 m, fork main 96 lanes [0,1,2], elevation 0 -> 3 m at 20, DROP
  2.5 m to main 144, gate 1 @26, gap "G.." @38, anchors (2,6,1) and (2,32,0). Route 3: 2 lanes, 28 m,
  fork main 160 lanes [0,1], merge main 186 (beyond the finish), finish gate @18, level 0.5 m, anchor
  (3,4,0). Kit API: build, make_setup, make_race (countdown + 1 tick done), place, lane_center, gate_on,
  reference_stage/progress/slope/share, connector_between, expected_ranking, step_pressed, racer_of.
- DONE + GREEN: tests/race/test_route_validation.gd (10 tests, 96 ms; `tools/dev/run_tests --
  --filter=test_route_validation` exit 0 BEFORE the extra anchor (0,30,0) was added to the kit; the
  anchor indices in that suite were then moved from 5 to 6: re-run it).
- NOT YET WRITTEN: tests/race/test_route_connectors.gd, tests/race/route_tour.gd (one race of four
  racers over every route, judged per tick against the kit tables: stage observer, progress
  monotonic/continuous, C2, C4, ranking), tests/race/test_route_progress.gd, tests/race/
  test_route_snapshots.gd, tests/race/route_progress_report.gd (tool that writes evidence
  progress_continuity.txt via --out=), then docs (ARCH 5 rows, TD-057, KNOWN_ISSUES, DEVELOPMENT_STATUS
  Phase 03 task log row, TESTING_GUIDE 9.3 re-pin paragraph + route suites), COMMANDS.md section 4
  with run_msec after, bite runs (TESTING_GUIDE 9.2 rule 6, marked MUTATION, reverted).
- CHECKPOINT 2 (session 3, context 70%): tests/race/test_route_connectors.gd WRITTEN (9 tests: fork by
  lane x 3 forks x 5 lanes, lane change at a fork, merge lane map (connectors 1 and 5), drop height
  2.5 m + landing after the ticks of g t^2 / 2, airborne at the drop, lane edges on all four routes,
  queued change dropped at a fork, minor/major/fall + recoveries on route 1, racer beyond the end of
  a branch). Run `tools/dev/run_tests -- --filter=test_route_` (exit 1): 23 tests, 1 failed = my own
  check in cross_fork (compared world y too; route 2 rises after its fork) -> FIXED to compare x/z
  only, NOT RE-RUN YET. All other 8 connector tests and the 10 validation tests passed (connectors
  374 ms, validation 60 ms). No simulation defect found so far.
- EXACT NEXT ACTION: (a) `tools/dev/run_tests -- --filter=test_route_` must give failed=0;
  (b) write tests/race/route_tour.gd + tests/race/test_route_progress.gd (static P monotonic and
  shared at forks/merges/gates; tour judged per tick; C1 placed cases: gate of own stage on a branch
  passes, a later gate / the gate of another route / the finish position of route 3 on route 0 change
  nothing; C4: stage-1 racer written at 33 m of route 2 falls at the gap 38 -> anchor 6 m, not 32 m;
  C5: finish on route 3 with tick and fraction, a stage-1 racer does not finish there; C7: two racers
  at merge 1 in one tick, three cases, ranking = Routes.expected_ranking before and after);
  (c) tests/race/test_route_snapshots.gd (placed racers on branches, snapshot at 3 ticks, restore into
  a new race, replay, equal hashes per tick; version 6; route_id 4 refused; greybox refuses route 1);
  (d) tool tests/race/route_progress_report.gd --out=development/autonomy/evidence/03-route-graph/
  progress_continuity.txt; (e) full run, run_msec; (f) docs + COMMANDS.md section 4; (g) bite runs.
- SESSION 3 END STATE (returned partial on the supervisor's wrap-up message, context 76%):
  WRITTEN AND GREEN: tests/race/route_kit.gd, tests/race/route_tour.gd,
  tests/race/test_route_validation.gd (10), tests/race/test_route_connectors.gd (9),
  tests/race/test_route_progress.gd (8). Last runs: `tools/dev/import` exit 0;
  `tools/dev/run_tests -- --filter=test_route_` exit 0, 31 tests (with test_route_network), failed=0,
  suite times 385 / 1085 / 61 ms; `tools/dev/run_tests -- --filter=tests/hygiene/` exit 0 (7 tests).
  NO scripts/ file was changed in session 3: no simulation defect was found by the new suites.
  FULL DEFAULT RUN NOT REPEATED after the new suites (last full run = session start, 876 tests,
  failed=0, run_msec=57960). Evidence: COMMANDS.md section 4.
- TIME (do this first in session 4): the new suites add ~1.5 s; the default run must stay under 60 s
  and was 57960 ms before them (52095 baseline; noise of several seconds between runs). Cut
  test_route_progress.gd (1085 ms, of which the four tours are about 0.8 s): in route_tour.gd keep the
  progress of each slot from the tick before instead of computing `reference_progress` twice per racer
  and tick; in route_kit.expected_ranking compute the four shares once per call (now two per
  comparison); replace `str(ranking)` + dictionary per tick by a count of ranking changes. In
  test_route_connectors.gd end the recovery test at the second "recovered fall" instead of at the merge
  (then the last three checks become: both on route 1, stage 0). Both tick rates and both speeds stay
  in the default run (TESTING_GUIDE section 5 rule 5): never drop a rate to save time. A test may go
  to LONG_TESTS only where a default test still shows its statement, said in its comment.
- REMAINING (in order): (1) time cuts above, then `tools/dev/run_tests` full, record run_msec;
  (2) tests/race/test_route_snapshots.gd: four racers placed on branches (slot 0 route 1 lane 0 at
  30.5 m before the gap; slot 1 route 2 lane 1 six steps before its end; slot 2 main lane 0 ten steps
  before the fork at 160 m, LANE_RIGHT in tick 2; slot 3 route 1 lane 1 fourteen steps before its end,
  JUMP in tick 12), hashes per tick over 0.75 s, snapshots at ticks 0, 8, 16 restored into a NEW race
  and replayed with the same inputs to equal hashes; snapshot bytes start with version 6
  (`CanonicalReader.new(bytes).read_s32()`), round trip equal bytes; refused: the same state written
  with version 5, route_id 4 and -1 on the fixture, route_id 1 on the greybox course; state hash
  unchanged after a refusal. (tests/flow/test_flow_state.gd already refuses layouts 1 to 5.)
  (3) tool tests/race/route_progress_report.gd (extends SceneTree, pattern of
  tests/race/finish_runs.gd: UserArgsScript, `--out=<file>` required, exit 0/1/2): runs
  `Tour.new(rate, speed).run()` for the 4 combinations and prints/writes one line per row of
  `tour.changes` and `tour.falls`, one summary line per run (ticks, changes, falls, counts of the five
  violation lists, rankings) and a last summary line; run it with
  `tools/dev/godot --headless -s res://tests/race/route_progress_report.gd --
  --out=development/autonomy/evidence/03-route-graph/progress_continuity.txt` (expected evidence).
  (4) bite runs (TESTING_GUIDE 9.2 rule 6; mark each temporary change MUTATION, revert, grep MUTATION
  must find nothing): e.g. drop height not added in `_take_connector`; route filter of `_fall`
  removed; `RouteNetwork.crossed` ignoring the lane range; tracker using the gates of route 0 on a
  branch; the overlap check of RouteGraph removed. Record both runs in COMMANDS.md.
  (5) docs: ARCH section 5 rows; TD-057 in docs/TECHNICAL_PLAN.md (decisions: route model, route
  choice by `lane_to` at the fork, connector applied after the sweep, 1 m clearance (assumes a tick
  moves less than 1 m), mapped progress knots, anchor rule "beyond a gate" = progress at or beyond the
  finish gate, every branch needs an anchor, proxies ids route*100000, opportunities stay on route 0,
  MotionState bytes unchanged, snapshot version 6); docs/KNOWN_ISSUES.md (skill opportunities and
  launches only on route 0; branch world shape is a straight placeholder until 03-route-visuals-camera;
  SkillActionValidator in a route-change tick: check or record); docs/DEVELOPMENT_STATUS.md Phase 03
  task log row; docs/TESTING_GUIDE.md: section 9.3 paragraph "The re-pin of task 03-route-graph" (old
  and new values are in evidence repin_first_run.txt; reason: `mapped_progress` in RacerState, snapshot
  version 5 -> 6; finish ticks and fractions and the MotionState pins unchanged) and the tests/race row
  of 9.1 (4 new suites, kit, tour, tool); (6) COMMANDS.md section 5 with run_msec after.
- Facts measured in session 3 (useful for the docs): the race of four shows 11 route changes
  (connector 0 once, 1 once, 2/3/4 three times each), 2 falls (route 1 -> anchor 27 m, route 2 ->
  anchor 32 m), 1 hit, 4 different rankings, at each of the 4 rate/speed combinations; a fall from the
  2.5 m drop lands after ceil(sqrt(2 * 2.5 / g) / dt) ticks on the parabola g t^2 / 2.
- Tour plan (route_tour.gd): slots 0..3 start in lanes 2,1,3,0. Slot 0: RIGHT when route 0, lane_to 2,
  s >= 71 (stays on main). Slot 1: no input (route 2, drop, route 3). Slot 2: route 1 (minor hit, fall),
  LEFT when route 0, lane_to 3, s >= 87.5, then LEFT when route 0, lane_to 2, s >= 153 (routes 2 and
  3). Slot 3: falls into the gap of route 2, JUMP when grounded on route 2 at s >= 42.5 (in the air at
  the drop). 11 route changes per race expected.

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
