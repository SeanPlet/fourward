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

The rules of the campaign (section 2, to be written) come before the first export and the first measured run.
