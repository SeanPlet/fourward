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
