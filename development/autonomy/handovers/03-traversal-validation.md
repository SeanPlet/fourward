# Handover: 03-traversal-validation (session 1)

## Goal
First reachability checker in scripts/track_generation + default-run suites C1..C7 and I1..I7 (plan
docs/plans/PHASE_03.md 4.2 / 4.3, never changed) on the Phase 03 course and each of the eight templates alone,
at 60/120 ticks/s and 12/18 m/s; negative fixtures of I7 and C2; seeded fuzz C6 (>= 2,000 sequences per rate
in the tool); tool tests/track_generation/traversal_guards.gd -- --out=<file> [--inject=...] (JSONL + summary
verdict; inject a gate-skipping connector and an impossible row -> exit 1 naming the defect); replay of every
checker safe path in RaceSimulation; docs/TRACK_SEGMENT_GUIDE.md validation rules; run_msec < 60 s.
Evidence folder: development/autonomy/evidence/03-traversal-validation/ (COMMANDS.md, traversal_guards.jsonl,
traversal_guards_injected.jsonl).

## STATE AT THE 66 % CHECKPOINT OF SESSION 1 (the truth)
- **No file written yet except this handover.** Session 1 was spent reading and designing. Nothing run yet
  (not even tools/dev/import). Bash allows ONLY the tools/dev wrappers (wc/ls are denied): use Read/Grep/Glob.
- Last whole default run (previous task 03-segment-templates-fix1-1): `suites=140 tests=1025 failed=0`,
  `run_msec` 58752..59448 (rule 60000). **Room is only ~1 s**: new suites must be cheap AND time must be freed.

## Facts gathered (do not re-read)
- Tunables (resources/movement/movement_config.tres): base 12, cap 18, lane 2.2 m, lane change 0.16 s
  (10 ticks @60, 19 @120), queue cap 1, jump apex 1.5 m, air 0.6 s (36/72 ticks), slide 0.7 s (42/84),
  jump/slide buffer 0.1 s (6/12; buffer set to ticks+1), coyote 0.08 s (5/10), recoveries minor 0.35 major 1.2
  fall 1.5, protection 0.75, racer 0.6 x 0.6 x 1.8 (slide 0.7), ease 4/s, min accel 3 m/s^2, minor hit x0.5.
- MovementIntegrator.step_on_course(state, input, mult, tick, hazards, anchors, report, ground, grind) is the
  real movement+collision code (phases A..F in scripts/movement/movement_integrator.gd). Lane presses work in
  every mode except RECOVERING (and on rails only at a transfer); jump out of a slide == grounded jump; JUMP and
  JUMP_CONTEXT are one jump request in the movement; J+S in one tick = jump + buffered slide. Forward speed does
  not depend on lane/mode -> all hit-free baseline racers share one pace (s(t), v(t)) per path; rails cap 18
  (no effect); the only pace changes for baseline: the launch landing penalty x0.85 (LaunchJudge, FLOW layer,
  NOT in the integrator: lanes 1..3 of the R04 drop deck land on the eligible surface without a press) and
  route lengths (route 1 is 2.31 m shorter than the main stretch it replaces; shortcut 64 vs 76 m).
- Inputs (scripts/core/input_frame.gd): LANE_LEFT 1, LANE_RIGHT 2, JUMP 4, JUMP_CONTEXT 8, SLIDE 16,
  POWERSTEP 32 (Shift, held), BOOST 64 (E), ACTIVE_CARD 128. Baseline = {LEFT, RIGHT, JUMP, SLIDE} only.
- RaceSimulation (scripts/race/race_simulation.gd): setup(RaceSetup), step(inputs), copy_state_to,
  copy_racer_to(slot, RacerState), restore(bytes), snapshot; `_stage_anchors` per stage via
  RouteGraph.anchor_usable. Kit (tests/race/race_kit.gd): make_setup(rate, slots, base_speed), make_race,
  read_state/write_state (restore), skip_countdown, run_side_by_side(job, count) on WorkerThreadPool
  (~1.9x on this machine). Layer S (scripts/track_generation) may name only RefCounted/Resource/
  RandomNumberGenerator engine classes: NO WorkerThreadPool there (threads only in tests).
- tests/track_generation/segment_kit.gd: registry(), layout(), course() (CourseAssembly of the course, cached),
  alone(id), registry_with, copy_with_track, view_of, setup_on(course, rate) (4 slots), safe_option_failures.
  Course facts: main 700 m, finish 680, checkpoints 138/365/580; route 1 elevated 261.69 m (fork 190 main,
  merge 454), gate of route 1 at 173.85; route 2 shortcut 64 m (fork 544, merge 620), gate 24; 26 rows, 48
  proxies, 20 anchors (13/5/2), rails 4801 (58.85..108.85 r1), 5801 (140.85..180.85), 5802 (158.85..208.85),
  transfer 5851 at 164.85; technical fork transition 3871; drop deck 478..494, landing to 508; "M" 469.5..470.5
  lane 2. Rows per template in docs/TRACK_SEGMENT_GUIDE.md section 4. Closest rows: shortcut 20 `B.`, 29 `.B`,
  42 `G.` (9 m / 13 m); all others >= 18 m apart.
- Existing named reasons usable for I7/C2 fixtures: BranchPreview "the preview is too short" (I4);
  TrackAssembler.neighbour_problems "lane count mismatch"/"lane index mismatch"/"height mismatch"/"route
  mismatch"/"neighbour not allowed"; RouteGraph "connector %d leads into another stage" and "a gate missing on
  an active route"; RaceCourse "an anchor beyond a gate" (branch anchor at/beyond finish).
- tests/race/route_tour.gd = existing tick-by-tick judge with an independent stage observer (`_observe`), C2/C4/
  C7 checks, on the fixture course of tests/race/route_kit.gd; reuse its pattern for C6 (observer knows only
  gate positions: route 0 checkpoints+finish, branch gate_s per stage).
- Phase 02 E4: "on the whole course every run's total stays at or below the bound computed from its distinct
  opportunities" (find the existing bound helper in tests/flow before writing one: grep "bound" in tests/flow).

## Design decided (session 1)
Checker `TraversalChecker` (+ small helpers) in scripts/track_generation, using MovementIntegrator +
HazardField + RouteNetwork + RailField + GroundProfile of the course (the real code) with an explicit
documented model of the landing penalty, verified by the RaceSimulation replay.
1. Rows = proxies grouped by (route, row index); per route path the predecessor of each row (previous row on
   the path, the start grid, or a connector entry). "Line" L_P = first position where the body (half length
   0.3) is past the reach of row P; danger start D_R = where the swept front can first touch row R.
2. Commitment bounds: lateral C_lat = (1 + queue cap) x lane_change_ticks; vertical C_vert = jump_air_ticks +
   jump_buffer_ticks (a buffered re-jump); slides are dominated by a free state (jump out of a slide equals a
   grounded jump; the low volume lies inside the standing volume): document this argument and test it.
3. Case A (gap D_R - L_P >= bound x v x dt): every reachable state reaches "free in lane j" at L_P + bound
   without a hit, so check free(j) for every lane j of the route there (5/3/2 classes).
   Case B: add the forced states (airborne phases from jumps started at or before L_P that survive P, buffered
   re-jumps; mid-lane-change states if the lateral bound is exceeded). Skip vertical enumeration when every
   cell of R is free or a solid proxy from the ground taller than any reachable height (B, M).
   First row of a route from the start: the start-grid states (lanes of `start_lanes`, at rest).
4. Continuation search per class: small maneuver library (target lane x {none, jump at x, slide at x}),
   position-triggered, verified by stepping the integrator to the line after R; a plan counts only if it clears
   at PHASES = 3 sub-tick offsets of the start position (0, 1/3, 2/3 of one tick of travel) = the
   "conservative timing buffer" (03). Report the safe path (start state bytes, presses, end state).
5. I2 feasibility, I3 windows (rounded to ticks, >= 1 tick, opens in the reachable set, closes no later than
   the last safe initiation), I4 (BranchPreview rule, existing), I5 rails/connectors (entry reachable by a
   baseline jump from the reachable set, transfer reachable in its window, exits to a surface or a validated
   fall recovery, baseline alternative of every technical connector), I6 anchors (behind the progress served,
   never beyond the next gate, protected placement not hit again, continuation before the next row).
6. Default-run cost plan: the checker of all 9 courses x 4 configs <= ~1 s (memo of identical local row checks
   allowed if documented), the C checks by placed short runs (racer written by Kit.write_state before each gate,
   connector, gap and blocker) instead of full races, C6 default run small (full >= 2,000/rate in the tool),
   replay of safe paths batched 4 racers per RaceSimulation. Free time elsewhere in tests/**: candidates
   tests/movement/test_no_tunnelling.gd (4.25 s) and tests/race/test_race_determinism.gd /
   tests/flow/test_skilled_vs_safe.gd side by side with Kit.run_side_by_side (never drop a proof or a pin).
7. Tool tests/track_generation/traversal_guards.gd (extends SceneTree): `-- --out=<file>` JSONL lines per
   check + `{"summary": ..., "verdict": "pass"}`; `--inject=gate_skip_connector|impossible_row` -> exit 1 and
   the named defect; `--long`/full fuzz 2,000 per rate there; replays every course safe path in RaceSimulation.

## STATE AT THE END OF SESSION 1 (newer than everything above; THE TRUTH)
- WRITTEN: scripts/track_generation/traversal_checker.gd (`TraversalChecker`: rows from proxies, `_room_to`
  through connectors, Case A free starts / grid starts / Case B airborne starts, `_solve` with candidates
  target lane x {none, jump around the apex, slide 1..8 ticks before}, `_prove` at PHASES offsets with the
  real integrator, `paths`, `problems` "I1: route r row i at x m has no safe continuation ... from ...").
  tests/track_generation/traversal_cost.gd (measuring tool). Evidence COMMANDS.md section 1 (import exit 0;
  cost tool output). `tools/dev/import` ran clean after the checker (no .uid yet for traversal_cost.gd: run
  import again).
- MEASURED: 36 runs (course + 8 alone x 2 rates x 2 speeds) = 3628 ms; course 274/246/550/523 ms; ~10 us per
  integrator step; ~225 steps per class. ONE FINDING: F01 shortcut rows 20 `B.` / 29 `.B` (9 m) fail at 18 m/s
  at both rates from "lane 1 free at 27.10 m" (lateral bound = change + queued return after the line). Real
  under I1 (queued shifts are part of the baseline movement): FIX THE TEMPLATE.
- NOT yet done: everything else of the list below (no suite, no tool, no doc, no fixture).
- LAST COMMANDS OF SESSION 1 (after the last code edit): `tools/dev/run_tests -- --filter=architecture` exit 0
  `suites=3 tests=33 failed=0`; `-- --filter=hygiene` exit 0 `tests=7 failed=0` (COMMANDS.md 1.3). The
  architecture suite passes although `TraversalChecker` is not yet in `KNOWN_SIMULATION_SCRIPTS`
  (tests/architecture/test_layer_rules.gd) nor in `IMPLEMENTED` (test_interface_document.gd) + ARCH 4.x:
  add both when its public interface is final. Returned `partial` on the supervisor's wrap-up at 76 %.

## SESSION 2 PROGRESS (newest first; THE TRUTH)
- Baseline whole run at session-2 start (before any session-2 edit except F01): `suites=140 tests=1025
  failed=0 run_msec=59296`. Slowest: no_tunnelling 4335, hygiene 4143, recorded_scripts 3300.
- F01 FIXED: tests/track_generation/segment_table.gd shortcut rows [20, 31, 42] (was 29); data files rewritten
  by `tools/dev/godot --headless -s res://tests/track_generation/write_segments.gd` (exit 0, failures=0, new
  fingerprint 30639968b1b5ace7, old 619fb0472b439a79; re-pinned in test_course_assembly.gd COURSE_FINGERPRINT).
  Cost tool after the fix: problems=0 in all 36 runs, total 3990 ms.
- DECIDED: the checker must step exactly like RaceSimulation: integrator WITH course.build_rail_field() and a
  GrindState per probe when the course has rails or technical connectors (else probes diverge near R02/R03
  rails); events that leave a racer non-free besides rows (rail ends, launch lips + landing penalty, drops)
  get settle lines computed by stepping the real code.

## EXACT NEXT ACTION (session 2, replaces the old list below where they differ)
1. Fix F01: in tests/track_generation/segment_table.gd move the shortcut row 29 `.B` to 31 m (check: gate 24,
   anchors 4/34 lane 0 clear by 1 m, gap 42 served by anchor 34 with no proxy between); run
   `tools/dev/godot --headless -s res://tests/track_generation/write_segments.gd` (prints the new fingerprint),
   then the cost tool again (expect problems=0), then re-pin tests/track_generation/test_course_assembly.gd
   (fingerprint) / test_phase03_course.gd / test_segment_safe_options.gd counts if they name the row, and the
   guide sections 4 (F01) and 9 (rule 10: the room needed by the checker = (1 + queue cap + lane changes
   needed) x 0.16 s x 18 m/s + body + one tick; the old 6.36 m is not enough).
2. Speed up the checker (target: all 36 runs <= ~0.8 s, or <= ~1.5 s run side by side in the suite):
   (a) generate the airborne starts from ONE stepped jump (snapshot per tick) instead of `_jumped` per class
   (F01 18 m/s 120 Hz has 33881 steps); (b) MAX_LEAD_SECONDS 1.2 -> ~0.9 if no new findings; (c) skip idle
   stretches of a free racer only if it stays sound (else not); (d) in the suites run the 36 checker runs side
   by side with Kit.run_side_by_side (tests may use WorkerThreadPool; layer S may not); (e) memo of identical
   local proofs between the course and the templates alone only with a documented exact key.
3. Then the list below (suites, tool, fixtures, docs, ARCH, TD-061, time cuts elsewhere, run_msec).

## OLDER NEXT ACTION (session 1 plan; steps 2+ still open)
1. `tools/dev/import` and `tools/dev/run_tests` once (baseline run_msec; record in COMMANDS.md section 1).
2. Grep tests/flow for the E4 FLOW bound helper and tests/race/test_route_validation.gd test names (fixtures
   already there for C2), then write scripts/track_generation/traversal_checker.gd (+ row/report helpers) by the
   design above, with a measuring tool first (cost per checker run per config).
3. Suites under tests/track_generation/: test_traversal_reachability.gd (I1, I2, I3), test_traversal_routes.gd
   (I4, I5, I6), test_traversal_fixtures.gd (I7 + C2 negatives), test_checkpoint_guards.gd (C1..C5, C7),
   test_checkpoint_fuzz.gd (C6 small); then the tool, the evidence, the guide, ARCH 4.x blocks for every new
   class (tests/architecture/test_interface_document.gd IMPLEMENTED + KNOWN_SIMULATION_SCRIPTS of
   test_layer_rules.gd), TD entry (next free TD-061, KI-078), DEVELOPMENT_STATUS row, KNOWN_ISSUES.
