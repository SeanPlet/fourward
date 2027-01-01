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
