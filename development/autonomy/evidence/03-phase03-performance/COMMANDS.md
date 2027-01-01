# COMMANDS: 03-phase03-performance (Phase 03 performance on exported builds, gate criterion G6)

Short names: **EV3** `development/autonomy/evidence/02-phase02-performance` (R1 to R14, its section 7); **EVF1**
`development/autonomy/evidence/02-phase02-performance-fix1-1` (R16 to R20, its section 3; R21, its section 12);
**EVF2** `development/autonomy/evidence/02-phase02-performance-fix1-2` (R22, its section 6.2; S = 0.496 ms, its
section 6.1). Every command below was run from the repository root, one per tool call.

## 1. Session 1 (2027-01-01): reading, and KI-064 (no export, no measured run)

### 1.1 KI-064: the Phase 01 race of the corridor and the cost mode take the FLOW data file

Changed (nothing else of the Phase 01 tree):

- `resources/benchmark/stress_race.tres` (the Phase 01 race of `stress_representative`): `flow =
  res://resources/flow/flow_config.tres` (was null: the defaults of `FlowConfig`, which equal the data file value
  for value by `tests/data/test_flow_defaults.gd`).
- `scripts/benchmark/latency_cost.gd`: `FLOW_CONFIG_PATH` and `_setup.flow = load(FLOW_CONFIG_PATH)`, with a
  problem named when it does not load and the `problems()` of the file.
- `tests/benchmark/test_bench_flow_corridor.gd`: the check that the Phase 01 race keeps null is replaced by a check
  that it takes the data file, and that the cost mode names the data file.

$ tools/dev/import

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[ DONE ] first_scan_filesystem
[   0% ] update_scripts_classes | LatencyCost
[ DONE ] update_scripts_classes
[ DONE ] loading_editor_layout
```

Exit 0; no `SCRIPT ERROR` or `Parse Error` line.

$ tools/dev/run_tests -- --filter=tests/benchmark

```
TEST_SUITE res://tests/benchmark/test_bench_flow_corridor.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stress_corridor.gd tests=13 failed=0 skipped=0
TESTS_LONG held_back=1 included=0
TESTS_DURATION run_msec=12410 since_engine_start_msec=12612
TESTS_INFO passed=115 skipped=0 engine_warnings=0 filter=tests/benchmark
TESTS_SUMMARY suites=14 tests=115 failed=0
```

Exit 0 (14 suites, 115 tests, failed 0). Whether the state hash of the Phase 01 race is unchanged by the data file
is not shown by this run (the suite checks that two runs give the same hash). It is to be checked before the
export by a probe that steps the Phase 01 race with `flow` null and with the data file side by side and compares the
state hashes of every tick (the hashes recorded in Phase 01 and 02 do not apply: the race state of Phase 03 has
another layout). The probe `probe_ki064.gd` of this folder:

$ tools/dev/godot --headless -s res://development/autonomy/evidence/03-phase03-performance/probe_ki064.gd

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

KI064_PROBE flow_file=res://resources/flow/flow_config.tres ticks=6600 first_difference_tick=-1 hash_file=76367dbc078f26ac hash_null=76367dbc078f26ac
```

Exit 0: in all 6600 ticks (the limit of the race) the state hashes of the two races are equal, so the Phase 01 race
behaves the same with the data file as with the defaults; KI-064 changes nothing that a run of the Phase 01
composition measures except the record `flow.tunables` (now the path of the data file instead of "defaults of
FlowConfig").

### 1.2 Session 2 (2027-01-01): the default run before any test of this task

The tree is the one of section 1.1 (the KI-064 change and its one changed check; no test added).

$ tools/dev/run_tests

```
TESTS_LONG held_back=33 included=0
TESTS_DURATION run_msec=60496 since_engine_start_msec=60717
TESTS_INFO passed=1077 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=154 tests=1077 failed=0
```

Exit 0 (154 suites, 1077 tests, failed 0), but `run_msec=60496`: 0.50 s over the rule of 60 s before this task
adds a test (KI-066: 59250 and 59753 on the final code of `03-traversal-audio-cues`). The suites of the scope of this
task took (ms): `tests/benchmark` 28 + 68 + 15 + 683 + 13 + 117 + 19 + 592 + 32 + 1096 + 172 + 14 + 28 + 22 = 2899;
`tests/environment` 118 + 162 + 299 = 579; `tests/racers` 6 + 313 + 361 + 1 + 9 + 8 = 698. The largest suite outside the
scope is `tests/hygiene/test_scripts.gd` (4876 ms; it reads every script, so a new script costs it time). This task
therefore makes room inside its scope before the final runs (section 1.3 and later).

### 1.3 Session 2: design probe and the harness in the layout MERGED (KI-071)

`probe_flow_timeline.gd` of this folder (a design probe, no measurement) played `stress_flow_race.tres` headless:

$ tools/dev/godot --headless -s res://development/autonomy/evidence/03-phase03-performance/probe_flow_timeline.gd

Exit 0 (a first call with a wrong field name, `event.tag`, stopped with a SCRIPT ERROR and hung until its 300 s
timeout; fixed to `context_tags`). It showed: the four racers run in lockstep (same s, lane and meter every second);
all racers together first show the cap of each FLOW part at ticks 544 (unlit pips) to 1087 (accent), the Overdrive
starts at tick 1069 (s 260 m); every part is at its cap for hundreds of frames inside ticks 300 to 1500
(`CAP part=SparksTier1 drawable_all=96 first_tick_at_cap=558 ... Accent drawable_all=80 first_tick_at_cap=1087
window_max=80 frames_at_cap_in_window=753`; `GrindSparks ... window_max=0`: no rail). So the Phase 03 items of the
new preset are placed after s 265 m (design notes in the handover).

Harness changed (no run measured): `scripts/benchmark/bench_stress_actors.gd` builds the FLOW effects in the layout
`MERGED` of the race screen (three multimeshes per racer) and counts the nine parts of Phase 02 and `GrindSparks`
with `RacerEffects.get_drawn_count`; instances per part come from the caps of the tunables (`part_cap`; the three
spark tiers share one pool); the record adds `layout`, `multimeshes_per_racer`, `instances` (made, three multimeshes
per racer), `instances_at_build`, `instances_of_parts`; `--phase02-off`/`--phase02-toggle` hide the merged nodes
("Sparks", "Pips", "Streaks"). `scripts/benchmark/bench_args.gd` refuses toggling the trail or the accent while the
other is hidden (they share "Streaks"). `tests/benchmark/test_bench_flow_corridor.gd` checks the merged record (16
nodes, drawable 96, 96, 96, 4, 8, 12, 12, 80, 80, 64).

$ tools/dev/import — exit 0, no `SCRIPT ERROR` or `Parse Error` line (`update_scripts_classes | BenchArgs`,
`BenchStressActors`).

$ tools/dev/run_tests -- --filter=tests/benchmark

```
TEST_SUITE res://tests/benchmark/test_bench_flow_corridor.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_flow_corridor.gd msec=539
TESTS_DURATION run_msec=12405 since_engine_start_msec=12600
TESTS_INFO passed=115 skipped=0 engine_warnings=0 filter=tests/benchmark
TESTS_SUMMARY suites=14 tests=115 failed=0
```

Exit 0. The full default run was not repeated after this change (next session).

### 1.4 Session 3 (2027-01-01): the full default run after the change of section 1.3

$ tools/dev/run_tests

```
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://scripts/benchmark/bench_stress_actors.gd:849 has 102 columns (limit 100, a tab counts as 4)
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=1 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_stress_corridor.gd msec=1112
TESTS_DURATION run_msec=60203 since_engine_start_msec=60434
TESTS_INFO passed=1076 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=154 tests=1077 failed=1
```

Exit 1: one comment line of section 1.3 was 102 columns wide; it is rewrapped (no code changed). `run_msec=60203` is
over the rule of 60 s again, so the time is to be saved inside the scope of this task before the final runs.

Design finding (no run): the three train cars of the corridor (cells `T` in lane 4, rows 109, 128 and 147, schedule
`delta_s` 600 m) reach from 100 m to 756 m, and `RouteGraph.clearance_problems` keeps every connector end 1 m from
every reach on its route whatever the lane, so the fork and the merge of the new course lie before 99 m: the fork at
56.5 m (the slides of row 70 start their spans at 57.8 m) and the merge before 95.5 m (the dodge of row 109 starts
at 96.5 m). The design of the course follows from that (handover, "DESIGN CORRECTION").

### 1.5 Session 3: the recorder of the traversal course written (not run), the checks

Written: `scripts/benchmark/tools/record_stress_traversal.gd` (the course, its opportunity set and the four scripts;
not run yet), `resources/benchmark/stress_traversal_effects.tres` (the values of `stress_racer_effects.tres` with
`grind_spark_rate_hz = 100.0`, so that the grind-spark pool of 16 fills; caps unchanged). No export, no measured run.

$ tools/dev/run_tests -- --filter=tests/hygiene (three runs)

```
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_every_script_loads_without_an_error -- took 5099 ms, over its limit of 5000 ms
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_every_script_loads_without_an_error -- took 5116 ms, over its limit of 5000 ms
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_every_script_loads_without_an_error -- took 5053 ms, over its limit of 5000 ms
TESTS_SUMMARY suites=1 tests=7 failed=1
```

Exit 1 each time, only by the time limit of the load test (the other six passed; the column test passes after the
fix of section 1.4). The first two runs had the recorder in `tests/benchmark/`; the third had there only a four-line
stub, the recorder being moved to `scripts/benchmark/tools/` (a `.gdignore` folder that the scan skips): 5053 ms
without the recorder, so the filtered (cold) run exceeds the limit without this task's file. In the full default run
of section 1.4 the whole hygiene suite took 4784 ms and this test passed; the full run was not repeated this session.

$ tools/dev/import — exit 0, no `SCRIPT ERROR` or `Parse Error` line.

### 1.6 Session 4 (2027-01-01): the recorder run, the harness check of the traversal items (no export)

$ tools/dev/godot --headless -s res://scripts/benchmark/tools/record_stress_traversal.gd

Third call exit 0, `RECORD_SUMMARY scripts=4 failed=0` (full output: `record_stress_traversal.log` of this folder;
the first call stopped at the set-up by transfer 932, fixed by rail 912 ending at 91 m; the second judged the fork
tick of the branch pair by the raw checker, fixed by `ScriptedRaceRuns.RouteWays.judge`). Written:
`resources/maps/stress_traversal/stress_traversal_course.tres` and `_opportunities.tres`,
`resources/maps/stress_scripts/stress_traversal_0.tres` to `_3.tres`; then `resources/benchmark/stress_traversal_race.tres`
(with one `BranchPreview`, marker 26.9 m) and `preset_stress_traversal.tres`; `BenchStressRace.previews`; the new
`scripts/benchmark/bench_traversal_check.gd` and the records `phase03_check` and `phase03_additions`.

$ tools/dev/import — exit 0 (twice), no `SCRIPT ERROR` or `Parse Error` line.

Diagnostic run with the editor binary (no campaign run; it judges nothing):

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=stress_traversal --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=probe_traversal_editor --out=res://development/autonomy/evidence/03-phase03-performance/probe/probe_traversal_editor.json

```
BENCH_RESULT valid=true label=probe_traversal_editor preset=stress_traversal layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=8164 mean_ms=2.4498 median_ms=2.323 p95_ms=3.46 p99_ms=4.038 max_ms=7.371 low1_fps=214.65 hitch33=0 hitch50=0 cpu_ms=0.5581 gpu_ms=0.8751 draw_calls=285.0 primitives=69704.0 hash=7325931286cb out=res://development/autonomy/evidence/03-phase03-performance/probe/probe_traversal_editor.json
```

Its `phase03_check`: route split (843 measured frames two and two), four grinding (507), lean (577 frames all four
leaning, target 16 deg for every racer, drawn roll at most 14.656 deg), the ten effect parts at their caps, the
callouts GRIND 779 / RAIL TRANSFER 467 / ROUTE TRANSITION 434 frames, hold; `pieces_in_view` failed only by the
start line of route 0 (behind the camera; the check now judges the batches of the traversal items alone). The
preview arrows are in view in 5 measured frames. **Finding:** the course has no `dividers` batch:
`RoutePieces._add_connectors` draws no divider for a narrow branch (2 lanes or fewer: walls instead), so the
branch is to get 3 lanes before the rules and the export (handover, next action).

### 1.7 Session 5 (2027-01-01): the branch of three lanes, the census of the additions (no export)

Course changed so that the fork and the merge have dividers: the fork takes lanes 1 to 3 of route 0 into a branch of
three lanes (the merge takes them back into lanes 1 to 3), the branch curves to the right and rises to 3.6 m (its deck
bottom, 3.3 m, lies above the top of the overhead signs of route 0, 3.0 m), the preview marker stands at 29.5 m (rule
I4 allows at most 29.86 m), the route-0 pair grinds in lanes 0 and 1 (rails 911 lane 0 58 to 92 m, 912 lane 1 72 to 91
m), the branch pair changes into lane 2 at 42 m and into lane 0 after the merge.

$ tools/dev/godot --headless -s res://scripts/benchmark/tools/record_stress_traversal.gd

First call exit 0, `RECORD_SUMMARY scripts=4 failed=0` (`record_stress_traversal.log`: `problems=[]
preview_problems=[] world_gap_m=0.000000 preview_seconds=1.3400`, every racer clean at 60 and 120 ticks per second with
equal repeat hashes, all ten effect parts at their caps). The recorder was then split, because the tool folder holds
entry scripts of fewer than 40 lines only (TD-025; `test_the_tool_entry_scripts_follow_the_script_conventions` failed
on it; `mv` of the file was denied by the permission rules): its logic is the kit `tests/benchmark/record_stress_traversal.gd`
(`run()` returns the number of failures) and `scripts/benchmark/tools/record_stress_traversal.gd` is a 13-line entry
that runs it; the test lists the entry among the tool scripts and applies every rule to it. The same command again:
exit 0, the same output line for line (same entries, hashes and effect counts).

`BenchTraversalCheck.REQUIRED_BATCHES`: dividers, supports, rails, rail posts and transfer cues must each be in view in
a measured frame (record key `required_batches_never_in_view`). `phase03_additions.route_pieces` now counts only the
batches of the traversal items; the seven batches of route 0 drawn as pieces (they replace the boxes of a course
without pieces) and the colliders of the track are recorded beside it, not in `total`.

$ tools/dev/import — exit 0 (three times this session), no `SCRIPT ERROR` or `Parse Error` line.

Diagnostic run with the editor binary (no campaign run; it judges nothing), the command of section 1.6 with
`--label=probe_traversal_editor_s5 --out=res://development/autonomy/evidence/03-phase03-performance/probe/probe_traversal_editor_s5.json`:

```
BENCH_RESULT valid=true label=probe_traversal_editor_s5 preset=stress_traversal layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=8396 mean_ms=2.3821 median_ms=2.271 p95_ms=3.36 p99_ms=3.822 max_ms=7.262 low1_fps=235.53 hitch33=0 hitch50=0 cpu_ms=0.5430 gpu_ms=0.8749 draw_calls=284.0 primitives=71308.0 hash=7325931286cb out=res://development/autonomy/evidence/03-phase03-performance/probe/probe_traversal_editor_s5.json
```

Its `phase03_check` holds: dividers 1680, supports 1574, rails 1600, rail posts 1549 and transfer cues 1484 measured
frames in view, a preview arrow in 69; two and two racers in 874 frames, all four grinding in 531, all four leaning in
604 (target 16 deg for each racer); ten effect parts at their caps; callouts GRIND 794, RAIL TRANSFER 470, ROUTE
TRANSITION 462 frames, three rows in 324; the draft indicator in 2030; every traversal cue played. Seen for the rules:
`phase02_additions.hud_layer.nodes` reads 100 against the Phase 02 limit of 96 (the draft indicator of
`03-traversal-feedback`, 4 nodes, is in the HUD of every preset), `nodes.count.max` 565.

$ tools/dev/run_tests -- --filter=tests/benchmark

```
TEST_FAIL res://tests/benchmark/test_bench_tools.gd::test_the_tool_entry_scripts_follow_the_script_conventions -- scripts in the tool folder: expected <["compare_results.gd", "index_results.gd"]> (PackedStringArray) but got <["compare_results.gd", "index_results.gd", "record_stress_traversal.gd"]> (PackedStringArray)
TESTS_SUMMARY suites=14 tests=115 failed=1
```

Exit 1 before the split above; after it:

```
TEST_SUITE_TIME res://tests/benchmark/test_bench_tools.gd msec=321
TESTS_DURATION run_msec=12592 since_engine_start_msec=12797
TESTS_INFO passed=115 skipped=0 engine_warnings=0 filter=tests/benchmark
TESTS_SUMMARY suites=14 tests=115 failed=0
```

Exit 0. `test_bench_tools.gd` took 321 ms (186 ms before: it now compiles the recorder kit); the full default run
was not made this session.

### 1.8 Session 6 (2027-01-01): the census of the colliders, materials and voices, the arrows item (no export)

Diagnostic runs with the editor binary (no campaign run; they judge nothing), the command of section 1.6 with the
labels below (`--out=res://development/autonomy/evidence/03-phase03-performance/probe/<label>.json`):

```
BENCH_RESULT valid=true label=probe_traversal_editor_s6 preset=stress_traversal ... frames=8292 mean_ms=2.4123 p99_ms=3.942 draw_calls=284.0 primitives=71306.0 hash=7325931286cb
BENCH_RESULT valid=true label=probe_traversal_editor_s6b preset=stress_traversal ... frames=8340 mean_ms=2.3982 p99_ms=4.003 draw_calls=284.0 primitives=71308.0 hash=7325931286cb
BENCH_RESULT valid=true label=probe_traversal_l1_s6 preset=stress_traversal layers=track ... frames=21453 p99_ms=1.37 draw_calls=65.0 hash=960cf2fbadff
BENCH_RESULT valid=true label=probe_traversal_l1_s6b preset=stress_traversal layers=track ... frames=21599 p99_ms=1.322 draw_calls=65.0 hash=960cf2fbadff
```

(`_l1_` = `--layers=track --simulation=off --hud=off --flow-fx=off --audio=off`.) Findings and changes, all
before the rules below:

1. `probe_traversal_editor_s6`: the census of section 1.7 holds (`route_pieces` 5 nodes, `total` 14), but
   `colliders.collision_shapes` reads 37 against the Phase 01 limit of 12: the camera colliders of the solid
   pieces (TD-063), which the census did not count. `phase03_additions_record(root)` now counts
   `traversal_colliders` (the colliders of the solid pieces of the traversal batches and of every route but 0),
   `route_0_colliders` beside it (the gates of route 0, in place of the gate boxes of a course without pieces),
   `scene_new` (the meshes and materials of the corridor that only the additions use: the census of the corridor
   less that of the corridor without the addition nodes; `BenchCensus.count_all(roots, skipped)`) and
   `colliders_matched`. `probe_traversal_editor_s6b`: `traversal_colliders` 25 shapes, `route_0_colliders` 9,
   `colliders_matched` true, `total` 39 nodes, 10 surfaces, 25 shapes, `scene_new` 7 meshes and 7 materials
   (37 − 25 = 12).
2. The record `phase03_additions` is now in every result of the corridor: on a course without rails or branches
   it holds the draft indicator (in the HUD of every race) and the grind-spark instances (made in the "Sparks"
   multimesh of every FLOW race), so that a row of the Phase 02 file that they raise is accounted for from the
   same result (`phase02_additions.hud_layer.nodes` reads 100 against 96, of which 4 are the indicator).
3. `probe_traversal_l1_s6`: without the simulation no preview arrow is in view in the measured interval (0
   frames; the stand-ins run at 18 m/s from the end of the countdown, so their camera is past the marker at
   29.5 m when the interval begins), and `pieces_in_view` failed by that alone. The check now has an item of its
   own, `preview_arrows_in_view`, that applies with the track and the simulation; `probe_traversal_l1_s6b`:
   `holds` true.
4. `audio.voices_max_without_phase03_cues` (new): the most voices at once that played no cue of Phase 03
   (`BenchTraversalCheck.CUES`), so that the row `audio.voices_max` of the Phase 02 file can be judged on the cues
   of Phase 02 alone.

$ tools/dev/import — exit 0 (three times), no `SCRIPT ERROR` or `Parse Error` line.

$ tools/dev/run_tests -- --filter=tests/benchmark

```
TEST_SUITE_TIME res://tests/benchmark/test_bench_stress_corridor.gd msec=1334
TESTS_DURATION run_msec=12514 since_engine_start_msec=12718
TESTS_INFO passed=115 skipped=0 engine_warnings=0 filter=tests/benchmark
TESTS_SUMMARY suites=14 tests=115 failed=0
```

Exit 0.

## 2. The rules of the campaign, written before its export and its first measured run

Written on 2027-01-01 in session 6, after section 1 and before any build of this task was exported and before
any run of it was measured (the editor-binary probes of section 1 measure nothing and enter no table). R1 to R14
(EV3 section 7), R16 to R20 (EVF1 section 3), R21 (EVF1 section 12) and R22 (EVF2 section 6.2) apply where a rule
below names them, with the builds, folders and configurations of this campaign. Nothing below changes a target, a
budget, a limit of the Phase 00, Phase 01 or Phase 02 budget files, a number of sections 1 to 9 of
`docs/PERFORMANCE_BUDGETS.md`, a count of the corridor, a preset of Phase 01 or 02, a statistic or a metric
definition, and no rule, limit, budget, target, statistic or count of this section is changed after a run of
this campaign, whatever its outcome.

**R23 The campaign.**
1. What is measured (09: "benchmark at maximum speed, on elevated branches and during four-player late-race
   effects"; `docs/plans/PHASE_03.md` section 7, G6): the preset `stress_traversal`
   (`resources/benchmark/preset_stress_traversal.tres`: every count of `stress_flow`; the race
   `resources/benchmark/stress_traversal_race.tres` on `resources/maps/stress_traversal/stress_traversal_course.tres`
   with the recorded scripts `stress_traversal_0` to `_3`: an elevated branch of three lanes on supports that
   rises to 3.6 m and curves, a fork and a merge with dividers, one branch preview with its arrows, two rails with
   a transfer on route 0 and two with a transfer on the branch, four racers at 18 m/s that split two and two over
   the routes, grind, transfer and draft; the FLOW effects in the layout `MERGED` with the grind sparks, the lean,
   the traversal callouts, the draft indicator and the traversal cues), beside the Phase 01 composition
   (`stress_representative`) and the Phase 02 composition (`stress_flow`) of this commit, whose presets are
   unchanged.
2. Builds: `builds/perf_phase03/perf_phase03.exe` (release) and `builds/perf_phase03_debug/perf_phase03_debug.exe`
   (debug; the labelled memory source of R10, KI-027), made with `tools/dev/export release "Windows Desktop"
   perf_phase03` and `tools/dev/export debug "Windows Desktop" perf_phase03_debug` from this tree after the last
   change of the harness, the game and their data and before the first measured run. Freeze: no file under
   `scripts/`, `scenes/`, `resources/` or `assets/` changes after the export, except the new budget file of R28,
   which no run reads; if one must, both builds are exported again, every run is repeated, and no run of the
   earlier builds enters a table. Tests, documents and the tools of this folder may change (no run uses them).
3. Conditions, runs and validity: R1 and R2 with these builds (1920x1080 windowed, VSync off, seed 20261222,
   profile `high`, density 1, render scale 1.0, warm-up 5 s and 20 s measured unless a configuration says
   otherwise; per configuration one cold run with `--clear-shader-cache`, then three warm runs; one process per
   tool call, never two at a time, and no other process of this task while a run is measured; label = file name =
   `<configuration>_<cold1|warm1|warm2|warm3>`; the number of a configuration is the nearest-rank median of its
   valid warm runs with the min–max spread; a run that is not valid keeps its file, is listed as not counted, and
   the configuration gets one more warm run; two failed runs stop a configuration, reported as not established).
4. Files: each run writes `--out=results/<label>.json` relative to its build (the capture
   `--capture=results/baseline.png`). `copy_results.gd` of this folder copies them byte for byte into `bench/`
   (release), `bench_debug/` (debug), `preflight/` and `captures/` of this folder;
   `scripts/benchmark/tools/index_results.gd` indexes `bench/` and `bench_debug/` (`bench/INDEX.md`);
   `check_runs.gd` of this folder checks every run by these rules and writes `tables.md` of this folder;
   `compare_batch.gd` of this folder runs the comparisons of R29 with the function of the comparison tool and
   writes its lines and exit statuses unchanged into `compare_results.log` of this folder.
5. Log: every measured run is logged once in section 3 of this file (`$ <command>` and its `BENCH_RESULT` line);
   the preflight runs (3 s, `results/preflight/`) check the builds only and enter no table.

**R24 Configurations and order.** Preset `stress_traversal` unless stated; common arguments `--quality=high
--seed=20261222 --warmup=5 --duration=20 --run-kind=<cold|warm> --label=<label> --out=results/<label>.json`,
engine flags `--resolution 1920x1080 --disable-vsync`:

| Configuration | Arguments beside the common ones | What it is |
|---|---|---|
| `baseline` | none (all seven layers; simulation, HUD, FLOW effects and cues on by the preset) | The traversal corridor: the baseline of entry 4; density 1 of the sweep at render scale 1.0 |
| `p01_composition` | `--preset=stress_representative` | The Phase 01 composition at this commit |
| `p02_composition` | `--preset=stress_flow` | The Phase 02 composition at this commit (its HUD holds the draft indicator, its FLOW effects the grind-spark instances; no rail, branch or draft) |
| `layers_1_track` to `layers_10_flow_fx` | the arguments of EV3 R4 for the same names | The layer steps on the traversal corridor |
| `quality_medium`, `quality_low`, `res_720p`, `density_1_scale2` | as EV3 R4 | Profiles, 1280x720, the render-scale 2.0 proxy |
| `density_<d>_scale1`, `density_<d>_scale2` | `--density=<d>`, with `--render-scale=2.0` for scale 2 (`0p5` for 0.5) | Sweep points |
| `d4_p01_composition` | `--preset=stress_representative --density=4` | R19 item 1 |
| `d4_layers_9_fx` | `--preset=stress_flow --density=4 --flow-fx=off --audio=off` | R19 item 1 |
| `d4_layers_10_flow_fx` | `--preset=stress_flow --density=4 --audio=off` | R19 item 1 |
| `d4_p02_composition` | `--preset=stress_flow --density=4` | The Phase 02 corridor at density 4: the row of the deferred item (`density_4_scale1` of EVF2), R30 |
| `races` | `--warmup=0 --duration=330` | A full race and five consecutive races (release) |
| `races_debug` | `--warmup=0 --duration=330`, on the debug build | The memory of the process per race (KI-027) |
| `races_d<bd>` | `--density=<bd> --warmup=0 --duration=330` | R28, at the budget density of R26 |

The third warm run of `baseline` adds `--capture=results/baseline.png` (taken after the measured interval).
Order: `baseline`, `p01_composition`, `p02_composition`, the ten layer configurations, `quality_medium`,
`quality_low`, `res_720p`, `density_1_scale2`, the sweep at render scale 2.0, the sweep at render scale 1.0,
`d4_p01_composition`, `d4_layers_9_fx`, `d4_layers_10_flow_fx`, `d4_p02_composition` (block 1); block 2 of R26;
`races`, `races_debug`; block 3 of R26 at the start of a later worker session; `races_d<bd>`; the step cost of
R11 (a) (`--out=<EV>/step_cost.log`). If no point is close, blocks 2 and 3 are empty and `races_d<bd>` follows
`races_debug`. The traversal race lasts about 3807 ticks (63.45 s; the finish ticks 3799 and 3807 of section 1.6
at 60 ticks per second) and starts again in place, so races 1 to 5 are complete in 330 s (checked per run,
`races.complete`).

**R25 What every run must show (R17, extended to Phase 03).**
1. The FLOW effects at their caps (R17): in every run with the FLOW effects on, each effect part is at its cap
   (`drawn_max_all_racers` equals `drawable_all_racers` and `measured_frames_at_cap_all_racers` is above 0): the
   nine parts of Phase 02 and `GrindSparks` on the traversal preset; the nine parts of Phase 02 on `stress_flow`,
   where no rail lets a grind spark be drawn (its `GrindSparks` is reported, not judged).
2. The Phase 03 items: in every run of the traversal preset `phase03_check.holds` is true, that is every item that
   the switches of the run turn on holds in its measured interval: `pieces_in_view` (track: dividers, supports,
   rails, rail posts and transfer cues, and every other traversal batch of the course, each in the view of the
   camera in a measured frame), `preview_arrows_in_view` (track and simulation: an arrow of the preview in view in
   a measured frame), `route_split` (simulation: two racers on route 0 and two off it in a measured frame),
   `four_grinding` (simulation: all four grinding in one measured frame, and a grind and a transfer of every
   racer in the interval), `lean` (simulation and racers: all four leaning at once, and the lean target of every
   racer at its cap of 16 degrees), `effects_at_cap` (FLOW effects and simulation: item 1), `callouts` (HUD and
   FLOW effects: GRIND, RAIL TRANSFER and ROUTE TRANSITION each shown, and all three rows full at once),
   `draft_indicator` (HUD and FLOW effects: shown in a measured frame, after a draft of the local racer) and
   `cues` (simulation and audio: `grind_start`, `grind_loop`, `rail_transfer`, `route_transition` and
   `draft_start` played in the interval). The **judged runs of the preset** are those of its configurations with
   every switch on (`baseline`, `quality_medium`, `quality_low`, `res_720p`, the sweep points, `races`,
   `races_debug`, `races_d<bd>`): in each of them every item applies, so every Phase 03 item and every FLOW
   effect is shown at its cap; a layer step is judged on what its switches turn on.
3. In every result of the traversal preset `phase03_additions.colliders_matched` is true.
4. If item 1, 2 or 3 fails in one run, the stress of the campaign is not established: the cause is found and fixed
   inside the scope, both builds are exported again and every run is repeated; no run of the failed campaign
   enters a table.

**R26 The limit, the profile, the reserved items, close points, the sweeps and the budget density.**
1. The limit in force: the unreserved share of 4.165 ms (R3; A-041, A-053). A configuration **stays inside** when
   the median of its warm p99 frame times is at most 4.165 ms.
2. R5 (recommended profile) and R6 (the reserved items: `baseline` − `layers_5_train` and the steps of R6 on the
   traversal corridor) as written.
3. Close points (R22 item 6, S = 0.496 ms of EVF2 section 6.1): a point judged by R27 items 1 to 3 (`baseline`,
   `p01_composition`, `p02_composition`, and every sweep point at density 4 or below at either render scale) is
   close when the median of its block-1 warm p99 values lies from 3.669 to 4.661 ms, both included. A close point
   gets six more warm runs and no cold run: block 2 (`_warm4` to `_warm6`) right after the block-1 runs of
   `d4_p02_composition`, block 3 (`_warm7` to `_warm9`) at the start of a later worker session of this task (a
   session with a higher number than the one that ran block 2). It stays inside when the median of all nine warm
   p99 values is at most 4.165 ms. A point that is not close is decided by its three warm runs. No run is dropped,
   replaced or repeated because of its result.
4. Sweeps (R7 with R22 item 7): on the recommended profile, on the traversal corridor with every item running,
   `--density` 0.5, 1, 2, 4, 8, 16, 32, 64, one cold and three warm runs per point; the density-1 points are
   `baseline` and `density_1_scale2`. At render scale 2.0 block 1 goes on past a close point as if it stayed inside
   and ends with the first point that does not stay inside by its three warm runs and is not close (above density
   4 no point is close), or after density 64; at render scale 1.0 it runs the same densities up to the last density
   run at render scale 2.0 and ends earlier at its own first such point. The **budget density** `<bd>` of the
   traversal corridor is the highest density at which this point and every lower point stay inside at both render
   scales, decided after block 3 (after block 1 if no point is close); a close point that does not stay inside
   caps it. Safety stops as R7 (two failed runs at a point; a run beyond the 10 min of its tool call; video memory
   above 8 GiB).

**R27 Regression and breach (R9 and R19 for Phase 03).** A breach is any one of:
1. `baseline` does not stay inside the limit;
2. `p01_composition` or `p02_composition` does not stay inside it;
3. a sweep point at density 4 or below (the budget density of Phase 01 and of Phase 02) does not stay inside it at
   either render scale: the Phase 03 items would have taken the scenery budget of Phase 01;
4. the median of `baseline` misses a number of 09 for the reference PC (mean frame time at most 8.33 ms, 1 % low at
   least 90 FPS);
5. a BREACH line of the Phase 01 file (R29 b) on a warm run of `p01_composition`, `p02_composition`, `baseline`,
   `density_4_scale1`, `d4_p01_composition` or `d4_p02_composition` that item 7 does not account for (a Phase 01
   quantity grew);
6. a BREACH line of the Phase 02 file (R29 d) on a warm run of `p02_composition`, `baseline`, `density_<bd>_scale1`,
   `density_<bd>_scale2`, `races`, `races_d<bd>` or `d4_p02_composition` that item 8 does not account for (a Phase
   02 quantity grew).
7. Accounting of a BREACH line of the Phase 01 file (accounted for means value − additions ≤ limit):
   a. census rows (`composition.*`, `colliders.*`, `nodes.count.max`): additions = `phase02_additions.total.<row>`
      + `phase03_additions.total.<row>` of the same result (for `composition.distinct_materials`
      `phase03_additions.scene_new.distinct_materials` instead of the Phase 03 total), and for `nodes.count.max`
      also the growth of the HUD layer of R9 item 5 (`phase02_additions.hud_layer.nodes` − 61 −
      `phase02_additions.hud_feedback.nodes`) less `phase03_additions.hud_draft_indicator.nodes` (in the Phase 03
      total already); a row that no census holds takes no addition;
   b. per-frame and memory rows (`render_counts.*`, `memory.*`): additions = differences of the medians of warm
      runs at the same density, negative values not clamped, plus the HUD growth of R9 item 5 (med(`layers_8_hud`)
      − med(`layers_7_simulation`) of this entry minus the same difference of entry 2, EV2 `bench/`), by row:
      `p01_composition` and `d4_p01_composition`: the HUD growth alone; `p02_composition`: the Phase 02 items at
      density 1, med(`p02_composition`) − med(`p01_composition`); `d4_p02_composition`: the Phase 02 items at
      density 4 by R19 item 3 (med(`d4_layers_9_fx`) − med(`d4_p01_composition`), med(`d4_layers_10_flow_fx`) −
      med(`d4_layers_9_fx`), med(`d4_p02_composition`) − med(`d4_layers_10_flow_fx`)); `baseline`: the Phase 03
      items at density 1, med(`baseline`) − med(`p02_composition`), and the Phase 02 items at density 1;
      `density_4_scale1`: the Phase 03 items at density 4, med(`density_4_scale1`) − med(`d4_p02_composition`),
      and the Phase 02 items at density 4;
   c. `frame_time_ms.p99` takes no addition (the frame time is judged by items 1 to 3).
8. Accounting of a BREACH line of the Phase 02 file (value − additions ≤ limit): `phase02_additions.hud_layer.nodes`
   less `phase03_additions.hud_draft_indicator.nodes`; `flow_effects.instances` and
   `phase02_additions.total.multimesh_instances` less `phase03_additions.grind_spark_instances` (made in the
   "Sparks" multimesh of the layout `MERGED`); `audio.voices_max` by `audio.voices_max_without_phase03_cues` in
   place of the value; every other row takes no addition.
A breach is fixed at its root inside the scope (and everything measured again by these rules) or reported by
D-030 (R30). The tool's own output (BREACH lines and exit status) is recorded unchanged in every case; the
accounting stands beside it in a table generated by `check_runs.gd`.

**R28 The quantities that Phase 03 adds (the new dated section 10 of `docs/PERFORMANCE_BUDGETS.md`; R8 and R18).**
Only these get a budget, in the new file `resources/benchmark/budget_phase03_traversal_additions.json`: the census
of `phase03_additions` (`route_pieces`, `traversal_colliders`, `preview_arrows`, `hud_draft_indicator` and
`total`, each by the rows nodes, mesh surfaces and collision shapes where it holds any, `scene_new.distinct_materials`,
`scene_new.distinct_meshes`, `grind_spark_instances`) and `flow_effects.effects.GrindSparks.instances_at_end`. By
the method of section 6 (R8 as amended by R18): the budget of each is the largest value that the nine warm runs of
the traversal corridor at the budget density recorded (the block-1 runs of `density_<bd>_scale1` and
`density_<bd>_scale2` and the three warm runs of `races_d<bd>`; the extra warm runs of a close point are shown
beside them), nothing interpolated or extrapolated, marked "first measured budget"; a value equal in every run
means "this many were present in every run that stayed inside the share", not a capacity. Their per-frame cost is
reported as the differences of R27 item 7 b (Phase 03 items at density 1 and 4), not as a budget. No Phase 01 or
Phase 02 quantity enters the file, and sections 1 to 9 of that document and the earlier files stay unchanged. If
the budget density is below 0.5, no budget is derived and the file is not written (R30).

**R29 Comparisons, races, step cost, hardware, hazard.** With the function of `scripts/benchmark/tools/compare_results.gd`
(`compare_batch.gd`), output and exit status recorded, on every warm run of a named configuration (the extra
warm runs of a close point included): (a) entry 3 against entry 4: `--a=EVF2/bench3/baseline_warm2.json
--b=bench/baseline_warm2.json`, and the same `--a` with `--b=bench/p01_composition_warm2.json` and
`--b=bench/p02_composition_warm2.json`; (b) the Phase 01 file on `p01_composition`, `p02_composition`, `baseline`,
`density_4_scale1`, `density_4_scale2`, `d4_p01_composition`, `d4_p02_composition` (the render-scale 2.0 runs
breach the memory limits by construction, as in entry 2; they are reported, not judged by R27); (c) the 09 targets
on `baseline`; (d) the Phase 02 file on `p02_composition`, `baseline`, `density_<bd>_scale1`,
`density_<bd>_scale2`, `races`, `races_d<bd>`, `d4_p02_composition`; (e) the new Phase 03 file on `baseline`,
`density_<bd>_scale1`, `density_<bd>_scale2`, `races_d<bd>` (a BREACH line there is a breach of a budget in force).
R10 (races, memory per race from the debug build, growth judged against 10 nodes and 4 MiB of static memory), R11
((a) `tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --out=<EV>/step_cost.log` after the last
rendered run, labelled "headless editor binary"; (b) `simulation.step_usec` of the warm runs of `baseline`,
`layers_7_simulation` and `p02_composition`: the cost of the traversal race of four with drafting, KI-076 item 8),
R13 and R14 apply as written.

**R30 The deferred item, the gate and its report.**
1. The deferred item of `02-phase02-performance-fix1-2` (KI-071; R19 item 3: the highest draw calls of the Phase 02
   corridor at density 4, 311 less 24 of additions = 287 against 285) is judged again on these builds after the
   layout `MERGED` of task `03-traversal-feedback`: by R27 item 7 b on the warm runs of `d4_p02_composition`. It is
   closed only if, in every such run, `render_counts.draw_calls.max` less its additions is at most 285 and no other
   BREACH line of the Phase 01 file on these runs is left unaccounted; otherwise it stays OPEN with the new numbers.
2. G6 of Phase 03 is passed, for the prototype corridor on the reference PC and the exported release build only, if
   all of these hold: R25 in every run; no breach by R27 items 1 to 6; no BREACH line of the Phase 03 file in the
   runs of R29 (e). Otherwise it is recorded as not passed with its evidence; a regression that cannot be fixed at
   its root inside the scope is reported by D-030 (status blocked, kind deferrable) with the measured value, the
   target, the evidence path and the next fix, and no limit, budget, target, statistic or count is relaxed. The
   deferred item of item 1 is reported beside G6: it is a Phase 02 item, and its outcome alone does not decide G6
   unless it is also a breach by R27 item 5 of this campaign (which it is when it stays OPEN).
3. `docs/PERFORMANCE_REPORT.md` entry 4 reports this campaign against entry 3 (R29 a and the tables of
   `check_runs.gd`), with the Phase 01, Phase 02 and Phase 03 files; KI-064, KI-069 and KI-071 are updated from it.

## 3. The campaign: builds, preflight and the measured runs

### 3.0 Session 6 (2027-01-01): the export is denied

After section 2 was written and no file of the harness, the game or their data changed:

$ tools/dev/export release "Windows Desktop" perf_phase03

```
Permission to use Bash with command tools/dev/export release "Windows Desktop" perf_phase03 has been denied.
```

$ tools/dev/export debug "Windows Desktop" perf_phase03_debug

```
Permission to use Bash with command tools/dev/export debug "Windows Desktop" perf_phase03_debug has been denied.
```

Both calls were refused by the permission rules of the session before anything ran (D-022 lists the wrapper on the
allow list; the same refusal met `02-phase02-performance-fix1-2`, EVF2 section 7.0). By the worker contract a
denied call is final and is not worked around, and R23 item 2 and the acceptance of this task name
`tools/dev/export`, so the engine command of A-042 was not used. No build of this task exists, no run was
measured, and no rule of section 2 was changed. The campaign starts with the two commands above once the export is
permitted; the tree is frozen by R23 item 2 from then on.

Checks of the tree after the denial (no build exists, so the freeze of R23 item 2 has not begun):

$ tools/dev/run_tests — exit 1: `TESTS_DURATION run_msec=60512`, `TESTS_SUMMARY suites=154 tests=1077 failed=1`
(the failing line was cut from the shown output). $ tools/dev/run_tests -- --filter=tests/hygiene — exit 1:

```
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_every_script_loads_without_an_error -- took 5091 ms, over its limit of 5000 ms
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://scripts/benchmark/bench_stress_actors.gd:952 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://scripts/benchmark/bench_traversal_check.gd:4 has 101 columns (limit 100, a tab counts as 4)
TESTS_SUMMARY suites=1 tests=7 failed=2
```

The two comment lines are rewrapped (no code changed); the time of the load test in a filtered run is KI-080 (in
the whole run below the suite took 4687 ms and the test passed).

$ tools/dev/run_tests

```
TEST_SUITE_TIME res://tests/hygiene/test_scripts.gd msec=4687
TEST_SUITE_TIME res://tests/benchmark/test_bench_stress_corridor.gd msec=1111
TESTS_HELD files=98 changed=0
TESTS_LONG held_back=33 included=0
TESTS_DURATION run_msec=59993 since_engine_start_msec=60246
TESTS_INFO passed=1077 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=154 tests=1077 failed=0
```

Exit 0 (154 suites, 1077 tests, failed 0); `run_msec=59993`, 7 ms under the rule of 60 s: no room is left, so the
tests of this task (still to be written) need a saving inside the scope first (KI-066).

### 3.0.1 Session 7 (2027-01-01): the export is denied again

No file of the harness, the game or their data had changed since section 3.0.

$ tools/dev/export release "Windows Desktop" perf_phase03

```
Permission to use Bash with command tools/dev/export release "Windows Desktop" perf_phase03 has been denied.
```

$ tools/dev/export debug "Windows Desktop" perf_phase03_debug

```
Permission to use Bash with command tools/dev/export debug "Windows Desktop" perf_phase03_debug has been denied.
```

Refused before anything ran, as in section 3.0; not worked around, the engine command of A-042 not used, no build
exists and no run was measured. Probable cause, read from `development/autonomy/config.json` (read-only to this
task; not verified by any call): its `permissions.bash_allow` holds `Bash(tools/dev/export *)`, and its
`permissions.deny` holds `Bash(export *)` (meant for the shell builtin `export`); a deny rule wins over an allow
rule, and the base name of the wrapper is `export`. `tools/dev/run_build`, `tools/dev/capture` and
`tools/dev/godot` match no deny rule and run. The same refusal met every worker that tried the wrapper (KI-030).

One call of this session was made by mistake (a wrong command for a read; it measures nothing and enters no table):
`tools/dev/godot --headless -s res://development/autonomy/evidence/03-phase03-performance/probe_ki064.gd
--help-nothing` — exit 0, `KI064_PROBE flow_file=res://resources/flow/flow_config.tres ticks=6600
first_difference_tick=-1 hash_file=76367dbc078f26ac hash_null=76367dbc078f26ac` (the line of section 1.1: the
KI-064 change still leaves the Phase 01 race unchanged on the tree of section 3.0).

### 3.0.2 Session 7: the tests of this task and room for them in the default run (no build exists)

Since no build exists, the freeze of R23 item 2 has not begun; nothing below changes a rule of section 2, the
harness, the game or their data (the one file under `scripts/` is an entry of the tool folder, which no build holds).

Per-test times (measuring tool of `03-traversal-validation`, evidence only):

$ tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-validation/case_times.gd -- res://tests/benchmark/test_bench_stress_corridor.gd res://tests/benchmark/test_bench_corridor.gd res://tests/benchmark/test_bench_result.gd res://tests/benchmark/test_bench_flow_corridor.gd res://tests/benchmark/test_bench_tools.gd

Exit 0, `CASE_TIMES_SUMMARY run_msec=4903 failed=0`; slowest: `test_the_tool_entry_scripts_follow_the_script_conventions`
381 ms (it compiled the recorder kit through the entry's `preload`), `test_a_flow_corridor_records_its_effects_cues_and_additions`
230, `test_the_race_runs_on_the_simulation_at_the_speed_cap_and_repeats` 206 (two races of 6 s), ...

$ tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-validation/case_times.gd -- (the nine suites of `tests/environment` and `tests/racers`)

Exit 0, `CASE_TIMES_SUMMARY run_msec=3554 failed=0`; slowest: `test_every_effect_stays_at_or_below_its_cap_over_a_scripted_race_of_60_s`
276 ms, `test_the_three_recoveries_choose_by_state` 251 (three different scripts: kept),
`test_every_mesh_collider_arrow_and_proxy_is_drawn_from_its_data` 221.

Changes (TESTING_GUIDE section 5 rule 5: "a test of whole-race length, or a second run in one process of what a
pinned value already shows, may leave the default run for the long run"):

1. `scripts/benchmark/tools/record_stress_traversal.gd` loads the kit when it runs instead of preloading it, so
   that compiling the entry (as `test_bench_tools.gd` does) no longer compiles the kit.
2. `tests/benchmark/test_bench_stress_corridor.gd`: the race test is split into
   `test_the_race_runs_on_the_simulation_at_the_speed_cap` (one race, every check as before, its state hash
   against the pinned `RACE_HASH = "03504e247c7d902b"`) and `test_a_second_run_of_the_race_gives_the_same_state_hash`
   (long: two races in one process, equal to each other and to the pin).
3. `tests/racers/test_racer_effects.gd`: `test_every_effect_stays_at_or_below_its_cap_over_a_scripted_race_of_60_s`
   (a race of 60 s) is long; its comment names the two tests by which the default run still shows its statements.
4. New suite `tests/benchmark/test_bench_traversal_corridor.gd` (4 tests): the preset, the race, the effects and the
   course of the traversal corridor (route 0 the stress course, a branch of three lanes rising to 3.6 m and curving, a
   technical fork and a merge of lanes 1 to 3, two rails on each route, two transfers on route 0 and one on the branch,
   one preview, only the grind-spark clock changed); `BenchTraversalCheck`: which items apply to which switches, the
   judging of the split, the grinds and transfers, the effects and the cues; `box_in_view` with planes facing out and
   in; a built traversal corridor: its `phase03_additions` (the pieces of the five batches, five arrows, the draft
   indicator, 64 grind sparks, the totals as sums, the colliders split between the traversal items and route 0) and
   the items that apply without the audio.
5. `tests/benchmark/test_bench_flow_corridor.gd`: on `stress_flow`, `phase03_additions` holds the grind sparks of four
   racers and no traversal item, there is no `phase03_check`, and `audio.voices_max_without_phase03_cues` is recorded.

$ tools/dev/run_tests -- --filter=tests/benchmark (before the pin)

```
TEST_FAIL res://tests/benchmark/test_bench_stress_corridor.gd::test_the_race_runs_on_the_simulation_at_the_speed_cap -- the race gives its pinned state hash: expected <> (String) but got <03504e247c7d902b> (String)
TEST_SUITE_TIME res://tests/benchmark/test_bench_tools.gd msec=177
TEST_SUITE res://tests/benchmark/test_bench_traversal_corridor.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_traversal_corridor.gd msec=204
TESTS_LONG held_back=2 included=0
TESTS_DURATION run_msec=12536 since_engine_start_msec=12750
TESTS_SUMMARY suites=15 tests=119 failed=1
```

Exit 1 by the empty pin alone (the value was read from this line and pinned).

$ tools/dev/run_tests -- --filter=tests/benchmark/test_bench_stress_corridor --long

```
TEST_SUITE res://tests/benchmark/test_bench_stress_corridor.gd tests=14 failed=0 skipped=0
TESTS_LONG held_back=0 included=1
TESTS_SUMMARY suites=1 tests=14 failed=0
```

$ tools/dev/run_tests (after changes 1, 2, 4 and 5)

```
TEST_SUITE_TIME res://tests/benchmark/test_bench_stress_corridor.gd msec=1064
TEST_SUITE_TIME res://tests/benchmark/test_bench_tools.gd msec=184
TEST_SUITE_TIME res://tests/benchmark/test_bench_traversal_corridor.gd msec=154
TEST_SUITE_TIME res://tests/hygiene/test_scripts.gd msec=4957
TESTS_HELD files=98 changed=0
TESTS_LONG held_back=34 included=0
TESTS_DURATION run_msec=60730 since_engine_start_msec=60951
TESTS_INFO passed=1081 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=155 tests=1081 failed=0
```

Exit 0, failed 0, but `run_msec=60730`, 0.73 s over the rule of 60 s (the hygiene suite alone took 270 ms more than
in section 3.0); hence change 3:

$ tools/dev/run_tests -- --filter=tests/racers

```
TEST_SUITE_TIME res://tests/racers/test_racer_effects.gd msec=182
TESTS_LONG held_back=2 included=0
TESTS_SUMMARY suites=6 tests=30 failed=0
```

$ tools/dev/run_tests (after changes 1 to 5; no script changed after it)

```
TEST_SUITE_TIME res://tests/benchmark/test_bench_stress_corridor.gd msec=1044
TEST_SUITE_TIME res://tests/benchmark/test_bench_traversal_corridor.gd msec=149
TEST_SUITE_TIME res://tests/hygiene/test_scripts.gd msec=4870
TEST_SUITE_TIME res://tests/racers/test_racer_effects.gd msec=111
TESTS_HELD files=98 changed=0
TESTS_LONG held_back=35 included=0
TESTS_DURATION run_msec=59792 since_engine_start_msec=60015
TESTS_INFO passed=1080 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=155 tests=1080 failed=0
```

Exit 0 (155 suites, 1080 tests, failed 0); `run_msec=59792`, 0.21 s under the rule of 60 s. The margin is smaller than
the variation between runs of one tree (sections 3.0 and 3.0.2: the hygiene suite alone took 4687, 4957 and 4870 ms),
so a further run can pass 60 s (KI-066); the budget-file test of R28 is still to come.
