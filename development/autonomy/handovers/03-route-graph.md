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

## Session 4 log (the list "Next action" of session 1 that stood here is done and was removed)
- Verified at the start, tree of session 3 unchanged: `tools/dev/import` exit 0; `tools/dev/run_tests --
  --filter=test_route_` exit 0 (31 tests, failed=0; suites 373 / 1073 / 65 / 20 ms); **`tools/dev/run_tests`
  exit 0: `TESTS_SUMMARY suites=123 tests=903 failed=0`, `TESTS_DURATION run_msec=55706`,
  `TESTS_HELD files=73 changed=0`, `TESTS_LONG held_back=17`** (the first full run with the three route
  suites; not yet written into COMMANDS.md: add it as section 5.1).
- CHANGED IN SESSION 4, **NOT YET IMPORTED OR TESTED** (run `tools/dev/import`, then
  `tools/dev/run_tests -- --filter=test_route_`, then `--filter=tests/hygiene/`, then the full run):
  1. tests/race/route_tour.gd: `_progress` (progress of each slot kept from the tick before), rankings
     counted when the ranking changes (`_ranking`, `_ranking_ticks`, `_count_ranking()`); `rankings` keeps its
     meaning (text of a ranking -> ticks).
  2. tests/race/route_kit.gd: `expected_ranking` computes the share of each racer once
     (`_ranks_before(first, first_share, second, second_share)`).
  3. scripts/race/race_simulation.gd `step`: directly after `step_on_course`, in a tick with
     `ROUTE_CHANGED`: `s0 = _report.mapped_start_s` and `lateral0 += network.lateral_shift_at(
     _report.connector_index)`; the tracker call is `advance(racer, s0, tick)` again. REASON (a defect found
     by reading, session 4): the validator and the launch judge got `s0` of the OLD route in a merge/drop
     tick while `motion.route_id` was already 0, so a SLIDE pressed in the merge tick of route 1 (s0 about
     49.9 on the scale of route 1) matched an opportunity of route 0 that lies around 50 m and was paid
     (IN_WINDOW, cleared at once because the racer is at 70 m).
  4. scripts/flow/skill_action_validator.gd `_resolve`: `elif rear >= opportunity.clearance_s or
     motion.route_id != opportunity.route_id:` (an open attempt of a racer that left the route of the
     opportunity through a connector counts as cleared: every connector end lies at least 1 m beyond the
     clearance boundary or before the approach; before, such an attempt, only possible with E held while
     the lane change still runs at the fork, stayed open on the branch and was judged against branch
     positions).
  5. scripts/race/race_setup.gd `problems()`: for a course with branches,
     `speed_cap_mps * tick_seconds + racer_length_m / 2` must be at most
     `RouteGraph.CONNECTOR_CLEARANCE_M`, else the reason "a tick at the speed cap moves a racer %s m with
     half its length, more than the %s m that a course with branches keeps clear at its connectors"
     (18 m/s: refused below 26 ticks/s, e.g. at 20; 30, 60 and 120 pass). This makes the 1 m clearance
     assumption of TD-057 a checked rule.
- TESTS STILL TO WRITE for 3 to 5 (new suite tests/race/test_route_skills.gd, plus one test in
  test_route_validation.gd):
  a. merge tick: fixture course + a main row at 51.0 m with an overhead sign "O" in lane 3 + a
     hand-made `SkillOpportunitySet` (course_id = Routes.COURSE_ID) with one SLIDE opportunity (route 0,
     approach_s 45.0, clearance_s 52.5, lanes [3], proxy_ids [course.proxy_id(0, 3)], group id 1): a racer
     half a step before the end of route 1 presses SLIDE in the merge tick -> no attempt in
     `racer.skills`, meter 0, no `perfect_action` event; control: a racer on route 0 lane 3 at the same
     number of metres presses SLIDE -> 15 FLOW when it clears the sign. (Rows of the main route must stay in
     order: 51 then 84; keep proxies 1 m clear of connector ends and of the anchors.)
  b. open attempt across a fork (item 4): natural run with a slow lane change
     (`race_setup.movement.lane_change_seconds = 0.8`), a full blocker "B" in main lane 2 at about 20.5 m,
     a DODGE opportunity (approach about 8, clearance 22.5, lanes [2], target_lanes [1, 3]), E held in
     every tick (`InputFrame.held`; look at tests/flow/test_powerstep_rules.gd for how E is held), LANE_RIGHT
     pressed at the last safe tick (found by trying start ticks: the last one without a hit): the dodge
     record and the Powerstep record must come in the tick in which the lane change completes, with the
     racer on route 1; without item 4 they do not. If this costs too much context, keep item 4, test it by
     a state written through restore, or say so in KNOWN_ISSUES.
  c. test_route_validation.gd: a set-up of the fixture at 20 ticks/s is refused with the reason of item 5;
     the greybox course at 20 ticks/s does not get that reason.
- THEN (unchanged order): tests/race/test_route_snapshots.gd (plan in "REMAINING (2)" above; take the
  snapshot ticks from the run, not as literals: the window start, the tick before and the tick after each
  route change; also: `mapped_progress + 1.0` written through restore changes the hash; a state on route 1
  written in the layout of version 5 (no `mapped_progress`) with label 5 and 6 is refused; route_id 4 and
  -1 refused; route_id 1 refused on the greybox course; hash unchanged after each refusal); the tool
  tests/race/route_progress_report.gd -> evidence progress_continuity.txt; bite runs (MUTATION, revert,
  grep); docs (ARCH section 5 rows + the RaceSetup/validator notes, TD-057, KNOWN_ISSUES,
  DEVELOPMENT_STATUS Phase 03 task log row, TESTING_GUIDE 9.1 row + 9.3 paragraph); COMMANDS.md section 5
  (the 55706 ms run, the runs after the changes, the bite runs); final `tools/dev/import` +
  `tools/dev/run_tests` with run_msec.
- **SESSION 4 END STATE (returned partial on the supervisor's wrap-up at 75% context). THIS BULLET
  SUPERSEDES the two bullets above ("TESTS STILL TO WRITE", "THEN").**
  - Items 1 to 5 above are in the tree and `tools/dev/run_tests -- --filter=test_route_` ran green after
    them (31 tests, failed=0; test_route_progress 1028 ms, connectors 376 ms, validation 65 ms).
  - WRITTEN AND GREEN in a filtered run: **tests/race/test_route_skills.gd** (3 tests, 122 ms:
    the course of the suite has no problem and an opportunity 0.5 m before a fork is refused; a SLIDE
    pressed in the merge tick is no attempt and pays nothing while the same slide on the main route is a
    perfect slide (bites item 3); an open Powerstep dodge with a 1.2 s lane change resolves on route 1 in
    the tick in which the lane change completes, records `perfect_dodge granted 0`, `powerstep shared 0`
    (bites item 4)) and **tests/race/test_route_snapshots.gd** (3 tests, **1115 ms: too slow, cut it**:
    replay from the first tick and from the tick before and after each of the 3 route changes and the
    fall at 2 rates x 2 speeds; version 6, round trip, mapped progress in the bytes; layout of version 5
    refused under labels 5 and 6, routes 4 and -1 refused, route 1 refused on the greybox course).
  - AFTER those green runs, five lines wider than 100 columns were wrapped by hand and one test was
    renamed (`test_restore_refuses_the_layout_of_version_5_and_a_route_the_course_does_not_have`) in the
    two new suites. RUNS AFTER THE WRAP (the last runs of session 4): `tools/dev/run_tests --
    --filter=test_route_s` exit 0 (`suites=2 tests=6 failed=0`; skills 119 ms, snapshots 1073 ms) and
    `tools/dev/run_tests -- --filter=tests/hygiene/` exit 0 (`tests=7 failed=0`). So every route suite
    and the hygiene suite are green on the final tree of session 4; **the full default run was NOT
    repeated after the changes of session 4** (items 1 to 5 and the two new suites), and
    `tools/dev/import` was not repeated (session 4 added no `class_name`).
  - NOT DONE, in this order:
    1. `tools/dev/import`, then the full `tools/dev/run_tests` FIRST (the state of the tree is: every
       filtered route suite and the hygiene suite green, full run unverified since the session 4 changes).
    2. Cut tests/race/test_route_snapshots.gd to about 0.3 s without dropping a rate or a speed: the cost
       is `state_hash()` (a snapshot of four racers) in every replayed tick of up to 9 replays. Means:
       replay from 3 starts instead of up to 9 (the window start, the tick before the first route change,
       the tick after the last marked tick), or compare the hash at every tick only in the first replay
       and the final bytes in the others. Keep the checks that the window holds 1 fall and the connectors
       [-1, DROP_2, FORK_3, MERGE_1].
    3. Add to tests/race/test_route_validation.gd the test of item 5 (a set-up of the fixture at 20
       ticks/s has a problem containing "keeps clear at its connectors" and no race is set up; at 30
       ticks/s no problem; the greybox course at 20 ticks/s does not get that reason).
    4. The tool tests/race/route_progress_report.gd (plan in "REMAINING (3)" above; `tour.rankings` is
       still text -> ticks) and the evidence file progress_continuity.txt.
    5. Full `tools/dev/run_tests`: must be failed=0 with the greybox pins unchanged (items 3 to 5 touch
       no single-route path: `ROUTE_CHANGED` never occurs and the new set-up rule needs branches) and
       run_msec under 60000 (55706 before the two new suites, which add about 1.2 s until item 2 is cut).
    6. Bite runs (TESTING_GUIDE 9.2 rule 6; mark MUTATION, revert, grep MUTATION must find nothing; use a
       filter on ONE test to keep the output short): drop height not added in `_take_connector`;
       `RouteNetwork.crossed` without the lane range; tracker with the gates of route 0 on a branch;
       overlap check of RouteGraph removed; the `s0`/`lateral0` re-base of item 3 removed (test_route_skills
       must fail); the route condition of item 4 removed (test_route_skills must fail); the set-up rule of
       item 5 removed; the route check of `restore` removed (test_route_snapshots must fail).
    7. Docs: ARCH section 4 (RaceSetup block text if its doc names the problems; the validator note) and
       section 5 rows; TD-057 in docs/TECHNICAL_PLAN.md (decisions listed in "REMAINING (5)" above PLUS:
       the frame rule of item 3, the cleared-by-leaving rule of item 4, the set-up rule of item 5 with its
       numbers 18/60 + 0.3 = 0.6 m, and that a drop gives coyote time); docs/KNOWN_ISSUES.md (next free
       KI-073: opportunities and launches only on route 0, the validator's lane arithmetic uses the lanes
       of route 0; branch world shape is a straight placeholder that lies over the lanes of its parent
       until 03-route-visuals-camera); docs/DEVELOPMENT_STATUS.md Phase 03 task log row;
       docs/TESTING_GUIDE.md 9.1 row of tests/race (6 new suites with test_route_network in
       tests/movement, kit, tour, tool) and the 9.3 paragraph "The re-pin of task 03-route-graph".
    8. COMMANDS.md: section 5 (5.1 to 5.4) holds every run of session 4 (the full run before its
       changes: 903 tests, failed=0, run_msec=55706; the filtered runs; what is unverified). Add a
       section 6 for the next session: the full run after the changes, the bite runs, the tool run,
       the final import and full run with run_msec.
## Session 5 log (continues the "NOT DONE" list of the session 4 end state, items 1 to 8)
- Item 1 DONE at the start, tree of session 4 unchanged: `tools/dev/import` exit 0 (registered nothing new);
  **`tools/dev/run_tests` exit 0: `TESTS_SUMMARY suites=125 tests=909 failed=0`, `TESTS_DURATION
  run_msec=56112`, `TESTS_HELD files=73 changed=0`, `TESTS_LONG held_back=17`** (route suites in it:
  connectors 316 ms, progress 984 ms, skills 69 ms, snapshots 1030 ms, validation 29 ms). So the changes of
  session 4 (items 3 to 5 of its list) hold every greybox pin. Not yet in COMMANDS.md (section 6.1).
- Items 2, 3, 4 DONE (session 5), all green in `tools/dev/run_tests -- --filter=test_route_` (exit 0,
  `suites=6 tests=38 failed=0`: progress 1054, snapshots 390, connectors 386, skills 122, validation 78 ms)
  and `--filter=tests/hygiene/` (exit 0, 7 tests):
  - tests/race/test_route_snapshots.gd: 1073 -> 390 ms. The recording keeps the bytes before every tick and
    after the window; the replay from the window start compares the bytes after every tick; the replays from
    the tick of and after each route change and the fall compare the events of every tick and the bytes +
    hash at the window end. No hash per replayed tick any more (the hash is a GDScript loop over the bytes).
  - tests/race/test_route_validation.gd: 11 tests; new
    `test_a_tick_longer_than_the_clearance_of_the_connectors_is_refused_at_set_up` (least rate computed from
    the tunables = ceil(18 / (1 - 0.3)) = 26; rate 25 refused with "keeps clear at its connectors", 26 set up,
    greybox at 25 set up).
  - NEW tool tests/race/route_progress_report.gd (+ `moves`, `least_gain`, `largest_gain` in route_tour.gd);
    `tools/dev/godot --headless -s res://tests/race/route_progress_report.gd --
    --out=res://development/autonomy/evidence/03-route-graph/progress_continuity.txt` exit 0,
    `ROUTE_PROGRESS_SUMMARY routes=4 connectors=6 runs=4 changes=44 falls=8 merges=24 failed=0 verdict=pass`
    (evidence file written; re-run it if route code changes).
- **CHECKPOINT (session 5, supervisor message at 66% context). EXACT STATE:**
  - **A DEFECT FOUND BY READING, FIX NOT YET MADE.** scripts/movement/movement_integrator.gd `_advance`,
    the connector block after (D): `if connector != RouteNetwork.NONE and state.height >=
    -LANDING_TOLERANCE:` tests the height AFTER the move. In the last tick of a jump that height is below
    the surface (the landing of (E) puts the racer on it afterwards), so a racer whose landing tick is the
    tick that crosses a connector is refused the route change: at a merge or drop it is then beyond the end
    of its branch, finds no ground and FALLS to the anchor of the branch; at a fork it stays on route 0 in
    a lane of the fork. THE FIX (decided): replace the condition by `start_height >= 0.0` (the test that
    the landing of (E) already uses: a racer that STARTED the tick below the surface is falling where it
    lost the ground and takes no connector; every other racer takes it, and then lands in (E) on the new
    route, or after a drop flies on from the re-based height). Also change the comment above that block and
    the "Routes" paragraph of the class comment ("on or above the surface" -> "that started the tick on or
    above the surface"), and grep docs/ARCHITECTURE.md for "on or above the surface".
  - **THE TEST OF IT IS WRITTEN, NOT YET RUN**: tests/race/test_route_connectors.gd,
    `test_a_racer_that_comes_down_in_the_tick_of_a_connector_takes_it_and_lands_beyond` with the helper
    `put_coming_down(simulation, route, s, lane, above)` (FORK_1, MERGE_1, DROP_2 with a racer half a tick
    above the surface coming down at the jump speed; control: a racer below the surface before the end of
    route 1 stays on route 1 and falls to its anchor at 27 m).
  - ORDER: (a) `tools/dev/run_tests -- --filter=comes_down_in_the_tick` BEFORE the fix: it must FAIL (keep
    the output as the bite evidence of this fix in COMMANDS.md section 6); (b) make the fix; (c) the same
    filter must pass; (d) `tools/dev/run_tests -- --filter=test_route_`, `-- --filter=tests/movement/`
    (free-run and hazard-run pins must hold: the changed line runs only with a network) and
    `-- --filter=tests/hygiene/`; (e) run the tool again (command above) to refresh
    progress_continuity.txt; (f) add the rule to TD-057 ("the route change of a tick comes before its
    landing; a racer below the surface takes no connector").
- **CHECKPOINT 2 (session 5, periodic supervisor checkpoint). The block above is DONE:**
  - (a) the new test FAILED before the fix at every rate and speed (`tools/dev/run_tests --
    --filter=comes_down_in_the_tick` exit 1: fork not taken, "position ... expected 0.1 ... but got 24.1";
    merge: "expected 70.1 ... but got 27.0" and one `fell`; drop: "expected 144.1 ... but got 32.0").
  - (b) FIX MADE in scripts/movement/movement_integrator.gd: the connector condition is
    `connector != RouteNetwork.NONE and start_height >= 0.0`; comment there and class comment changed;
    docs/ARCHITECTURE.md section 4.26 "In the step" paragraph changed to the new rule.
  - (c)/(d) `tools/dev/run_tests -- --filter=test_route_` exit 0: `suites=6 tests=39 failed=0` (connectors
    10 tests 405 ms, progress 1043, snapshots 403, skills 113, validation 82, network 19).
    NOT YET RE-RUN after the fix: `--filter=tests/movement/`, `--filter=tests/hygiene/`, the tool (evidence
    file progress_continuity.txt is from BEFORE the fix: run the tool again), the full run.
  - BITE RUNS (mark `MUTATION`, revert, `Grep MUTATION` in scripts/ and tests/ must find nothing):
    DONE 1: old height condition (step (a) above). DONE 2+3 in one run (`--filter=test_route_validation`,
    exit 1, `tests=11 failed=2`): overlap check of `RouteGraph._overlap_problems` disabled ->
    `test_overlapping_connectors_are_refused` failed; set-up rule of `RaceSetup.problems` disabled ->
    `test_a_tick_longer_than_the_clearance_of_the_connectors_is_refused_at_set_up` failed ("problems at 25
    ticks per second: []"); the other 9 passed. BOTH MUTATIONS ARE REVERTED (no MUTATION in the tree now).
    STILL TO DO, one at a time: `RouteNetwork.crossed` without the lane range (`--filter=test_route_network`);
    the `s0`/`lateral0` re-base of `RaceSimulation.step` removed (`--filter=test_route_skills`); the route
    condition of `SkillActionValidator._resolve` (line 534) removed (`--filter=test_route_skills`); the
    route check of `RaceSimulation.restore` removed (`--filter=test_route_snapshots`); the tracker with the
    gates of route 0 on a branch (`--filter=a_gate_counts_only`); `graph.anchor_usable` replaced by true in
    `RaceSimulation.setup` (`--filter=never_puts_a_racer_beyond`); the connector condition removed entirely
    (`--filter=comes_down_in_the_tick`: its control must fail).
- **SESSION 5 END STATE (returned partial on the supervisor's wrap-up at 75% context). THIS BULLET
  SUPERSEDES the "STILL TO DO" list of checkpoint 2 above and the "NEXT" bullet below.**
  - TREE: no `MUTATION` anywhere (`Grep MUTATION` over scripts/**/*.gd and tests/**/*.gd: no match). Last
    runs, on this final tree: `tools/dev/run_tests -- --filter=test_route_` exit 0 (`suites=6 tests=39
    failed=0`; progress 1014, connectors 405, snapshots 384, skills 122, validation 75, network 20 ms) and
    `tools/dev/run_tests -- --filter=tests/hygiene/` exit 0 (7 tests). **The full default run and
    `tools/dev/import` were NOT repeated after the changes of session 5** (last full run: session start,
    909 tests, failed=0, run_msec=56112, before the integrator fix; the fixed line runs only with a
    network, so the greybox pins are expected to hold).
  - BITE RUNS DONE (COMMANDS.md section 6.4): old height condition; overlap check + set-up rule;
    `RouteNetwork.crossed` without the upper lane bound (the suite did NOT bite at first: a fork of the
    lanes 1 and 2 of five was added to tests/movement/test_route_network.gd, then it failed as it must).
  - COMMANDS.md section 6 (6.1 to 6.5) is WRITTEN and holds every run of session 5.
  - **DO NEXT, in this order:**
    1. `tools/dev/import`, then the full `tools/dev/run_tests` (must be failed=0; record run_msec; expected
       about 55 to 56 s).
    2. Run the tool again (it was last run BEFORE the integrator fix): `tools/dev/godot --headless -s
       res://tests/race/route_progress_report.gd --
       --out=res://development/autonomy/evidence/03-route-graph/progress_continuity.txt` (exit 0,
       `verdict=pass`, 91 lines).
    3. Remaining bite runs, one at a time, each `# MUTATION`, a filtered run that must FAIL, revert:
       a. scripts/race/race_simulation.gd `step`: the block `if (bits & MovementIntegrator.ROUTE_CHANGED)
          != 0:` (re-base of `s0`/`lateral0`) disabled -> `--filter=test_route_skills` (the merge-tick
          slide test must fail);
       b. scripts/flow/skill_action_validator.gd line 534: drop `or motion.route_id !=
          opportunity.route_id` -> `--filter=test_route_skills` (the Powerstep dodge test must fail);
       c. scripts/race/race_simulation.gd `restore`: drop `or racer.motion.route_id < 0 or
          racer.motion.route_id >= _route_count` -> `--filter=test_route_snapshots`;
       d. scripts/race/race_progress_tracker.gd `advance`: do not take `gates = _graph.gates_of(route_id)`
          -> `--filter=a_gate_counts_only`;
       e. scripts/race/race_simulation.gd `setup`: `graph.anchor_usable(anchor, stage)` -> `true` ->
          `--filter=never_puts_a_racer_beyond`;
       f. scripts/movement/movement_integrator.gd: connector condition without `and start_height >= 0.0`
          -> `--filter=comes_down_in_the_tick` (its control "it stays on route 1" must fail).
       If a suite does not bite, add the missing case (as done for test_route_network.gd). Then
       `Grep MUTATION` must find nothing and `--filter=test_route_` must pass. Add the rows to COMMANDS.md
       section 6.4 (or a section 7).
    4. Docs (item 7 of the session 4 list, unchanged; NOTHING of it is written yet except the "In the step"
       paragraph of ARCH 4.26): TD-057 in docs/TECHNICAL_PLAN.md (the decisions listed in "REMAINING (5)" and
       item 7 above PLUS: "the route change of a tick comes before its landing; the height test is the one of
       a landing (`start_height >= 0`), so a racer below the surface takes no connector"; "a racer belongs to
       the route of the lane it moves to at the fork, and from the fork on it meets only the proxies of that
       route, also while its lane change still crosses lanes of the other route"); ARCH section 5 rows and the
       RaceSetup / validator notes of section 4; docs/KNOWN_ISSUES.md (next free KI-073); the Phase 03 task
       log row of docs/DEVELOPMENT_STATUS.md; docs/TESTING_GUIDE.md 9.1 (tests/race: 5 route suites, 38 tests
       + test_route_network 4 tests in tests/movement; kit, tour), 9.3 ("The re-pin of task 03-route-graph":
       values in evidence repin_first_run.txt) and 9.6 (the tool route_progress_report.gd with its markers
       and exit codes 0/1/2).
    5. Final `tools/dev/import` + full `tools/dev/run_tests` (docs can break tests/architecture and
       tests/data: run after the docs), record run_msec in COMMANDS.md (before the task 52095), then return
       complete.
- (superseded) NEXT after that (session 5): bite runs (item 6 of the session 4 list, plus: the old height condition =
  step (a) above; the condition removed entirely must fail the control of the new test; the route filter
  of `_fall` removed; `graph.anchor_usable` replaced by true), docs (item 7), COMMANDS.md section 6
  (item 8: the 56112 ms run, every run of session 5, the tool run, the bite runs), final
  `tools/dev/import` + full `tools/dev/run_tests` with run_msec (must be failed=0 and under 60000).
  Optional time cut of test_route_progress.gd (about 1 s) if the full run is near 58 s.
- Review notes of session 4 (for TD-057): the route change is applied after the sweep; a major hit in the
  tick stops the racer before the connector (RECOVERING: no route change); `start_s` is re-based before
  `_note_ground_lost`; `_fall` uses anchors of the racer's route only; a drop gives coyote time like any
  edge (`_leave_ground`); `_match` of the validator filters by `motion.route_id`, so no attempt opens on a
  branch (opportunities and launches stay on route 0: `RaceCourse._skill_route_problems`).

## Session 6 log (THIS SECTION SUPERSEDES the "DO NEXT" list of the session 5 end state)
- **CHECKPOINT (session 6, supervisor message at 65% context). EXACT STATE:**
  - DONE 1: `tools/dev/import` exit 0; **full `tools/dev/run_tests` exit 0 on the tree of session 5:
    `TESTS_SUMMARY suites=125 tests=911 failed=0`, `TESTS_DURATION run_msec=55815`, `TESTS_HELD files=73
    changed=0`, `TESTS_LONG held_back=17`** (route suites: connectors 330, progress 972, skills 69,
    snapshots 346, validation 42, network 1 ms). The integrator fix of session 5 holds every greybox pin.
  - DONE 2: the tool was run again after the integrator fix (command of the session 5 list): exit 0, 91
    lines, `ROUTE_PROGRESS_SUMMARY routes=4 connectors=6 runs=4 changes=44 falls=8 merges=24 failed=0
    verdict=pass`; evidence progress_continuity.txt is current.
  - DONE 3: all six remaining bite runs, one at a time, each exit 1 as required, each reverted
    (`Grep MUTATION` over scripts/**/*.gd and tests/**/*.gd: no match):
    a. re-base of `s0`/`lateral0` in `RaceSimulation.step` disabled -> `--filter=test_route_skills`:
       `tests=3 failed=1`, the merge-tick slide ("the slide is no attempt ...: expected <0> but got <1>",
       "no FLOW ...: expected <0> but got <15>", at every rate and speed);
    b. `or motion.route_id != opportunity.route_id` dropped in `SkillActionValidator._resolve` ->
       `--filter=test_route_skills`: `tests=3 failed=1`, the Powerstep dodge ("the attempt resolved ...:
       expected <[1]> but got <[0]>", "the records of the attempt ...: expected <["perfect_dodge granted
       0", "powerstep shared 0"]> but got <[]>");
    c. route check of `RaceSimulation.restore` dropped -> `--filter=test_route_snapshots`: `tests=3
       failed=1` ("route 4 is refused, 60 ticks/s: expected <30> but got <0>", route -1, "route 1 is
       refused on a course of one route");
    d. tracker with the gates of route 0 on a branch -> `--filter=a_gate_counts_only`: `tests=1 failed=1`
       ("events of the tick, stage 0 over 42.0 m of route 1 ...: expected <checkpoint_passed> but got <>",
       and the finish on route 3 "expected <finished race_ended> but got <>");
    e. `graph.anchor_usable(anchor, stage)` -> `true` in `RaceSimulation.setup` ->
       `--filter=never_puts_a_racer_beyond`: `tests=1 failed=1` ("the anchor of stage 1 ...: expected
       <6.0> but got <32.0>");
    f. connector condition without `and start_height >= 0.0` -> `--filter=comes_down_in_the_tick`:
       `tests=1 failed=1` ("it stays on route 1 ...: expected <1> but got <0>", "at its anchor ...:
       expected <27.0> but got <30.0>").
  - AFTER the bite runs, three COMMENT-ONLY edits in scripts (no code changed; **not yet re-run**):
    scripts/movement/movement_integrator.gd class comment "section 4.29" -> "section 4.26";
    scripts/race/race_simulation.gd doc comment of `restore` re-wrapped; scripts/race/racer_state.gd doc
    comment of `copy_progress_from` re-wrapped. The 100-column rule must be checked
    (`tools/dev/run_tests -- --filter=tests/hygiene/`).
  - The code and the tests were read in full this session against the acceptance criteria: no defect
    found; the six route suites cover every criterion (names in `Grep "^func test_"` of
    tests/**/test_route_*.gd).
  - **NOT YET WRITTEN (nothing of this exists yet):** COMMANDS.md section 7 (the runs of session 6
    above); TD-057; the ARCH additions; KNOWN_ISSUES; the Phase 03 task log row; TESTING_GUIDE.
- **DO NEXT, in this order:**
  1. docs/TECHNICAL_PLAN.md: insert `### TD-057 ...` directly before the line `## 3. Technical approach
     per phase, mapped to the gates of 05` (after the TD-056 entry). Format of an entry: heading, the
     line `_Appended by task `03-route-graph` on 2026-12-30. ..._`, then bullets **Context.**,
     **Decision.** (numbered items), **Alternatives.**, **Consequences.**, **Status.**, **Links.**
     Decisions to record: the route model (route 0 = the course fields, `CourseRoute` branches, one fork
     in and one merge or drop out per branch, parent listed before, lanes 2 to 5); route choice by
     `lane_to` at the fork; the connector applied after the sweep on the start route and before the
     landing, height test `start_height >= 0` (a racer below the surface takes none), not in RECOVERING;
     `s' = to_s + (s - from_s)`, lateral and lanes shifted by the lane map, queued shifts truncated; a
     drop re-bases the height and gives coyote time; the 1 m clearance (`CONNECTOR_CLEARANCE_M`) of
     gates, proxies, anchors, skill spans and ramps from connector ends, and the set-up rule
     `speed_cap * tick + racer_length / 2 <= 1 m` (18/60 + 0.3 = 0.6 m; least rate 26 ticks/s); mapped
     progress = metres of route 0, knots (0, P fork), (gate, P gate), (L, P exit), active gates; the
     tracker crosses only the gate of the racer's stage on its route, a route-change tick measured from
     `mapped_start_s`; `stage_progress` from P; anchors route-local, `anchor_usable`, "an anchor beyond a
     gate" = on a branch at or beyond the finish gate by its mapped progress, every branch needs an
     anchor; proxies ids `route * 100000 + ...`; opportunities and launches only on route 0, the frame
     rule (`s0`, `lateral0` re-based in a ROUTE_CHANGED tick) and the cleared-by-leaving rule of the
     validator; `MotionState` bytes unchanged, `RacerState.mapped_progress`, snapshot version 6, restore
     refuses versions 1 to 5 and a route the course does not have; the re-pin (46 values... count them
     from evidence repin_first_run.txt: test_recorded_scripts 28, test_race_determinism 4,
     test_scripted_race_runs 2, test_skilled_vs_safe 8, test_recovery_with_flow 2, test_flow_state
     sizes 395/456/1665); centerline_transform: branch = straight placeholder until
     03-route-visuals-camera; measured facts (11 route changes, 2 falls, 1 hit, 4 rankings per race of
     four; largest gain of a route change at most one step). Quotes for the Context: 03 "Progress and
     finish" ("Map branch progress to shared start/end stage anchors using monotonic local distance along
     actual route. ... Validate checkpoint crossing in order and finish gate; no arbitrary teleport,
     grind, portal or recovery bypass. Save last valid recovery anchor; respawn at or behind last valid
     progress, not beyond next checkpoint. Stage boundaries are placed across all legitimate branches.
     Avoid rank jumps on merge by testing branch length mappings.") and 01 "Baseline movement" ("Track
     local coordinates along centreline; support segment curves, lane count changes and route
     transitions.").
  2. docs/ARCHITECTURE.md: (a) the paragraph after the `RaceSetup` block of section 4.6 (starts "Phase 01
     added the typed tunables"): add the tick rule of a course with branches; (b) section 4.26: a
     paragraph "**In the race step**" (frame rule, cleared-by-leaving rule, set-up rule) and
     `RaceSetup.problems` + `SkillActionValidator` in the last paragraph "Refinements of other classes";
     (c) section 5: the intro paragraph ("State on 2026-12-26 (tasks ...") gets `03-route-graph` and a
     sentence "Phase 03 is running: ..."; the rows "Movement and collision" and "Race" end with
     "Everything of Phase 03 is not implemented" / "Everything of Phases 03, 04 and 05 is not
     implemented": replace by "**built, gate pending** for the route graph of Phase 03: task
     `03-route-graph`, evidence `development/autonomy/evidence/03-route-graph/` (TD-057; section 4.26)
     ..." and what stays not implemented (rails, transfers; Phases 04 and 05).
  3. docs/KNOWN_ISSUES.md: KI-072 is the last entry (a table row in section "I. Phase 02 register",
     line 488); read the end of the file (from line 446) for the format, then add KI-073 (skill
     opportunities and launches only on route 0; the validator's lane arithmetic is the one of route 0),
     KI-074 (a branch is drawn as a straight placeholder beside its parent, over the lanes it left, until
     03-route-visuals-camera), and check whether KI-066 (test time) needs the new run_msec.
  4. docs/DEVELOPMENT_STATUS.md: the table under `## Phase 03 task log` (line 516; row of
     `03-test-time-budget` at line 527): add the row of `03-route-graph` in the same columns.
  5. docs/TESTING_GUIDE.md: 9.1 (line 725: the tests/race and tests/movement rows), 9.3 (line 781: add
     "The re-pin of task `03-route-graph`": old and new values in evidence repin_first_run.txt; reason
     `mapped_progress` in `RacerState`, snapshot version 5 -> 6; finish ticks, fractions and the
     MotionState pins unchanged), 9.6 (line 970: the tool tests/race/route_progress_report.gd, its
     command, markers ROUTE_PROGRESS_ROUTE/CONNECTOR/CHANGE/FALL/RUN/MERGE/SUMMARY, exit codes 0/1/2).
  6. COMMANDS.md section 7: every run of session 6 (the list above) and the final runs.
  7. Final: `tools/dev/run_tests -- --filter=tests/hygiene/`, `tools/dev/import`, full
     `tools/dev/run_tests` (docs can break tests/architecture and tests/data), record run_msec (before
     the task 52095; 55815 at the start of session 6), then return complete.
- **SESSION 6 END STATE (returned partial on the supervisor's wrap-up at 76% context). THIS BULLET
  SUPERSEDES the "DO NEXT" list directly above: items 1 and 2 of it are DONE, item 3 half.**
  - WRITTEN in session 6 after the checkpoint (documents only, no script and no test changed):
    - docs/TECHNICAL_PLAN.md: **TD-057 is written** (12 decision items, alternatives, consequences,
      status with the measured facts, links), inserted before `## 3. Technical approach per phase`.
    - docs/ARCHITECTURE.md: section 4.6 (the paragraph after the `RaceSetup` block: the tick rule),
      section 4.26 (new paragraph "**In the race step**"; the last paragraph names `RaceSetup.problems`
      and `SkillActionValidator`), section 5 (the intro: "State on 2026-12-30", `03-route-graph`, the
      sentence "Phase 03 is running: ..."; the rows "Movement and collision" and "Race" now end with the
      route graph as **built, gate pending**). All prose outside the `gdscript` blocks.
    - docs/KNOWN_ISSUES.md: rows **KI-073** (skill opportunities and launches on route 0 only) and
      **KI-074** (a branch has no shape of its own in the world yet) appended to the table of section C
      (after the KI-071 row). TD-057 and ARCH name both ids.
  - **NO TEST RUN WAS MADE AFTER THESE DOCUMENT EDITS AND AFTER THE THREE COMMENT-ONLY SCRIPT EDITS.**
    Last green full run: the start of session 6 (911 tests, failed=0, run_msec=55815). The comment lines
    were counted by hand at 97 columns or fewer. Unverified until the runs of item 5 below.
  - **DO NEXT, in this order:**
    1. `tools/dev/run_tests -- --filter=tests/hygiene/`, then `-- --filter=tests/architecture/` (both must
       pass; they read the scripts and docs/ARCHITECTURE.md).
    2. docs/KNOWN_ISSUES.md: add after section I a section `## J. Phase 03 register (appended by each task
       of Phase 03)` in the format of section H (columns `| Task | Date | Opened | Closed (row in section
       E) | Changed | Evidence |`, **EV** = `development/autonomy/evidence/`) with one row for
       `03-route-graph` (2026-12-30; opened KI-073, KI-074 (section C); closed none; changed KI-066: the
       default run took 52095 ms before the task and 55706, 56112 and 55815 ms with the six route suites,
       under 60 s, still above the deferred target of 50 s; evidence `EV/03-route-graph/COMMANDS.md`;
       TD-057). The KI-066 rows of sections C and I may get the same numbers in one clause.
    3. docs/DEVELOPMENT_STATUS.md: the table under `## Phase 03 task log` (heading at line 516, the row of
       `03-test-time-budget` at line 527: read lines 516 to 528 for the columns) gets the row of
       `03-route-graph`.
    4. docs/TESTING_GUIDE.md: section 9.1 (line 725: the rows of tests/race and tests/movement: the suites
       test_route_connectors (10 tests), test_route_progress (8), test_route_validation (11),
       test_route_snapshots (3), test_route_skills (3) and tests/movement/test_route_network (4), the kit
       tests/race/route_kit.gd and the tour tests/race/route_tour.gd); section 9.3 (line 781: a paragraph
       "The re-pin of task `03-route-graph`": reason `RacerState.mapped_progress`, snapshot version 5 ->
       6; 44 hash values: test_race_determinism 4, test_recorded_scripts 28, test_scripted_race_runs 2,
       test_recovery_with_flow 2, test_skilled_vs_safe 8, and the sizes 395/456/1665 and version 6 of
       test_flow_state; old and new values in evidence repin_first_run.txt; finish ticks and fractions
       and the MotionState pins unchanged; confirmed by later green runs in other processes); section 9.6
       (line 970: the tool `tools/dev/godot --headless -s res://tests/race/route_progress_report.gd --
       --out=<file>`, its line markers ROUTE_PROGRESS_ROUTE / _CONNECTOR / _CHANGE / _FALL / _RUN / _MERGE
       / _SUMMARY and exit codes 0 pass, 1 a finding, 2 bad arguments: check the codes in the tool file).
    5. COMMANDS.md: **section 7 (7.1 to 7.3) IS WRITTEN** (the full run at the start of session 6, the
       tool run, the six bite runs with their failing lines, the comment-only edits, the documents, what
       is unverified). Add a section 8 for the next session: the filtered runs of item 1, the documents
       of items 2 to 4, and the final import and default run with `run_msec`.
    6. Final: `tools/dev/import`, full `tools/dev/run_tests` (must be `failed=0`, run_msec under 60000;
       before the task 52095), write both into COMMANDS.md, set the handover, return complete.
       If a document suite fails, the failure names the file and the line: fix the document, not the test.

## Session 7 log (continues the "DO NEXT" list of the session 6 end state, items 1 to 6)
- Item 1 DONE at the start, tree of session 6 unchanged: `tools/dev/run_tests -- --filter=tests/hygiene/`
  exit 0 (`suites=1 tests=7 failed=0`, run_msec=8190) and `tools/dev/run_tests --
  --filter=tests/architecture/` exit 0 (`suites=3 tests=32 failed=0`, run_msec=7837). So the three
  comment-only script edits and the ARCH edits of session 6 hold the hygiene and document suites.
- DONE next (same tree: the code of session 6 with its documents, nothing else changed): `tools/dev/import`
  exit 0; **`tools/dev/run_tests` exit 0: `TESTS_SUMMARY suites=125 tests=911 failed=0`, `TESTS_DURATION
  run_msec=55916`, `TESTS_HELD files=73 changed=0`, `TESTS_LONG held_back=17`** (route suites: connectors
  319, progress 992, skills 59, snapshots 361, validation 35, network 1 ms). This closes the "unverified"
  items of COMMANDS.md section 7.3 (the comment-only edits and the documents of session 6 hold every suite).
- **CHECKPOINT (session 7, supervisor message at 66% context). EXACT STATE:**
  - DONE: docs/KNOWN_ISSUES.md is complete for this task: the header note "_Updated by task `03-route-graph`
    on 2026-12-30 ..._" (count 6 / 9 / 36 / 23 = 74 entries; the four run times 55706, 56112, 55815, 55916),
    the sentence "**Task `03-route-graph` (2026-12-30 ...)**" at the end of the description cell of the KI-066
    row of section C, the sentence in the KI-066 row of section I, and the new section `## J. Phase 03
    register` (rows of `03-test-time-budget` and `03-route-graph`).
  - **A DEFECT FOUND BY READING, FIX NOT YET MADE** (scripts/race/race_course.gd `problems()`): inside
    `if has_route_graph():` the loop `for route_id in range(1, route_count()):` reads
    `routes[route_id - 1].row_s` and `.row_cells` BEFORE the early return, so a course whose `routes` holds a
    null entry raises a script error there instead of returning the reason "route N is missing" that
    `RouteGraph._route_problems` already found. THE FIX (decided): return right after
    `found.append_array(graph.problems())` when `found` is not empty, and only then run the loop over the
    rows of the branches (keep the second `if not found.is_empty(): return found` after the loop); a graph
    without problems has no null route, so the loop is safe. THE TEST: in tests/race/test_route_validation.gd
    inside `test_more_defects_of_the_routes_are_refused_with_their_reasons` (or a new test
    `test_a_missing_route_is_refused_with_its_reason`): `course.routes[0] = null` on a copy of the fixture ->
    `course.problems()` holds a reason containing "route 1 is missing". Run `--filter=test_route_validation`
    BEFORE the fix (must fail or print a script error: keep the output for COMMANDS.md section 8), then fix,
    then the same filter must pass.
  - REVIEW DONE THIS SESSION BY READING (no other defect found): the whole diff of
    scripts/movement/movement_integrator.gd and step_report.gd, route_graph.gd, route_network.gd,
    route_connector.gd, course_route.gd, race_progress_tracker.gd, the diffs of race_simulation.gd,
    racer_state.gd, race_setup.gd, skill_action_validator.gd and race_course.gd. Notes for TD-057 (optional
    one sentence in item 1): a route has ONE lane count over its whole length, so the lanes of a fork stay
    lanes of the route that the fork leaves beyond the fork point.
  - NOT YET WRITTEN: the row of `03-route-graph` in the table under `## Phase 03 task log` of
    docs/DEVELOPMENT_STATUS.md (columns `| Task id | Date | What now exists | Exact verification commands |
    Result | Evidence path | Unverified items |`; insert after the row of `03-test-time-budget`, before
    `## Where to look`); docs/TESTING_GUIDE.md (a paragraph "**Since task `03-route-graph`**" after the table
    of section 9.1, before `### 9.2`; a paragraph "**The re-pin of task `03-route-graph`**" at the end of
    section 9.3, before `### 9.4`; a row for `tests/race/route_progress_report.gd` in the table of section
    9.6 or a paragraph after it: command `tools/dev/godot --headless -s
    res://tests/race/route_progress_report.gd -- --out=<file>`, markers ROUTE_PROGRESS_ROUTE / _CONNECTOR /
    _CHANGE / _FALL / _RUN / _MERGE / _SUMMARY (+ _FAIL, _FINDING, _COURSE_PROBLEM, _ERROR), exit 0 holds, 1
    a line does not hold, 2 wrong arguments or the file cannot be written); COMMANDS.md section 8 (the runs
    of session 7: hygiene 7 tests exit 0; architecture 32 tests exit 0; import exit 0; full run 911 tests
    failed=0 run_msec=55916; the null-route bite + fix; the final runs).
  - THEN: `tools/dev/run_tests -- --filter=tests/hygiene/`, `tools/dev/import`, full `tools/dev/run_tests`
    (failed=0, run_msec under 60000), write both into COMMANDS.md section 8 and here, return complete.
- **THE NULL-ROUTE DEFECT IS FIXED AND TESTED (session 7, after the checkpoint):**
  - tests/race/test_route_validation.gd: `MORE_DEFECTS` gained `"missing_route": "route 2 is missing"`
    (`course.routes[1] = null`) and `"missing_connector": "connector 2 is missing"`
    (`course.connectors[Routes.FORK_2] = null`), with their cases in `broken()`.
  - BEFORE the fix `tools/dev/run_tests -- --filter=test_route_validation` exit 1 (`tests=11 failed=1`):
    `SCRIPT ERROR: Invalid access to property or key 'row_s' on a base object of type 'Nil'` at
    `RaceCourse.problems (res://scripts/race/race_course.gd:260)`, "missing_route: a problem with the reason
    'route 2 is missing' among []" and "missing_route: no race is set up: expected <31> (int) but got <0>
    (int)" (so a race WAS set up on a course with a null route); the case `missing_connector` passed.
  - THE FIX: scripts/race/race_course.gd `problems()` returns directly after
    `found.append_array(graph.problems())` when `found` is not empty (comment "A graph with a problem may
    hold a missing route or connector: nothing more is read."). AFTER it the same command: exit 0,
    `tests=11 failed=0` (91 ms).
  - DONE about it: TD-057 item 9 names the missing route or connector, TD-057 item 1 says that a route has
    one lane count over its whole length; the header note of docs/KNOWN_ISSUES.md names four defects and
    COMMANDS.md section 8.2.
  - **RUNS ON THE FINAL CODE (after the fix): `tools/dev/import` exit 0 (registered `RaceCourse`);
    `tools/dev/run_tests` exit 0: `TESTS_SUMMARY suites=125 tests=911 failed=0`, `TESTS_DURATION
    run_msec=55596`, `TESTS_HELD files=73 changed=0`, `TESTS_LONG held_back=17`** (route suites: connectors
    325, progress 995, skills 72, snapshots 369, validation 38, network 1 ms).
- **SESSION 7 END STATE (returned partial on the supervisor's wrap-up at 76% context). THIS BULLET SUPERSEDES
  every "NEXT" / "STILL TO WRITE" / "NOT YET WRITTEN" list above.**
  - CODE AND TESTS ARE FINAL AND GREEN: the last full run (after the null-route fix and after the TD-057
    edits) is `tools/dev/run_tests` exit 0, `suites=125 tests=911 failed=0`, `run_msec=55596`; `tools/dev/import`
    exit 0. After that run only docs/KNOWN_ISSUES.md (the number 55596 in four places), COMMANDS.md (section 8,
    8.1 to 8.4, WRITTEN) and this file were edited; no suite reads them.
  - DOCUMENTS DONE: TD-057 (docs/TECHNICAL_PLAN.md), docs/ARCHITECTURE.md (4.4, 4.6, 4.12, 4.14, 4.16, 4.26,
    5), docs/KNOWN_ISSUES.md (KI-073, KI-074, KI-066 in sections C and I, the note at the top, section J).
  - **DO NEXT, in this order (about 20 minutes; nothing else is open):**
    1. `tools/dev/run_tests -- --long` ONCE (about 95 s; it was NEVER run by this task: **unverified**). The
       long tests may hold a race hash that the layout of version 6 changed. If one fails only by a pinned
       hash, re-pin it by docs/TESTING_GUIDE.md section 9.3 (old value, new value, reason "snapshot version
       6: `RacerState.mapped_progress`") and append the values to evidence `repin_first_run.txt`; any other
       failure is a finding to fix. Record the run in COMMANDS.md section 9.
    2. docs/DEVELOPMENT_STATUS.md: after the row of `03-test-time-budget` (the last row of the table under
       `## Phase 03 task log`, directly before `## Where to look`) add ONE row, columns `| Task id | Date |
       What now exists | Exact verification commands | Result | Evidence path | Unverified items |`:
       `03-route-graph` / 2026-12-30 / WHAT: the route graph (TD-057; ARCH 4.26): `RaceCourse.routes`
       (`CourseRoute`), `RaceCourse.connectors` (`RouteConnector`: fork by lane range, merge, drop), elevation
       profiles; `RouteNetwork` (movement) and `RouteGraph` (race: checks with named reasons, gates of every
       route, stage of a position, mapped progress in metres of route 0, anchors by stage); the route change
       inside the tick of `MovementIntegrator` (`ROUTE_CHANGED`, `StepReport.connector_index`,
       `mapped_start_s`, lanes of the racer's route, a drop re-bases the height); the tracker crosses the gates
       of the racer's route; `RacerState.mapped_progress`; `SNAPSHOT_VERSION` 6 (versions 1 to 5 and a route
       the course does not have refused); `RaceSetup.problems` refuses a tick longer than the 1 m connector
       clearance; the skill validator across a route change (KI-073); six suites, 39 tests
       (test_route_network 4, connectors 10, progress 8, validation 11, snapshots 3, skills 3) on the fixture
       course of tests/race/route_kit.gd at 60/120 ticks/s and 12/18 m/s, the judge route_tour.gd, the tool
       route_progress_report.gd; greybox and stress corridor stay courses of one route (greybox .tres writes
       the four new fields empty); 44 race hashes re-pinned, finish ticks/fractions and MotionState pins
       unchanged; nothing under scripts/app, camera, environment, debug, benchmark, capture or scenes/
       changed. COMMANDS: import; run_tests; `run_tests -- --filter=test_route_`; the report tool with
       `--out=res://development/autonomy/evidence/03-route-graph/progress_continuity.txt`; the comparison
       tool (`tests/flow/skill_comparison.gd`); the bite runs of COMMANDS.md 6.4, 7.2, 8.2. RESULT: before
       `run_msec=52095` (119 suites, 872 tests); after, final code, **55596**, exit 0, `suites=125 tests=911
       failed=0`, `TESTS_HELD files=73 changed=0`, `TESTS_LONG held_back=17` (55706, 56112, 55815, 55916 in the
       four runs before); under 60 s, above the deferred 50 s (KI-066); report tool exit 0
       `ROUTE_PROGRESS_SUMMARY routes=4 connectors=6 runs=4 changes=44 falls=8 merges=24 failed=0
       verdict=pass` (largest gain of a route-change tick 0.3231 m against a step of 0.3333 m); comparison
       tool exit 0 with finishes 3794/3442 and 7589/6885; eleven rules each fail their test when broken or
       before their fix; four defects of its own code found by reading and fixed with tests. EVIDENCE:
       `EV/03-route-graph/COMMANDS.md`, `progress_continuity.txt`, `repin_first_run.txt`,
       `skill_comparison.jsonl`. UNVERIFIED: how a course with branches is drawn (KI-074: race screen,
       camera, visuals and debug display never ran on one); skill sources on a branch (KI-073); the feel of
       forks, merges and drops (KI-007); the result of the long run of item 1 as found.
    3. docs/TESTING_GUIDE.md, three additions (no suite reads the file):
       (a) after the table of section 9.1, before `### 9.2`: "**Since task `03-route-graph`** (TD-057)":
       tests/movement gains test_route_network.gd (4 tests: lane centre arithmetic, a fork takes its lanes at
       its point and no others, a merge takes every lane at the end, the lane map checks name their reason);
       tests/race gains five suites on the fixture course of route_kit.gd, every stepping test at both rates
       and both speeds: test_route_connectors.gd (10: fork by lane, lane change at a fork, merge lane map,
       drop height and landing, in the air at a drop, coming down in the tick of a connector, lane edges of
       every route, queued change dropped at a fork, minor hit / major hit / fall recover on the branch,
       beyond the end of a branch), test_route_progress.gd (8: mapped progress static, the tour, continuity,
       falls, C1, C4, C5, C7 same-tick merge), test_route_validation.gd (11: the six named reasons, more
       defects, a branch of a branch, the tick rule of the set-up), test_route_snapshots.gd (3),
       test_route_skills.gd (3); helpers route_kit.gd (fixture + reference tables that the checks compute
       on their own) and route_tour.gd (a race of four judged tick by tick: independent stage observer,
       progress, connectors, recoveries, ranking); the tool route_progress_report.gd (section 9.6).
       (b) at the end of section 9.3, before `### 9.4`: "**The re-pin of task `03-route-graph`** (TD-057
       item 11)": `RacerState.mapped_progress` in the bytes and the state hash, `SNAPSHOT_VERSION` 5 -> 6, so
       every race pin changed: 4 values of test_race_determinism.gd, 28 of test_recorded_scripts.gd, 2
       `HEADLESS_FINAL_HASH` of tests/app/test_scripted_race_runs.gd, 2 of test_recovery_with_flow.gd, 8 of
       test_skilled_vs_safe.gd (44), and the sizes 395 / 456 / 1,665 bytes and the refused versions 1 to 5 of
       test_flow_state.gd; re-pinned by the four steps (second process: COMMANDS.md section 4.1); old and new
       values and the reason in evidence `repin_first_run.txt`; no movement rule, tunable, shape, course row
       or script changed; `FINISHES`, the finish ticks/fractions of the safe and skilled scripts (3794, 3442;
       7589, 6885) and the free-run and hazard-run pins held unchanged; the route suites pin no hash (they
       compare runs with each other and with the tables of the kit).
       (c) section 9.6: one row in the tool table (or a paragraph after it): the progress report
       `tools/dev/godot --headless -s res://tests/race/route_progress_report.gd -- --out=<file>`: lines
       ROUTE_PROGRESS_ROUTE, _CONNECTOR, _CHANGE, _FALL, _RUN, _MERGE and _SUMMARY (a line that does not hold
       is repeated behind ROUTE_PROGRESS_FAIL; _FINDING, _COURSE_PROBLEM and _ERROR name what went wrong);
       exit 0 if every line holds, 1 if one does not, 2 for wrong arguments or a file that cannot be written;
       `--out` is required; 91 lines on the fixture course.
    4. COMMANDS.md: add section 9 (the long run of item 1, the documents of items 2 and 3, the final runs).
       Optional for the record: run the report tool again (command in section 7.1 of COMMANDS.md; expect
       exit 0, 91 lines, verdict=pass).
    5. Final: `tools/dev/run_tests -- --filter=tests/hygiene/`, `tools/dev/import`, full `tools/dev/run_tests`
       (failed=0, run_msec under 60000; 55596 now), record in COMMANDS.md section 9 and here, return
       complete. commit_message: `feat(race): add the route graph with forks, merges and drops to the
       simulation`.

## Session 8 log (continues the "DO NEXT" list of the session 7 end state, items 1 to 5)
- Item 1 DONE at the start, tree of session 7 unchanged: **`tools/dev/run_tests -- --long` exit 0:
  `TESTS_SUMMARY suites=125 tests=928 failed=0`, `TESTS_DURATION run_msec=96422`, `TESTS_HELD files=73
  changed=0`, `TESTS_LONG held_back=0 included=17`**. No long test holds a pin that version 6 changed:
  nothing to re-pin. (Not yet in COMMANDS.md: section 9.1.)
- Items 2 and 3 DONE (documents only; no suite reads either file): the row of `03-route-graph` in the
  Phase 03 task log of docs/DEVELOPMENT_STATUS.md; docs/TESTING_GUIDE.md: a header note at the top and in
  the header of section 9, the dated time note at the end of the notes of section 1, one sentence in rule 5
  of section 5 (about 4 s of the 60 left), the list "Since task `03-route-graph`" after the table of 9.1,
  the paragraphs "The re-pin of task `03-route-graph`" with the table of all 44 old and new values at the
  end of 9.3 (all 44 new values checked against the pins in the five test files by a search), the fifth
  tool row of 9.6.
- **CHECKPOINT (session 8, supervisor message at 68% context). EXACT STATE:**
  - NO script and NO test changed in session 8. Changed in session 8: docs/DEVELOPMENT_STATUS.md (the row),
    docs/TESTING_GUIDE.md (the additions above), the evidence file progress_continuity.txt (written again
    by the tool, same content) and this file. No suite reads any of them (a search of tests/ for
    `res://docs/` finds ARCHITECTURE.md, TECHNICAL_PLAN.md and FLOW_SYSTEM.md only).
  - Review by reading, session 8 (the whole diff of the integrator, the step report, the tracker, the race
    step, RacerState, RaceSetup, the validator, RaceCourse; RouteGraph and RouteNetwork in full; the route
    filter of HazardField; `CourseRoute.profile_at`): **no defect found**.
  - DONE: the report tool again on the final code, `tools/dev/godot --headless -s
    res://tests/race/route_progress_report.gd --
    --out=res://development/autonomy/evidence/03-route-graph/progress_continuity.txt`: exit 0, 91 lines,
    `ROUTE_PROGRESS_SUMMARY routes=4 connectors=6 runs=4 changes=44 falls=8 merges=24 failed=0
    verdict=pass` (every line as in the run of session 6).
  - DONE: `tools/dev/import` exit 0 (`first_scan_filesystem` and `loading_editor_layout` DONE; no
    `SCRIPT ERROR:` or `Parse Error:` line).
  - (superseded by the end state below) NEXT was: the full default run, COMMANDS.md section 9, return.
- **SESSION 8 END STATE: THE TASK IS COMPLETE (returned status complete). Nothing is open.**
  - **Final default run, after every document edit: `tools/dev/run_tests` exit 0, `TESTS_SUMMARY
    suites=125 tests=911 failed=0`, `TESTS_DURATION run_msec=55569`, `TESTS_HELD files=73 changed=0`,
    `TESTS_LONG held_back=17`** (route suites: connectors 316, progress 974, skills 79, snapshots 348,
    validation 44, network 1 ms). `tools/dev/import` exit 0 before it. Before the task: 52095.
  - Long run of this session on the same code: exit 0, 928 tests, failed=0, run_msec=96422.
  - COMMANDS.md section 9 (9.1 to 9.3) is written and holds every run of session 8. After the final run
    only COMMANDS.md and this file were edited (no suite reads them).
  - The documents (DEVELOPMENT_STATUS row, TESTING_GUIDE section 1 note, KNOWN_ISSUES) name 55596, the
    default run of session 7 on the same code, as the time after the task; 55569 is its repeat.
  - If a later session is started all the same: verify with `tools/dev/import` and `tools/dev/run_tests`,
    change nothing, return complete. Commit message: `feat(race): add the route graph with forks, merges
    and drops to the simulation`.
