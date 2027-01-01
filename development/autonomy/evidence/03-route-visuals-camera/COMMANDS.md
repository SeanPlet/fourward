# 03-route-visuals-camera: commands and outputs

## Session 1 (2027-01-01, claude-opus-5-5, effort max)

Reading session only: no file of the game, the tests or the documents was changed. The supervisor's checkpoint
at 67 % of the context arrived before any build step.

| # | Command | Outcome |
|---|---|---|
| 1 | `git log --oneline -20` | exit 0; HEAD `88965f9 feat(track): record the G1 route runs and add the route comparison tool` |

## Session 2 (2027-01-01, claude-opus-5-5, effort max)

### Baseline (before any change of this task)

| # | Command | Outcome |
|---|---|---|
| 2 | `git status --short` | only supervisor files and this task's handover/evidence changed |
| 3 | `tools/dev/import` | exit 0 |
| 4 | `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=146 tests=1049 failed=0`; `TESTS_DURATION run_msec=58959 since_engine_start_msec=59177`; hygiene `tests/hygiene/test_scripts.gd msec=4945` (KI-080, limit 5000 ms) |

### Probes (evidence only; no game or test file changed)

| # | Command | Outcome |
|---|---|---|
| 5 | `tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-visuals-camera/course_probe.gd` | exit 0; `PROBE valid=true problems=[]`; routes, knots, elevation, connectors (all four coincide in the world: `worst_m=0.0`, `angle_deg=0.0`), rails, transfer, previews, placements, launch, proxies (facts copied into the handover) |
| 6 | `tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-visuals-camera/cache_probe.gd` | exit 0; `segment_kit.gd ... cached_after_drop=true first_usec=735997 second_usec=8`; `case_times.gd ... cached_after_drop=true first_usec=29832 second_usec=6`: a script that an earlier suite loaded stays compiled, so the hygiene load test of a whole run pays only for scripts that no earlier suite loaded (KI-080) |
| 7 | `tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-visuals-camera/view_probe.gd` | exit 0; the unchanged camera on route_technical, route_safe, route_safe_cap at 60 ticks/s; output and reading in `view_probe_baseline.txt` (cuts at the 4 connectors, V7 outside on the S-curve, V2 y 0.363 on slopes, 0.520 on rails, x 0.341 on the 29.75 deg swing) |

### Build step 1: the trail of the follow camera across connectors (`scripts/camera/follow_camera_model.gd`)

| # | Command | Outcome |
|---|---|---|
| 8 | `tools/dev/run_tests -- --filter=camera` | exit 0; `TESTS_SUMMARY suites=11 tests=49 failed=0`, `engine_warnings=0`; the greybox camera suites (model, stable view, boost view, launch view, avoidance, camera capture with its pinned shots and its one cut k08) unchanged |
| 9 | `tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-visuals-camera/view_probe.gd` | exit 0; `cuts=0` in every window of the three runs (baseline: 1 cut at each of fork 190, merge 454, fork 544, merge 620 of route_technical); after merge 454 x 0.409..0.501 (was 0.390..0.500), after merge 620 y 0.574..0.747 (was 0.527..0.747); every other window as in the baseline (slopes, rails, S-curve still open) |

Not run after build step 1: the whole default run (`tools/dev/import`, `tools/dev/run_tests`); the next session runs it first.

## Session 3 (2027-01-01, claude-opus-5-5, effort max)

### Build step 1 checked in a whole run

| # | Command | Outcome |
|---|---|---|
| 10 | `tools/dev/import` | exit 0 |
| 11 | `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=146 tests=1049 failed=0`; `TESTS_DURATION run_msec=59587`; hygiene `msec=4993`; `TESTS_LONG held_back=21 included=0` |

### Build steps 2 and 3 (`scripts/camera/follow_camera_model.gd`): height at the racer, support, heading on curves

| # | Command | Outcome |
|---|---|---|
| 12 | `tools/dev/run_tests -- --filter=camera` | exit 0; `suites=11 tests=49 failed=0` after the height reference at the racer, the support and the first heading (chord from the camera's place) |
| 13 | `tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-visuals-camera/view_probe.gd` (camera on the arc, pure chord from the camera, look-ahead 25, 15, 35 m) | exit 0; cuts 0 in every window; slopes, ramps and the R04 drop in the band; still outside: rails head y 0.536 (snap at route 1 s 61.0, lift 0.43 of 0.8), route_safe main 400-454 y 0.535 / x 0.298, S-curve: 25 m x 0.243..0.831 (surface inside, 0.124), 15 m x 0.323..0.681 and surface -0.032 (42 frames), 35 m x 0.192..1.029 and surface -0.056 |
| 14 | same probe, heading = half racer bearing + half look-ahead bearing (25/0.5, 30/0.5, 25/0.6) | exit 0; S-curve x 0.354..0.683 / surface 0.025..0.031 or -0.031; main 428-454 y min 0.535 at 440.9 m with support 0 and lift 0: the outer lane of the 25 m swing lies 8.3 m from a camera placed on the centreline arc (computed: head y 0.532), so the placement, not the heading, was the cause |
| 15 | same probe after the placement behind the racer along the camera heading on a curved course and the rail goal in the air (`_rail_below`, RAIL_LEAD_M 6 m), variants (25 m, share 1.0), (25, 0.7), (20, 1.0) | exit 0; every window of route_technical (10), route_safe (7) and route_safe_cap (7) passes for all three variants: cuts 0, ground x 0.35..0.65 and y 0.55..0.85, rails y in the band, surface 10 to 80 m ahead inside (60 ticks/s, one frame per tick; the four frame sequences are the job of the test suite). Chosen: LOOK_AHEAD_M 25, LOOK_SHARE 1.0 |
| 16 | `tools/dev/run_tests -- --filter=camera` | exit 0; `suites=11 tests=49 failed=0` (greybox suites: model, stable view, boost view, launch view V3 rise <= half apex, avoidance, camera capture) |
| 17 | `tools/dev/run_tests -- --filter=test_route_camera` | first run 1 failure (the fork test bounded a frame by half a tick of travel; the pair that crosses a connector is drawn at its later state, so one frame moves one tick: 0.2 m; the second run still failed by 2e-5 m of sideways drift of the lateral spring toward the branch centreline). After splitting the bound into along (one tick) and across (0.05 m): exit 0, `tests=6 failed=0`, 75 ms |
| 18 | `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=147 tests=1055 failed=0`; `TESTS_DURATION run_msec=59849` (0.15 s under 60 s); hygiene `msec=5002`; `TESTS_HELD files=88 changed=0`; `engine_warnings=0` |

## Session 4 (2027-01-01, claude-opus-5-5, effort max)

### Baseline of the session (tree of session 3)

| # | Command | Outcome |
|---|---|---|
| 19 | `tools/dev/import` | exit 0 |
| 20 | `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=147 tests=1055 failed=0`; **`TESTS_DURATION run_msec=60447`** (0.45 s over the rule of 60 s, with no test changed since row 18); hygiene `msec=4958`; `TESTS_LONG held_back=21 included=0` |

### Room in the default run, and the pieces of a course with routes

Two whole-race tests of capture fixtures moved to the long run (`LONG_TESTS`, docs/TESTING_GUIDE.md section 5
rule 5, with the comment where the default run still shows the statement): `test_the_fixture_plays_one_script_on_the_real_screen_and_checks_every_shot`
of `tests/capture/test_race_capture.gd` (1389 ms in row 20) and `test_the_fixture_plays_its_races_on_the_real_screen_and_checks_every_frame`
of `tests/capture/test_camera_capture.gd` (1511 ms). New: `scripts/environment/route_pieces.gd` (class `RoutePieces`),
the pieces path of `scripts/environment/course_visuals.gd`, `tests/environment/test_route_visuals.gd`.

| # | Command | Outcome |
|---|---|---|
| 21 | `tools/dev/run_tests -- --filter=environment` | exit 1 before an import: `Parse Error: Identifier "RoutePieces" not declared in the current scope` (a new `class_name` is registered by the import) |
| 22 | `tools/dev/import` | exit 0; registers `RoutePieces` |
| 23 | `tools/dev/run_tests -- --filter=environment` | exit 0; `suites=2 tests=14 failed=0` (the greybox suites: the straight course is drawn as before) |
| 24 | `tools/dev/run_tests -- --filter=test_route_visuals` | first exit 1 (a line continuation without parentheses); then exit 1 with the Phase 03 course passing every check and the fixture course of `tests/race/route_kit.gd` failing the coincidence of its merges and its drop (4.0 m, 4.0 m, 2.0 m: its branches have no shape in the world, KI-074); after replacing it by a small course of data with a consistent drop (`_drop_course`): exit 0, `tests=3 failed=0`, 1028 ms (filtered: includes the first assembly of the Phase 03 course) |
| 25 | `tools/dev/run_tests` | exit 1: `tests/hygiene/test_scripts.gd` found 26 lines over 100 columns in the new and edited files (seen with `tools/dev/run_tests -- --filter=tests/hygiene`, row 26) |
| 26 | `tools/dev/run_tests -- --filter=tests/hygiene` | exit 1, 26 then (after a first round of fixes) 7 lines over 100 columns; the load test passed in both filtered runs (5247 and 5150 ms for the suite) |
| 27 | `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=148 tests=1056 failed=0`; **`TESTS_DURATION run_msec=58626`** (1.37 s under 60 s); `TESTS_LONG held_back=23 included=0`; hygiene `msec=4762`; `TESTS_HELD files=88 changed=0`; `engine_warnings=0`; `tests/environment/test_route_visuals.gd` 982 ms |

Not run in session 4: `tools/dev/run_tests -- --long` (the two moved tests are in it; the next session runs it
and keeps the output).

## Session 5 (2027-01-01, claude-opus-5-5, effort max)

### Baseline of the session (tree of session 4)

| # | Command | Outcome |
|---|---|---|
| 28 | `tools/dev/import` | exit 0 |
| 29 | `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=148 tests=1056 failed=0`; `TESTS_DURATION run_msec=59094`; `TESTS_LONG held_back=23 included=0`; hygiene `msec=4778`; `engine_warnings=0` |

### The course seam (`--course=phase03`) and the rendered runs of the Phase 03 course

`scripts/app/game_manager.gd` (argument `--course=greybox|phase03`, assembly of the Phase 03 course, run limit by
course), `scripts/app/app_context.gd` (`course_name`, `branch_previews`), `scripts/app/race_screen.gd` (the previews
to `CourseVisuals.build`), `scripts/app/scripted_race_runs.gd` (scripts by course, `RouteWays`, key `fork_ticks`).

| # | Command | Outcome |
|---|---|---|
| 30 | `tools/dev/run_tests -- --filter=tests/app/ --long` | exit 0; `TESTS_SUMMARY suites=5 tests=52 failed=0`; `TESTS_LONG held_back=0 included=1`: the long test plays `route_safe` and `route_technical` in the shell with `--course=phase03 --script-runs=2` (headless, driver advanced by the test) and both lines equal the headless pins of `tests/track_generation/test_route_runs.gd` at 60 ticks/s (finish 3594 fraction 0.5373123040162597 hash 2065c226dd4e67a6 samples 3e1bee605094b788; finish 3386 fraction 0.3637355731591779 hash 7b220ce95c8d8d35 samples 0d90838da1b35d2a), clean, `fork_ticks` 0 and 2. Filtered suite times: test_game_manager.gd 1803 ms (first compile of the track generation scripts in this process), test_scripted_race_runs.gd 2180 ms |

### The cost of drawing the Phase 03 course (`cost_probe.gd`, evidence only)

| # | Command | Outcome |
|---|---|---|
| 31 | `tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-visuals-camera/cost_probe.gd` | exit 0; `assemble_usec=6630` and `6956`, `pieces_usec=8224`/`8484`, **`visuals_usec=192099` and `141421`** (`CourseVisuals.build`) |
| 32 | same, with the parts | exit 0; `pieces=1200 solid=136`; `mesh_usec=129896`/`163320` (corners and triangles), `colliders_usec=756`/`767`: the cost is the 8 calls of `RaceCourse.to_world` per piece |
| 33 | same, after `RoutePieces.corners` takes the 2 frames of a piece once (same formula as `to_world`) | exit 0; `visuals_usec=75312` and `68441` |
| 34 | same, with the frames shared by every piece of one build (`known`) | exit 0; **`visuals_usec=57356` and `50483`** |
| 35 | `tools/dev/run_tests -- --filter=tests/environment/` | exit 0; `suites=3 tests=17 failed=0`; test_route_visuals.gd 798 ms (filtered; 1028 ms in row 24): every mesh vertex is still the corner computed in the suite |

### The route display of F3 (`scripts/debug/route_lines.gd`, `scripts/debug/collision_display.gd`)

| # | Command | Outcome |
|---|---|---|
| 36 | `tools/dev/import` | exit 0; registers `RouteLines` |
| 37 | `tools/dev/run_tests -- --filter=tests/debug/` | exit 0; `suites=2 tests=7 failed=0`; test_collision_display.gd 1062 ms (filtered) with the new test on the Phase 03 course |
| 38 | `tools/dev/run_tests` | exit 1: only `tests/hygiene/test_scripts.gd` (9 lines of the new code over 100 columns); `TESTS_SUMMARY suites=148 tests=1058 failed=1`; `TESTS_DURATION run_msec=59300` |

### The offscreen indicators of rivals on other routes and heights (`RaceScreen.marker_place`)

| # | Command | Outcome |
|---|---|---|
| 39 | `tools/dev/run_tests -- --filter=tests/app/test_game_manager` | exit 1: my check assumed that the first frame after a restore draws the state from before it; the driver draws the restored state as the earlier one (the screen was right: place at route 1 s 120.0, y 4.2 = deck 3.2 + 1.0) |
| 40 | same, after the check draws two ticks on route 1 and the rule across a connector is checked on two states of its own | exit 0; `tests=8 failed=0`; 1752 ms (filtered, with the first compile of the track generation scripts) |
| 41 | `tools/dev/run_tests` | exit 1: only `tests/hygiene/test_scripts.gd` (one comment line of `tests/app/test_game_manager.gd` with 101 columns); `TESTS_SUMMARY suites=148 tests=1058 failed=1`; `TESTS_INFO passed=1057 engine_warnings=0`; `TESTS_LONG held_back=24 included=0`; **`TESTS_DURATION run_msec=59085`** |
| 42 | `tools/dev/run_tests -- --filter=tests/hygiene/` (after re-wrapping that comment) | exit 0; `tests=7 failed=0` (suite 5181 ms filtered) |

Not run after row 42 in session 5: the whole default run on the final tree (the change after row 41 is the
re-wrap of one comment); the next session runs `tools/dev/import` and `tools/dev/run_tests` first.

## Session 6 (2027-01-01, claude-opus-5-5, effort max)

### Baseline of the session (tree of session 5)

| # | Command | Outcome |
|---|---|---|
| 43 | `tools/dev/import` | exit 0 |
| 44 | `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=148 tests=1058 failed=0`; `TESTS_INFO passed=1058 engine_warnings=0`; `TESTS_LONG held_back=24 included=0`; **`TESTS_DURATION run_msec=58810`**; hygiene `msec=4793` |

### The view suite of the Phase 03 course (`tests/camera/route_view_kit.gd`, `tests/camera/test_route_view.gd`)

| # | Command | Outcome |
|---|---|---|
| 45 | `tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-visuals-camera/fast_technical_probe.gd` | exit 0; the pilot of task 03-route-runs presses a clean technical race at 18 m/s (record 673 ms): at 60 and at 120 ticks/s `clean=true`, `finished=true`, `routes [0, 1, 0, 2, 0]`, grinds 4801, 5801, 5802 (transfer 5851), no hit, `run_problems=[]`, `technical_problems=[]`; at 60: finish tick 2414, hash 47803f483ce89024 (play 125 ms) |
| 46 | `tools/dev/run_tests -- --filter=test_route_view --long` (first run) | exit 1, 7 of 9 tests failed; suite 15651 ms. Findings: (1) **the camera stepped 0.6 to 1.4 m in one frame** 25 m before the end of each branch (the look-ahead point went from the branch centreline to the main centreline) and at each crossing (the start of the look chord jumped between the centrelines of the two routes), e.g. `route_technical, merge_454, 1/60 s: step of 1.322 m at 39.017 s (route 0, 454.15 m)`, `fork_544: 1.041 m (route 2, 0.14 m)`; `cut_frames` was 0 everywhere, so only the world measure found it; (2) my finish tick counted one tick late (3387 against the pin 3386); (3) my placement check demanded one cut frame, the rule of `test_stable_view.gd` is one drawn tick; (4) the V6 node check compared with another model instance |
| 47 | `tools/dev/run_tests -- --filter=test_route_view --long` (after `_route_point` and the chord whose both ends blend from the route before the connector, in `scripts/camera/follow_camera_model.gd`) | exit 1, 2 of 9 failed; every step, cut, band, surface, hazard, V3, boost/Overdrive and placement check passed; left: V4 at the crossings (0.054 to 0.237 m against 1/120 s: the crossing pair was drawn at its later state, so the drawn racer ran up to one tick ahead depending on the frame interval) and the V6 node check (0.000947 m) |
| 49 | `tools/dev/import` | exit 0; registers `FollowCameraModel` again |
| 50 | `tools/dev/run_tests` | exit 1: only `tests/hygiene/test_scripts.gd` (three lines of `tests/camera/route_view_kit.gd` over 100 columns); `TESTS_SUMMARY suites=149 tests=1061 failed=1`; `TESTS_INFO passed=1060 engine_warnings=0`; `TESTS_LONG held_back=30 included=0`; **`TESTS_DURATION run_msec=59747`** (0.25 s under 60 s, with the three default tests of the new suite) |
| 51 | `tools/dev/run_tests -- --filter=tests/hygiene/` (after re-wrapping the three lines) | exit 0; `tests=7 failed=0` (suite 5051 ms filtered) |
| 48 | `tools/dev/run_tests -- --filter=camera --long` (after the model carries the state before a connector into the coordinates of the new route, `_carried`, `_drop_of`, instead of drawing the later state) | exit 1, 63 of 64 passed: every greybox camera suite (model, stable view, boost view, launch view, avoidance, route camera, the camera capture with its pinned shots) and 8 of 9 route view tests; left one V4 replay: `route_technical, merge_620, irregular against 1/120 s: 0.0826 m (at 51.560 s) and 0.0000 degrees` (limit 0.05 m); route view suite 17411 ms |

## Session 7 (2027-01-01, claude-opus-5-5, effort max)

### Baseline of the session (tree of session 6)

| # | Command | Outcome |
|---|---|---|
| 52 | `tools/dev/import` | exit 0 |
| 53 | `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=149 tests=1061 failed=0`; `TESTS_INFO passed=1061 engine_warnings=0`; `TESTS_LONG held_back=30 included=0`; **`TESTS_DURATION run_msec=59396`**; hygiene `msec=4684` |

### V4 across a connector (`scripts/camera/follow_camera_model.gd`)

| # | Command | Outcome |
|---|---|---|
| 54 | `tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-visuals-camera/v4_probe.gd` | exit 0; 10 frames of the irregular replay of `merge_620` more than 0.03 m off the 1/120 s path, all across the route (x), 51.519 to 51.654 s, worst 0.0826 m. The first of them draws the pair (3090, 3091) after a frame that drew (3088, 3089): it **passed over the pair (3089 on route 2, 3090 on route 0) through the merge**. Cause: the model went through the connector at the moment of the frame before (a different moment in each frame sequence) and moved the target of its lateral spring by the whole shift of the lane map (3.3 m), so the target reached its new value, 0.7 of the lateral on main, 0.99 m away in the world, as a ramp over a frame of any length. Log: `logs/camera_long_session7.txt` |
| 55 | `tools/dev/run_tests -- --filter=camera --long` (after: `_cross` moves the target by `shift * lateral_follow_share`; a frame whose pair goes through a connector follows `previous` on the route before up to the tick boundary and crosses there, also at fraction 0; a frame that passed over that pair follows it first, `_skipped_connector`, `_last_current`) | exit 0; `TESTS_SUMMARY suites=13 tests=64 failed=0`; `TESTS_LONG held_back=0 included=7`; `engine_warnings=0`; every route view test of the long run passes (V1 to V7 on every window of the four lines at 12 and 18 m/s in the four frame sequences, boost/Overdrive, both placements, V6 with Jolt) and every greybox camera suite with the pinned camera capture shots; route view suite 17485 ms. Log: `logs/camera_long_session7.txt` |

### KI-067 and the capture fixture of the Phase 03 course

| # | Command | Outcome |
|---|---|---|
| 56 | `tools/dev/godot --headless -s res://tests/camera/launch_view_probe.gd` | exit 0; on the ramp of the marked launch of the greybox course the racer axis lies at `ramp_y=0.574..0.747`, equal to `flat_y`, in the four sequences at 12 and 18 m/s (band of V2: 0.55 to 0.85): KI-067 no longer occurs with the support rule of TD-063. Log: `logs/ki067_launch_view_probe_session7.txt` |
| 57 | `tools/dev/import` | exit 0; after the new `scripts/capture/route_capture.gd`, `scenes/capture/route_capture.tscn`, `tests/capture/test_route_capture.gd` |
| 58 | `tools/dev/run_tests -- --filter=test_route_capture --long` | exit 0; `TESTS_SUMMARY suites=1 tests=2 failed=0`; `TESTS_LONG held_back=0 included=1`; `engine_warnings=0`; suite 2451 ms: the headless fixture builds the shell with `--course=phase03`, plays `route_technical`, `route_safe` and the placement before the standing major blocker on the real screen, and every one of the 10 shots holds its drawn-state check (hit: 0 cuts; placement: exactly 1 cut); the refusals of wrong arguments hold. No rendered capture taken yet |

## Session 8 (2027-01-01, claude-opus-5-5, effort max)

### Baseline of the session (tree of session 7)

| # | Command | Outcome |
|---|---|---|
| 59 | `git status --short` | only this task's files and the supervisor files changed (the list of the task's new and edited files) |
| 60 | `tools/dev/import` | exit 0 |
| 61 | `tools/dev/run_tests` | exit 1: `TESTS_SUMMARY suites=150 tests=1062 failed=1`, `TESTS_INFO passed=1061 engine_warnings=0`, `TESTS_LONG held_back=31 included=0`, **`TESTS_DURATION run_msec=59451`**; hygiene suite 4641 ms (rank 1 of `TESTS_SLOWEST`) |
| 62 | `tools/dev/run_tests -- --filter=tests/hygiene/` | exit 1: `tests/capture/test_route_capture.gd:12 has 101 columns`; after re-wrapping that comment: exit 0, `tests=7 failed=0`, suite 5119 ms (filtered) |

### The captures of the Phase 03 course

| # | Command | Outcome |
|---|---|---|
| 63 | `tools/dev/capture res://scenes/capture/route_capture.tscn --resolution 1920x1080 -- --out-dir=res://development/autonomy/evidence/03-route-visuals-camera/captures --cmp-dir=res://development/autonomy/evidence/03-route-visuals-camera/comparisons --commit=88965f9+uncommitted` | exit 0, `saved=12 of=12 failed_checks=0` (`logs/route_capture_1920x1080.txt`). Opened: p01 shows the racer hidden by the blue overhead sign (KI-051), p08 its legs hidden by a blocker of the outer lane on the curve, and the bottom label covered the READY / COMBO line of the FLOW panel |
| 64 | (fixture changed: per-shot windows `first_tick` / `last_tick`, the clear-view test `_hiding_proxy`, the label at the top centre) `tools/dev/run_tests -- --filter=test_route_capture --long` | exit 0, `tests=2 failed=0`, suite 2492 ms |
| 65 | row 63 again (three sight points) | exit 0, 12/12; p01 tick 1049 still showed the lower half of the racer behind the sign; the test was widened to the centre and the eight corners of the racer box |
| 66 | row 63 again (final test) | exit 0, 12/12, `failed_checks=0`; p01 tick 1050 (first 1044), p08 3018 (first 3015), other ticks unchanged (`logs/route_capture_1920x1080_final.txt`); p01 and p08 opened: whole racer in view |
| 67 | row 63 with `--resolution 1280x720` | exit 0, 12/12, same ticks and measures (`logs/route_capture_1280x720.txt`) |
| 68 | row 63 with `--resolution 2560x1080` | exit 0, 12/12, same ticks; racer x narrower (p01 0.514..0.543), y and horizon equal |
| 69 | `tools/dev/ffmpeg -y -i <the ten 1280x720 captures> -filter_complex "...xstack=inputs=10:...,scale=1280:1800" -frames:v 1 -update 1 .../contact/contact_shots_1280x720.png` (first without `-update 1` and without the folder: exit 127, "Could not open file"; the folder was then made by writing `contact/README.md`) | exit 0; the same for 1920x1080, 2560x1080 (`scale=1600:1688`) and the four sheets of 1280x720 and 2560x1080 (`layout=0_0|w0_0|0_h0|w0_h0,scale=1600:-2`) |
| 70 | (the ultrawide files named `uw_...` by VRM 4.3) `tools/dev/run_tests -- --filter=test_route_capture --long` | exit 0, `tests=2 failed=0`, suite 2492 ms |
| 71 | row 68 again | exit 0, 12/12, the same lines with the files `uw_p0N_phase03_<state>_2560x1080.png` (`logs/route_capture_2560x1080.txt`); the ten files of row 68 are superseded (deletion requested in the report of the session); the contact sheet was made again from the `uw_` files |

### The rendered scripted runs

| # | Command | Outcome |
|---|---|---|
| 72 | `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --course=phase03 --script-runs=2 --out=res://development/autonomy/evidence/03-route-visuals-camera/rendered_phase03_runs.jsonl` | exit 0; `RACE_RUNS_SUMMARY races=2 clean=2 node_growth=0 dropped_ticks=0`; route_safe finish 3594, hash `2065c226dd4e67a6`, samples `3e1bee605094b788`; route_technical finish 3386, hash `7b220ce95c8d8d35`, samples `0d90838da1b35d2a`: both equal the headless pins (row 30) (`logs/rendered_phase03_runs.txt`) |
| 73 | `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/03-route-visuals-camera/rendered_greybox_runs.jsonl` (in the background: ten races of about 63 s) | **outcome not read in session 8** (the session ended at the supervisor's request while it ran). Read in session 9: the file held 4 lines only (`clean_01` to `clean_04`, each finish 3794, clean): the run had stopped with the session |

## Session 9 (2027-01-01, claude-opus-5-5, effort max)

| # | Command | Outcome |
|---|---|---|
| 74 | row 73 again, in the background | exit 0; `RACE_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60 nodes_first=254 nodes_most=254 node_growth=0 max_ticks_in_frame=3 dropped_ticks=0`; each of `clean_01` to `clean_10` finishes at tick 3794 (fraction 0.537312303970785), clean, `hashes_equal` true, and its final hash is in the pinned table of `tests/race/test_recorded_scripts.gd` (lines 56 to 60; Grep of the ten hashes, 10 matches) (`logs/rendered_greybox_runs.txt`, `rendered_greybox_runs.jsonl`) |
| 75 | `git diff --stat` and `git diff --stat -- docs/` | exit 0; the files of this task (no file outside its scope besides the supervisor's ledgers) |

Documents written in session 9 (no code or test changed): TD-063 in `docs/TECHNICAL_PLAN.md`; `docs/KNOWN_ISSUES.md`
(KI-067 and KI-074 moved to section E as resolved; section I row of KI-067; KI-075 and KI-077 updated);
`docs/ARCHITECTURE.md` (section 4.31 and section 5); `README.md` (three rows); `CAPTURES.md` (the final 1920x1080
page 8 sheet opened and described). Not run in session 9: `tools/dev/import`, `tools/dev/run_tests`.

## Session 10 (2027-01-01, claude-opus-5-5, effort max)

The summary lines of the default and long runs of this session are in `logs/run_tests_session10.txt` (runs A to E).

| # | Command | Outcome |
|---|---|---|
| 76 | `git status --short` | exit 0; only this task's files and the supervisor's files changed (the list of session 9) |
| 77 | `tools/dev/import` | exit 0 |
| 78 | `tools/dev/godot --headless --quit-after 120 -- --run=race --course=phase03` | exit 0; `SHELL_READY screen=race mode=local debug_tools=loaded tick_rate=60 course=metro_phase03`: the documented argument builds the shell on the Phase 03 course (the play command of `README.md` is the same without `--headless --quit-after 120`) |
| 79 | `tools/dev/run_tests` (run A) | exit 1: `tests/architecture/test_interface_document.gd::test_every_block_of_an_existing_class_equals_its_script`: the blocks of `RoutePieces` and `RouteLines` that session 9 wrote in `docs/ARCHITECTURE.md` section 4.31 abbreviated `make_piece`, typed the `known` of `corners` as a plain `Dictionary`, and lacked the public constants and `cuts`, `steps` and `across` (the summary lines were cut off in the display) |
| 80 | `tools/dev/run_tests -- --filter=tests/architecture/test_interface_document` | exit 1, `tests=6 failed=1`, the whole list of differences of row 79 |
| 81 | `tools/dev/run_tests -- --filter=tests/architecture/` (after both blocks list every public declaration of their scripts) | exit 0; `TESTS_SUMMARY suites=3 tests=33 failed=0`, `engine_warnings=0` |
| 82 | `tools/dev/run_tests` (run B) | exit 0; `TESTS_SUMMARY suites=150 tests=1062 failed=0`; `TESTS_INFO passed=1062 engine_warnings=0`; `TESTS_LONG held_back=31`; `TESTS_HELD files=89 changed=0`; **`TESTS_DURATION run_msec=62412`** (over 60 s); hygiene 4773 ms; `test_route_view.gd` 932 ms (3 tests) |
| 83 | `tools/dev/run_tests` (run C, same tree) | exit 0; the same counts; **`run_msec=65161`**; hygiene 4759 ms; many small suites about 100 ms slower than in run B (`test_latency_args.gd` 14 to 120 ms, `test_placeholder_racer_asset.gd` 6 to 120 ms), the heavy suites as in sessions 4 to 8: stalls of the machine; the sum of the suite times is about 60.0 s |
| 84 | `tools/dev/run_tests -- --filter=tests/camera/test_route_view` | exit 0; `tests=3 failed=0`; suite 952 ms; `TESTS_LONG held_back=6` |
| 85 | row 84 after `test_v2_v5_and_v7_hold_on_the_technical_line_at_12_mps_in_frames_of_one_60th` moved to `LONG_TESTS` (rule 5 of docs/TESTING_GUIDE.md section 5; the header of the suite says where the default run still shows its statement: the fixture courses of `tests/camera/test_route_camera.gd`) | exit 0; `tests=2 failed=0`; suite 620 ms; `TESTS_LONG held_back=7`: about 330 ms less |
| 86 | `tools/dev/run_tests` (run D, final tree) | exit 0; `TESTS_SUMMARY suites=150 tests=1061 failed=0`; `TESTS_INFO passed=1061 engine_warnings=0`; `TESTS_LONG held_back=32 included=0`; `TESTS_HELD files=89 changed=0`; **`TESTS_DURATION run_msec=59367`** (0.63 s under 60 s); hygiene 4664 ms; `test_route_view.gd` 594 ms, `test_route_visuals.gd` 653 ms, `test_collision_display.gd` 638 ms |
| 87 | `tools/dev/run_tests -- --long` (run E, final tree) | exit 0; `TESTS_SUMMARY suites=150 tests=1093 failed=0`; `TESTS_INFO passed=1093 engine_warnings=0`; `TESTS_LONG held_back=0 included=32`; `TESTS_HELD files=89 changed=0`; `TESTS_DURATION run_msec=128778`; `test_route_view.gd` 9 tests 17413 ms, `test_route_capture.gd` 2 tests 2162 ms, `test_scripted_race_runs.gd` 5 tests 2002 ms |

Documents written in session 10 after run D (no code or test changed after it): `docs/KNOWN_ISSUES.md` (KI-066 and
KI-080 rows of section C, the note of the task at the top, the row of section J), `docs/DEVELOPMENT_STATUS.md` (the
row of the task in the Phase 03 task log), `docs/TECHNICAL_PLAN.md` (TD-063 item 9: what the default run of the view
suite measures, after row 85), this file, `logs/run_tests_session10.txt`, the handover. Of these only
`docs/TECHNICAL_PLAN.md` is read by suites (`tests/data/`, `tests/project/test_project_settings.gd`); the suites that
read documents were run again:

| # | Command | Outcome |
|---|---|---|
| 88 | `tools/dev/run_tests -- --filter=tests/data/` | exit 0; `TESTS_SUMMARY suites=8 tests=57 failed=0`, `engine_warnings=0` |
| 89 | `tools/dev/run_tests -- --filter=tests/project/` | exit 0; `TESTS_SUMMARY suites=2 tests=10 failed=0` |
| 90 | `tools/dev/run_tests -- --filter=tests/flow/test_skill_opportunities` (reads `docs/FLOW_SYSTEM.md`, unchanged) | exit 0; `tests=5 failed=0` |
| 91 | `tools/dev/import` (final tree) | exit 0 |
| 92 | `tools/dev/run_tests` (run F, final tree) | exit 0; `TESTS_SUMMARY suites=150 tests=1061 failed=0`; `TESTS_INFO passed=1061 engine_warnings=0`; `TESTS_LONG held_back=32 included=0`; `TESTS_HELD files=89 changed=0`; **`TESTS_DURATION run_msec=59003`** (1.00 s under 60 s); hygiene 4660 ms |

After row 92 only documents that no suite reads changed (`docs/KNOWN_ISSUES.md`, `docs/DEVELOPMENT_STATUS.md`: the
times of run F), this file, the log and the handover.
