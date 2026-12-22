# Commands of task 00-benchmark-harness

Every command was run from the repository root. Each section gives the exact command, its real output (or the
excerpt that is named as one) and the exit status that the tool reported. Nothing was tidied: where an output
is shortened, the section says what was left out.

Every command is written out in full. The task was worked on in six sessions; this log holds the commands of
sessions 2, 4, 5 and 6 (all on 2026-12-22) and has no section from sessions 1 and 3. The three `scratch_*`
files of this folder are left-overs of session 3: they are no evidence and are listed for deletion.

Overview of the sections:

| Section | Session | What |
|---|---|---|
| 1 to 3 | 2 | First import, first headless shake-out, tests (old corridor, before the suites existed) |
| 4 | 4 | State at the start (import, tests) |
| 5 | 4 | First round of rendered runs and the three defects that it showed |
| 6 | 4 | Probe: which quality settings a rendering method refuses |
| 7 | 4 | Import and tests after the three fixes |
| 8 to 11 | 4 | The acceptance runs: smoke with capture, repeat, track only, headless |
| 12 | 4 | The run with `--gpu-profile` |
| 13 | 4 | Short starts of the three other renderer candidates |
| 14 | 4 and 5 | Runs that exercise the remaining arguments (14.1, 14.2); refused arguments (14.3, 14.4) |
| 15 | 5 | Comparison tool: two results, a budget that holds, a budget that is breached, an invalid result |
| 16 | 5 | A third warm run; the index tool; the five captures, opened and described |
| 17 | 6 | Checks of the result files and texts (`evidence_check.gd`) |
| 18 | 6 | `project.godot` is unchanged; the closing import and tests; the state of the working tree |

## Session 2 (2026-12-22)

State of the tree for the three commands below: the eleven class scripts of `scripts/benchmark/`
(`bench_actors`, `bench_args`, `bench_census`, `bench_context`, `bench_corridor`, `bench_kit`, `bench_preset`,
`bench_quality_profile`, `bench_recorder`, `bench_result`, `bench_stats`), `scripts/benchmark/benchmark.gd`,
`scenes/benchmark/benchmark.tscn` and the five data files of `resources/benchmark/` exist. No tool script, no
test of `tests/benchmark/` and no document exists yet. **The corridor of these three sections is an older one:**
its composition hash `44cf883333f4` is not the hash of the finished harness (`d95c160cd165`), and the headline
of the headless run in section 2 still shows numbers, which the finished harness replaces by `-` (section 11).

### 1. Import

Command:

```
tools/dev/import
```

Exit status: 0. Output, excerpt: the block that registers the global classes. The terminal colour escape
sequences of the progress lines are left out; nothing else is changed. The output held no `ERROR`,
`SCRIPT ERROR:` or `Parse Error:` line.

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] update_scripts_classes | Started Registering global classes... (12 steps)
[   0% ] update_scripts_classes |
[   7% ] update_scripts_classes | BenchActors
[  15% ] update_scripts_classes | BenchArgs
[  23% ] update_scripts_classes | BenchCensus
[  30% ] update_scripts_classes | BenchContext
[  38% ] update_scripts_classes | BenchCorridor
[  46% ] update_scripts_classes | BenchKit
[  53% ] update_scripts_classes | BenchPreset
[  61% ] update_scripts_classes | BenchQualityProfile
[  69% ] update_scripts_classes | BenchRecorder
[  76% ] update_scripts_classes | BenchResult
[  84% ] update_scripts_classes | BenchStats
[ DONE ] update_scripts_classes
```

### 2. First headless run of the benchmark scene (a shake-out, not a measurement)

Command:

```
tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --warmup=0.5 --duration=1 --label=shakeout
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_RESULT valid=false label=shakeout preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=unspecified renderer=forward_plus/d3d12 viewport=64x64 frames=145 mean_ms=6.9 median_ms=6.9 p95_ms=7.124 p99_ms=7.136 max_ms=7.161 low1_fps=139.89 hitch33=0 hitch50=0 cpu_ms=0.0 gpu_ms=0.0 draw_calls=0.0 primitives=0.0 hash=44cf883333f4 out=-
```

What it shows: the scene compiles, builds the corridor, runs its phases and quits by itself with one
`BENCH_RESULT` line. The run is headless, so the line says `valid=false`: the numbers are the throttled main
loop of a headless run (about 145 iterations per second) and are **not** a rendering measurement. No `--out`
was given, so no result file was written.

### 3. Tests

Command:

```
tools/dev/run_tests
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=627 since_engine_start_msec=808
TESTS_INFO passed=70 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=8 tests=70 failed=0
```

What it shows: the eight existing suites still pass with the new scripts in the tree. No suite of
`tests/benchmark/` existed at that time.

## Session 4 (2026-12-22)

Session 3 wrote the tools (`BenchCompare`, `BenchIndex`, the two entry scripts) and the five suites of
`tests/benchmark/`; it logged nothing here. Session 4 made every run below.

### 4. State at the start of session 4

Command:

```
tools/dev/import
```

Exit status: 0. The output held the engine banner and the progress lines of the three import steps
(`first_scan_filesystem`, `update_scripts_classes`, `loading_editor_layout`), each ending with `[ DONE ]`, and
no `ERROR`, `SCRIPT ERROR:` or `Parse Error:` line.

Command:

```
tools/dev/run_tests
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=1992 since_engine_start_msec=2169
TESTS_INFO passed=134 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=13 tests=134 failed=0
```

### 5. First round of rendered runs and the three defects that it showed

A first round of the runs of sections 8 to 13 was made with the code as session 3 left it. Every run exited
with status 0 and printed one `BENCH_RESULT` line. **Their result files were overwritten by the runs of
sections 8 to 13 and are not evidence of the finished harness.** Two outputs of that round are kept here because
they are the reason for three changes of the code.

5.1 Mobile on D3D12, command:

```
tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --rendering-method mobile -- --preset=representative --warmup=2 --duration=5 --run-kind=warm --label=start-mobile-d3d12 --out=res://development/autonomy/evidence/00-benchmark-harness/bench/start_mobile_d3d12.json --capture=res://development/autonomy/evidence/00-benchmark-harness/bench/start_mobile_d3d12.png
```

Exit status: 0. Complete output of that first-round run:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

WARNING: Screen-space ambient occlusion (SSAO) is only available when using the Forward+ or Compatibility renderers.
   at: environment_set_ssao (servers/rendering/storage/environment_storage.cpp:700)
   GDScript backtrace (most recent call first):
       [0] apply (res://scripts/benchmark/bench_quality_profile.gd:68)
       [1] _ready (res://scripts/benchmark/benchmark.gd:79)
BENCH_RESULT valid=true label=start-mobile-d3d12 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=3717 mean_ms=1.3454 median_ms=1.303 p95_ms=1.591 p99_ms=1.984 max_ms=2.61 low1_fps=445.34 hitch33=0 hitch50=0 cpu_ms=0.516 gpu_ms=0.3694 draw_calls=586.0 primitives=59680.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-benchmark-harness/bench/start_mobile_d3d12.json
```

Its result file recorded `"ssao_enabled": true` under `context.quality.environment`, although the engine had
just said that the Mobile renderer has no SSAO. **Defect 1:** the quality record said what the profile asked
for, not what the run had. Fix: section 6 and `BenchQualityProfile.NOT_AVAILABLE`.

5.2 Compatibility on OpenGL, command:

```
tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --warmup=2 --duration=5 --run-kind=warm --label=start-compatibility-opengl --out=res://development/autonomy/evidence/00-benchmark-harness/bench/start_compatibility_opengl.json --capture=res://development/autonomy/evidence/00-benchmark-harness/bench/start_compatibility_opengl.png
```

Exit status: 0. Complete output of that first-round run:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BENCH_RESULT valid=true label=start-compatibility-opengl preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=2031 mean_ms=2.4623 median_ms=1.911 p95_ms=2.334 p99_ms=9.403 max_ms=753.726 low1_fps=21.27 hitch33=1 hitch50=1 cpu_ms=3.0508 gpu_ms=2.1514 draw_calls=675.0 primitives=59913.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-benchmark-harness/bench/start_compatibility_opengl.json
```

Its result file (read by the worker before it was overwritten) held `"first_frame_ms": 2928.633`,
`"warmup_frames": 1`, `frame_time_ms.max` 753.726 and `render_cpu_ms.max` 2922.613. **Defect 2:** the warm-up
of 2 s was counted from the first process callback, the first frame alone took 2.9 s, so the warm-up was over
after one frame and the start-up work of the following frames was measured. Fix: the first frame is start-up,
and the warm-up and the scenario clock begin when it is over (`scripts/benchmark/benchmark.gd`, phases `START`
and `FIRST_FRAME`). Section 13 shows the same command after the fix.

5.3 **Defect 3:** the `BENCH_RESULT` line of a headless run printed the numbers of the throttled main loop beside
`valid=false` (as in section 2). Fix: the line of a run that is no rendering measurement gives the reason and
prints every number as `-` (section 11).

### 6. Probe: which quality settings a rendering method refuses

`quality_probe.gd` (in this folder) switches each of the nine settings that a quality profile may change on,
one at a time, between two printed lines. It was run once per rendering method.

Command (Forward+ on D3D12):

```
tools/dev/capture res://development/autonomy/evidence/00-benchmark-harness/quality_probe.gd --resolution 1280x720
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

QUALITY_PROBE_BEGIN method=forward_plus driver=d3d12 display=Windows
QUALITY_PROBE_SET msaa_3d=2
QUALITY_PROBE_READ msaa_3d=2
QUALITY_PROBE_SET screen_space_aa=1
QUALITY_PROBE_READ screen_space_aa=1
QUALITY_PROBE_SET use_taa=true
QUALITY_PROBE_READ use_taa=true
QUALITY_PROBE_SET use_debanding=true
QUALITY_PROBE_READ use_debanding=true
QUALITY_PROBE_SET ssao_enabled=true
QUALITY_PROBE_READ ssao_enabled=true
QUALITY_PROBE_SET ssil_enabled=true
QUALITY_PROBE_READ ssil_enabled=true
QUALITY_PROBE_SET sdfgi_enabled=true
QUALITY_PROBE_READ sdfgi_enabled=true
QUALITY_PROBE_SET glow_enabled=true
QUALITY_PROBE_READ glow_enabled=true
QUALITY_PROBE_SET volumetric_fog_enabled=true
QUALITY_PROBE_READ volumetric_fog_enabled=true
QUALITY_PROBE_END settings=9
```

Command (Mobile on D3D12):

```
tools/dev/capture res://development/autonomy/evidence/00-benchmark-harness/quality_probe.gd --resolution 1280x720 --rendering-method mobile
```

Exit status: 0. Output, excerpt: the four lines of the GDScript backtrace that follow each `at:` line are left
out (they name lines 59, 47 or 49, 63 and 68 of the probe); nothing else is changed.

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

QUALITY_PROBE_BEGIN method=mobile driver=d3d12 display=Windows
QUALITY_PROBE_SET msaa_3d=2
QUALITY_PROBE_READ msaa_3d=2
QUALITY_PROBE_SET screen_space_aa=1
QUALITY_PROBE_READ screen_space_aa=1
QUALITY_PROBE_SET use_taa=true
WARNING: TAA is only available when using the Forward+ renderer.
   at: viewport_set_use_taa (servers/rendering/renderer_viewport.cpp:1478)
QUALITY_PROBE_READ use_taa=true
QUALITY_PROBE_SET use_debanding=true
QUALITY_PROBE_READ use_debanding=true
QUALITY_PROBE_SET ssao_enabled=true
WARNING: Screen-space ambient occlusion (SSAO) is only available when using the Forward+ or Compatibility renderers.
   at: environment_set_ssao (servers/rendering/storage/environment_storage.cpp:700)
QUALITY_PROBE_READ ssao_enabled=true
QUALITY_PROBE_SET ssil_enabled=true
WARNING: Screen-space indirect lighting (SSIL) is only available when using the Forward+ renderer.
   at: environment_set_ssil (servers/rendering/storage/environment_storage.cpp:775)
QUALITY_PROBE_READ ssil_enabled=true
QUALITY_PROBE_SET sdfgi_enabled=true
WARNING: SDFGI is only available when using the Forward+ renderer.
   at: environment_set_sdfgi (servers/rendering/storage/environment_storage.cpp:822)
QUALITY_PROBE_READ sdfgi_enabled=true
QUALITY_PROBE_SET glow_enabled=true
QUALITY_PROBE_READ glow_enabled=true
QUALITY_PROBE_SET volumetric_fog_enabled=true
WARNING: Volumetric fog is only available when using the Forward+ renderer.
   at: environment_set_volumetric_fog (servers/rendering/storage/environment_storage.cpp:458)
QUALITY_PROBE_READ volumetric_fog_enabled=true
QUALITY_PROBE_END settings=9
```

Command (Compatibility on OpenGL):

```
tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1280x720 -s res://development/autonomy/evidence/00-benchmark-harness/quality_probe.gd
```

Exit status: 0. Output, excerpt: the backtrace lines are left out as above; nothing else is changed.

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti

QUALITY_PROBE_BEGIN method=gl_compatibility driver=opengl3 display=Windows
QUALITY_PROBE_SET msaa_3d=2
QUALITY_PROBE_READ msaa_3d=2
QUALITY_PROBE_SET screen_space_aa=1
WARNING: Screen-space AA is only available when using the Forward+ or Mobile renderer.
   at: viewport_set_screen_space_aa (servers/rendering/renderer_viewport.cpp:1463)
QUALITY_PROBE_READ screen_space_aa=1
QUALITY_PROBE_SET use_taa=true
WARNING: TAA is only available when using the Forward+ renderer.
   at: viewport_set_use_taa (servers/rendering/renderer_viewport.cpp:1478)
QUALITY_PROBE_READ use_taa=true
QUALITY_PROBE_SET use_debanding=true
QUALITY_PROBE_READ use_debanding=true
QUALITY_PROBE_SET ssao_enabled=true
QUALITY_PROBE_READ ssao_enabled=true
QUALITY_PROBE_SET ssil_enabled=true
WARNING: Screen-space indirect lighting (SSIL) is only available when using the Forward+ renderer.
   at: environment_set_ssil (servers/rendering/storage/environment_storage.cpp:775)
QUALITY_PROBE_READ ssil_enabled=true
QUALITY_PROBE_SET sdfgi_enabled=true
WARNING: SDFGI is only available when using the Forward+ renderer.
   at: environment_set_sdfgi (servers/rendering/storage/environment_storage.cpp:822)
QUALITY_PROBE_READ sdfgi_enabled=true
QUALITY_PROBE_SET glow_enabled=true
QUALITY_PROBE_READ glow_enabled=true
QUALITY_PROBE_SET volumetric_fog_enabled=true
WARNING: Volumetric fog is only available when using the Forward+ renderer.
   at: environment_set_volumetric_fog (servers/rendering/storage/environment_storage.cpp:458)
QUALITY_PROBE_READ volumetric_fog_enabled=true
QUALITY_PROBE_END settings=9
```

What the three runs show:

| Setting | Forward+ | Mobile | Compatibility |
|---|---|---|---|
| `msaa_3d` | no message | no message | no message |
| `screen_space_aa` | no message | no message | **warning** |
| `use_taa` | no message | **warning** | **warning** |
| `use_debanding` | no message | no message | no message |
| `ssao_enabled` | no message | **warning** | no message |
| `ssil_enabled` | no message | **warning** | **warning** |
| `sdfgi_enabled` | no message | **warning** | **warning** |
| `glow_enabled` | no message | no message | no message |
| `volumetric_fog_enabled` | no message | **warning** | **warning** |

Every setting reads back the value that was asked for, also where the engine refused it: the read-back does not
show what a renderer applies. "No message" means only that: whether a renderer applies such a setting in full
cannot be seen from a script. `BenchQualityProfile.NOT_AVAILABLE` holds the cells marked **warning**.

### 7. Import and tests after the three fixes

Command:

```
tools/dev/import
```

Exit status: 0. The output held the engine banner and the progress lines of the three import steps, among them
`BenchQualityProfile`, `BenchRecorder` and `BenchResult` under `update_scripts_classes`, and no `ERROR`,
`SCRIPT ERROR:` or `Parse Error:` line.

Command:

```
tools/dev/run_tests
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=2176 since_engine_start_msec=2358
TESTS_INFO passed=138 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=13 tests=138 failed=0
```

Four tests are new: a long first frame does not shorten the warm-up; the scenario clock starts when the first
frame is over; without a warm-up the measurement starts after the first frame; a setting that a renderer does
not offer is left off and named.

### 8. Acceptance smoke run with capture (Forward+ on D3D12, 1920x1080)

Command:

```
tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --run-kind=warm --label=smoke --out=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative.json --capture=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative.png
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BENCH_RESULT valid=true label=smoke preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14184 mean_ms=1.4101 median_ms=1.377 p95_ms=1.702 p99_ms=1.993 max_ms=3.232 low1_fps=436.27 hitch33=0 hitch50=0 cpu_ms=0.4819 gpu_ms=0.8089 draw_calls=308.0 primitives=58873.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative.json
```

These are the numbers of one smoke run of an editor build. They show that the instrument works; they are not
a baseline (tasks `00-renderer-selection` and `00-performance-baseline` measure).

`bench/smoke_representative.png` was opened by the worker. It is 1920x1080 (the image tool showed it at that
size; section 17 measures it) and shows, from the follow camera behind and above the middle lane:

- `track`: five dark lanes divided by six white lines between two light barriers; in the second lane from the
  left a yellow-orange ramp near the camera and a red barrier obstacle farther on;
- `facades`: building shells with lit window bands and dark roof trims on both sides, green and pink tree
  crowns on trunks, a yellow banner on a pole at the left, a gantry with a banner across the track far ahead;
- `crowd`: a grey terrace at the left with a group of spectator figures in blue, yellow, green and white;
- `skyline`: tall blue-grey towers in the haze above the roofline, at the top centre and top right;
- `train`: a white train with a cyan stripe beside the track at the right, in the middle distance;
- `racers`: four capsules, red in the middle lane, purple at the left, yellow and cyan at the right;
- `fx`: a trail of square particles in the colour of each racer behind it, pale yellow sparks at their feet,
  thin pale streaks on the ground;
- base: one sun with shadows (the shadow of a gantry lies across the track), sky and distance haze.

Greybox only: primitive boxes, capsules, cylinders and spheres in flat colours, no texture, no UI.

### 9. Repeat with the same seed and preset

Command:

```
tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --run-kind=warm --label=smoke-repeat --out=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative_repeat.json
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BENCH_RESULT valid=true label=smoke-repeat preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14362 mean_ms=1.3927 median_ms=1.365 p95_ms=1.669 p99_ms=1.88 max_ms=3.08 low1_fps=477.72 hitch33=0 hitch50=0 cpu_ms=0.4793 gpu_ms=0.8124 draw_calls=307.0 primitives=58866.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative_repeat.json
```

The hash in both lines is `d95c160cd165`. Section 17 compares the full hash and every composition count of the
two files.

### 10. Track layer only

Command:

```
tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track --run-kind=warm --label=smoke-track --out=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_track_only.json
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BENCH_RESULT valid=true label=smoke-track preset=representative layers=track density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=22322 mean_ms=0.896 median_ms=0.867 p95_ms=1.223 p99_ms=1.329 max_ms=1.968 low1_fps=696.91 hitch33=0 hitch50=0 cpu_ms=0.1985 gpu_ms=0.693 draw_calls=61.0 primitives=2432.0 hash=b19401d9a87c out=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_track_only.json
```

The track-only run reports a mean of 61 draw calls and 2432 primitives; the full run of section 8 reports 308
and 58873. Fewer of both, as the acceptance criterion asks.

### 11. Headless run: marked as no rendering measurement

Command:

```
tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --warmup=0.5 --duration=1 --label=headless --out=res://development/autonomy/evidence/00-benchmark-harness/bench/headless_invalid.json
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_RESULT valid=false reason="headless display server: nothing is rendered" label=headless preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=unspecified renderer=forward_plus/d3d12 viewport=64x64 frames=145 mean_ms=- median_ms=- p95_ms=- p99_ms=- max_ms=- low1_fps=- hitch33=- hitch50=- cpu_ms=- gpu_ms=- draw_calls=- primitives=- hash=d95c160cd165 out=res://development/autonomy/evidence/00-benchmark-harness/bench/headless_invalid.json
```

The line says `valid=false`, gives the reason and shows no number. The engine still reports the renderer
`forward_plus/d3d12` and a 64x64 root viewport in a headless run, which is why the harness asks the display
server and not the renderer. The file `bench/headless_invalid.json` holds `"valid_render_measurement": false`
and the reason under `invalid_reasons`; section 16 shows that the index tool labels it invalid.

### 12. One short run with the engine flag `--gpu-profile`

Command:

```
tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --gpu-profile -- --warmup=1 --duration=3 --label=gpu-profile
```

Exit status: 0. The complete output is stored in `gpu_profile_excerpt.log` (in this folder): the two banner
lines, three `GPU PROFILE (total N ms):` blocks of twelve pass lines each (totals 0.975, 0.994 and 0.995 ms),
and the `BENCH_RESULT` line. The flag prints one block about once per second. This run was made before the
three fixes of section 5; they do not touch what the engine flag prints. No `--out` was given: a profiling run
is not a measurement and wrote no result file.

### 13. Short starts of the three other renderer candidates (after the fixes)

These runs show that each candidate starts with command-line arguments only and writes a complete result. With
a warm-up of 2 s and 5 s measured they are start checks, not measurements.

13.1 Mobile on D3D12. Command: the one of section 5.1, unchanged. Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BENCH_RESULT valid=true label=start-mobile-d3d12 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=3859 mean_ms=1.2957 median_ms=1.275 p95_ms=1.531 p99_ms=1.743 max_ms=2.593 low1_fps=521.06 hitch33=0 hitch50=0 cpu_ms=0.46 gpu_ms=0.3532 draw_calls=586.0 primitives=59702.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-benchmark-harness/bench/start_mobile_d3d12.json
```

No `WARNING:` line any more. `bench/start_mobile_d3d12.json` holds `"not_available": ["ssao_enabled"]` and
`"ssao_enabled": false` under `context.quality` (read with a search for these keys), `first_frame_ms` 41.025,
`warmup_frames` 1499, `worst_warmup_frame_ms` 45.618.

13.2 Forward+ on Vulkan. Command:

```
tools/dev/godot --rendering-driver vulkan res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --warmup=2 --duration=5 --run-kind=warm --label=start-forward-plus-vulkan --out=res://development/autonomy/evidence/00-benchmark-harness/bench/start_forward_plus_vulkan.json --capture=res://development/autonomy/evidence/00-benchmark-harness/bench/start_forward_plus_vulkan.png
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BENCH_RESULT valid=true label=start-forward-plus-vulkan preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=4682 mean_ms=1.068 median_ms=1.03 p95_ms=1.373 p99_ms=1.599 max_ms=1.934 low1_fps=595.39 hitch33=0 hitch50=0 cpu_ms=0.4987 gpu_ms=0.823 draw_calls=312.0 primitives=59680.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-benchmark-harness/bench/start_forward_plus_vulkan.json
```

Its file holds `"not_available": []`, `first_frame_ms` 42.846, `warmup_frames` 1901,
`worst_warmup_frame_ms` 4.938. In the first round, when nothing was cached for this driver yet, the first
frame of the same command took 2555.352 ms.

13.3 Compatibility on OpenGL. Command: the one of section 5.2, unchanged. Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BENCH_RESULT valid=true label=start-compatibility-opengl preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=2576 mean_ms=1.9414 median_ms=1.89 p95_ms=2.276 p99_ms=2.783 max_ms=4.21 low1_fps=322.93 hitch33=0 hitch50=0 cpu_ms=1.5936 gpu_ms=0.6421 draw_calls=678.0 primitives=59702.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-benchmark-harness/bench/start_compatibility_opengl.json
```

Its file holds `"not_available": []` (this renderer has SSAO), `first_frame_ms` 60.088, `warmup_frames` 1053,
`worst_warmup_frame_ms` 14.795. Against section 5.2: the longest measured frame is 4.21 ms and no frame is
above 33 ms (753.726 ms and one hitch before the fix). Two things differ from section 5.2 at once, the fix and
a shader cache that the first run had filled (first frame 60 ms against 2929 ms), so this run alone does not
prove the fix; the unit test `test_a_long_first_frame_does_not_shorten_the_warm_up` does. The five
pipeline-compilation monitors read 0 on this renderer in both rounds.

The three captures `bench/start_*.png` of this round were written (`"saved": true` in each file); the worker
has **not opened** them.

### 14. Runs that exercise the remaining arguments

14.1 Heavy preset, density 1.5, another seed, medium quality, render scale 2.0, labelled cold, with the engine
flag `--clear-shader-cache` before the `--`. Command:

```
tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=heavy --quality=medium --render-scale=2.0 --density=1.5 --seed=7 --warmup=2 --duration=5 --run-kind=cold --label=args-heavy-cold --out=res://development/autonomy/evidence/00-benchmark-harness/bench/args_heavy_cold.json --capture=res://development/autonomy/evidence/00-benchmark-harness/bench/args_heavy_cold.png
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BENCH_RESULT valid=true label=args-heavy-cold preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.5 quality=medium render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=2326 mean_ms=2.1504 median_ms=2.108 p95_ms=2.555 p99_ms=2.787 max_ms=3.305 low1_fps=346.67 hitch33=0 hitch50=0 cpu_ms=0.5483 gpu_ms=1.7559 draw_calls=303.0 primitives=125286.0 hash=344b6c1f82df out=res://development/autonomy/evidence/00-benchmark-harness/bench/args_heavy_cold.json
```

Its file holds `"render_3d_size": [3840, 2160]` (the four-times-pixel proxy on a 1920x1080 viewport),
`time_to_scene_ready_ms` 2957, `composition_build_ms` 94.179, `first_frame_ms` 62.504, `warmup_frames` 910,
`worst_warmup_frame_ms` 27.811 and 28 pipeline compilations in the warm-up. The cleared engine shader cache
shows in the time until the scene is ready: 2957 ms here against 883 ms in a warm run of the first round. The
capture `bench/args_heavy_cold.png` was written; the worker has **not opened** it.

14.2 Low quality, three layers, raw samples, and an `--out` path that is relative to the working directory.
Command:

```
tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --quality=low --layers=track,racers,fx --warmup=1 --duration=1 --raw-samples --label=args-raw-samples --out=development/autonomy/evidence/00-benchmark-harness/bench/args_raw_samples.json
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BENCH_RESULT valid=true label=args-raw-samples preset=representative layers=track,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=unspecified renderer=forward_plus/d3d12 viewport=1920x1080 frames=1525 mean_ms=0.656 median_ms=0.625 p95_ms=0.842 p99_ms=0.971 max_ms=1.344 low1_fps=934.58 hitch33=0 hitch50=0 cpu_ms=0.164 gpu_ms=0.2415 draw_calls=66.0 primitives=6680.0 hash=4ff0e04a6e40 out=<outside-res>/args_raw_samples.json
```

The path was not a `res://` path, so the line and the file record it as `<outside-res>/args_raw_samples.json`:
a result never holds a folder outside `res://`. Without `--run-kind` the run is labelled `unspecified`.

## Session 5 (2026-12-22)

Session 5 changed no file under `scripts/`, `scenes/`, `resources/` or `tests/`. It confirmed the state
(`tools/dev/import` exit status 0; `tools/dev/run_tests` exit status 0 with
`TESTS_SUMMARY suites=13 tests=138 failed=0`; the closing runs are in section 18), made the runs below and wrote
`api_checks.md`, `demo_strict_budget.json` and `evidence_check.gd`. The documents were written in session 6.

14.3 A refused argument. Command:

```
tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --bogus
```

Exit status: 1. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_ERROR unknown argument: --bogus
```

14.4 Several refused values at once. Command:

```
tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --quality=ultra --layers=track,roads --duration=0 --preset=missing
```

Exit status: 1. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_ERROR unknown preset "missing": res://resources/benchmark/preset_missing.tres does not exist; --layers: unknown layer "roads" (known: track,facades,crowd,skyline,train,racers,fx); --duration needs a number above 0; --quality needs one of high|medium|low, got "ultra"
```

Both runs print one `BENCH_ERROR` line that names every reason, no `BENCH_RESULT` line, and quit non-zero
before anything is built or measured.

### 15. Comparison tool

15.1 Two result files: the full smoke run against the track-only run. Command:

```
tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --a=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative.json --b=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_track_only.json
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_COMPARE a=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative.json b=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_track_only.json
a: label=smoke renderer=forward_plus/d3d12 build=debug viewport=1920x1080 preset=representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=14184 hash=d95c160cd165
b: label=smoke-track renderer=forward_plus/d3d12 build=debug viewport=1920x1080 preset=representative layers=track density=1 quality=high render_scale=1 run_kind=warm frames=22322 hash=b19401d9a87c
condition differs: layers: track,facades,crowd,skyline,train,racers,fx -> track
condition differs: composition_hash: d95c160cd165c54f73864dbda27a6d35a2c5bb39c0f171790f851d2d638285ad -> b19401d9a87c1ab5b3a6b2caa4492315eaaa359052f2c2317e54b3c35e55d2e2
metric                                                unit          a          b  delta (b-a)  delta %
----------------------------------------------  ----------  ---------  ---------  -----------  -------
frame_time_ms.mean                                      ms     1.4101      0.896      -0.5141   -36.46
frame_time_ms.median                                    ms      1.377      0.867        -0.51   -37.04
frame_time_ms.p95                                       ms      1.702      1.223       -0.479   -28.14
frame_time_ms.p99                                       ms      1.993      1.329       -0.664   -33.32
frame_time_ms.max                                       ms      3.232      1.968       -1.264   -39.11
frame_time_ms.mean_fps                                 FPS     709.19    1116.07      +406.88   +57.37
frame_time_ms.one_percent_low_fps                      FPS     436.27     696.91      +260.64   +59.74
frame_time_ms.hitches_over_33_ms                    frames          0          0            0        -
frame_time_ms.hitches_over_50_ms                    frames          0          0            0        -
render_cpu_ms.mean                                      ms     0.4819     0.1985      -0.2834   -58.81
render_cpu_ms.p95                                       ms       0.57      0.228       -0.342      -60
render_gpu_ms.mean                                      ms     0.8089      0.693      -0.1159   -14.33
render_gpu_ms.p95                                       ms      0.824      0.703       -0.121   -14.68
physics.time_ms.max                                     ms      0.503      0.059       -0.444   -88.27
render_counts.draw_calls.mean                        calls        308         61         -247   -80.19
render_counts.draw_calls.max                         calls        324         66         -258   -79.63
render_counts.primitives.mean                   primitives      58873       2432       -56441   -95.87
render_counts.primitives.max                    primitives      64856       2664       -62192   -95.89
render_counts.objects.mean                         objects        683        152         -531   -77.75
nodes.count.max                                      nodes       1225        397         -828   -67.59
colliders.collision_shapes                          shapes        159        152           -7     -4.4
colliders.physics_bodies                            bodies         13          8           -5   -38.46
memory.static_bytes.max                              bytes  137133168  129097399     -8035769    -5.86
memory.video_bytes.max                               bytes  377622528  368513024     -9109504    -2.41
memory.texture_bytes.max                             bytes  330371072  330371072            0        0
memory.buffer_bytes.max                              bytes   28031960   27850820      -181140    -0.65
pipeline_compilations.during_warmup.total        pipelines         37         15          -22   -59.46
pipeline_compilations.during_measurement.total   pipelines          0          0            0        -
startup.composition_build_ms                            ms     52.207     11.476      -40.731   -78.02
startup.first_frame_ms                                  ms      47.92     36.283      -11.637   -24.28
startup.worst_warmup_frame_ms                           ms     30.026     53.113      +23.087   +76.89
BENCH_COMPARE_OK metrics=31 condition_differences=2
```

The tool prints the delta table (`b` minus `a`) and names the two conditions that differ. Draw calls: 308
against 61 (mean) and 324 against 66 (maximum); primitives: 58873 against 2432 (mean) and 64856 against 2664
(maximum). The track-only run has fewer of both.

15.2 Two result files: the smoke run against its repeat. Command:

```
tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --a=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative.json --b=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative_repeat.json
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_COMPARE a=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative.json b=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative_repeat.json
a: label=smoke renderer=forward_plus/d3d12 build=debug viewport=1920x1080 preset=representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=14184 hash=d95c160cd165
b: label=smoke-repeat renderer=forward_plus/d3d12 build=debug viewport=1920x1080 preset=representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=14362 hash=d95c160cd165
conditions: the same in both runs
metric                                                unit          a          b  delta (b-a)  delta %
----------------------------------------------  ----------  ---------  ---------  -----------  -------
frame_time_ms.mean                                      ms     1.4101     1.3927      -0.0174    -1.23
frame_time_ms.median                                    ms      1.377      1.365       -0.012    -0.87
frame_time_ms.p95                                       ms      1.702      1.669       -0.033    -1.94
frame_time_ms.p99                                       ms      1.993       1.88       -0.113    -5.67
frame_time_ms.max                                       ms      3.232       3.08       -0.152     -4.7
frame_time_ms.mean_fps                                 FPS     709.19     718.06        +8.87    +1.25
frame_time_ms.one_percent_low_fps                      FPS     436.27     477.72       +41.45     +9.5
frame_time_ms.hitches_over_33_ms                    frames          0          0            0        -
frame_time_ms.hitches_over_50_ms                    frames          0          0            0        -
render_cpu_ms.mean                                      ms     0.4819     0.4793      -0.0026    -0.54
render_cpu_ms.p95                                       ms       0.57      0.555       -0.015    -2.63
render_gpu_ms.mean                                      ms     0.8089     0.8124      +0.0035    +0.43
render_gpu_ms.p95                                       ms      0.824      0.827       +0.003    +0.36
physics.time_ms.max                                     ms      0.503      0.286       -0.217   -43.14
render_counts.draw_calls.mean                        calls        308        307           -1    -0.32
render_counts.draw_calls.max                         calls        324        324            0        0
render_counts.primitives.mean                   primitives      58873      58866           -7    -0.01
render_counts.primitives.max                    primitives      64856      64856            0        0
render_counts.objects.mean                         objects        683        683            0        0
nodes.count.max                                      nodes       1225       1225            0        0
colliders.collision_shapes                          shapes        159        159            0        0
colliders.physics_bodies                            bodies         13         13            0        0
memory.static_bytes.max                              bytes  137133168  137131928        -1240        0
memory.video_bytes.max                               bytes  377622528  377622528            0        0
memory.texture_bytes.max                             bytes  330371072  330371072            0        0
memory.buffer_bytes.max                              bytes   28031960   28031960            0        0
pipeline_compilations.during_warmup.total        pipelines         37         37            0        0
pipeline_compilations.during_measurement.total   pipelines          0          0            0        -
startup.composition_build_ms                            ms     52.207     51.227        -0.98    -1.88
startup.first_frame_ms                                  ms      47.92     48.731       +0.811    +1.69
startup.worst_warmup_frame_ms                           ms     30.026      30.28       +0.254    +0.85
BENCH_COMPARE_OK metrics=31 condition_differences=0
```

The tool finds no condition that differs, the composition hash included. The maxima of draw calls, primitives
and nodes are equal. The mean draw calls and primitives differ by 1 and by 7 although the composition is the
same. They are means over the 81 snapshots of a run, and a snapshot is taken in the first frame after each
0.25 s of the measured interval, so its scenario time depends on the frame times of that run. That this is the
cause is the worker's reading of `BenchRecorder`; no test isolates it. The limit is stated in
`docs/BENCHMARKING.md` section 11.

15.3 One result against the budget file of the project (`resources/benchmark/budget_09_reference_targets.json`,
the two frame-time targets of 09). Command:

```
tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative.json --budget=res://resources/benchmark/budget_09_reference_targets.json
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_BUDGET result=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative.json budget=res://resources/benchmark/budget_09_reference_targets.json
budget: 09 reference-PC frame-time targets (provisional)
result: label=smoke renderer=forward_plus/d3d12 build=debug viewport=1920x1080 preset=representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=14184 hash=d95c160cd165
metric                               limit   value  headroom  status
---------------------------------  -------  ------  --------  ------
frame_time_ms.mean_fps             min 120  709.19   +589.19      ok
frame_time_ms.one_percent_low_fps   min 90  436.27   +346.27      ok
BENCH_BUDGET_OK limits=2 breaches=0
```

This shows the tool on a passing result. It is **not** a statement that the game meets a target: the result is
one smoke run of a greybox corridor in an editor build.

15.4 One result against a budget that it must breach. `demo_strict_budget.json` (in this folder) was written for
this purpose only; it is not a project budget. Its three limits: `frame_time_ms.p99` at most 0.5,
`render_counts.draw_calls.max` at most 100, `frame_time_ms.one_percent_low_fps` at least 100000. Command:

```
tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative.json --budget=res://development/autonomy/evidence/00-benchmark-harness/demo_strict_budget.json
```

Exit status: 1. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_BUDGET result=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative.json budget=res://development/autonomy/evidence/00-benchmark-harness/demo_strict_budget.json
budget: demo: strict limits that the smoke run must breach (provisional)
result: label=smoke renderer=forward_plus/d3d12 build=debug viewport=1920x1080 preset=representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=14184 hash=d95c160cd165
metric                                  limit   value   headroom  status
---------------------------------  ----------  ------  ---------  ------
frame_time_ms.p99                     max 0.5   1.993     -1.493  BREACH
render_counts.draw_calls.max          max 100     324       -224  BREACH
frame_time_ms.one_percent_low_fps  min 100000  436.27  -99563.73  BREACH
BENCH_BUDGET_BREACH limits=3 breaches=3
```

The tool exits non-zero on a budget breach.

15.5 The headless result against a budget. Command:

```
tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/00-benchmark-harness/bench/headless_invalid.json --budget=res://resources/benchmark/budget_09_reference_targets.json
```

Exit status: 1. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_BUDGET result=res://development/autonomy/evidence/00-benchmark-harness/bench/headless_invalid.json budget=res://resources/benchmark/budget_09_reference_targets.json
budget: 09 reference-PC frame-time targets (provisional)
result: label=headless renderer=forward_plus/d3d12 build=debug viewport=64x64 preset=representative layers=all density=1 quality=high render_scale=1 run_kind=unspecified frames=145 hash=d95c160cd165
the result is not a valid rendering measurement (headless display server: nothing is rendered): no value is compared
metric                               limit  value  headroom        status
---------------------------------  -------  -----  --------  ------------
frame_time_ms.mean_fps             min 120      -         -  NOT MEASURED
frame_time_ms.one_percent_low_fps   min 90      -         -  NOT MEASURED
BENCH_BUDGET_BREACH limits=2 breaches=2
```

A result that is no rendering measurement can never pass a budget: no value of it is shown, and every limit
counts as a breach.

15.6 A valid result against the headless result. Command:

```
tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --a=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative.json --b=res://development/autonomy/evidence/00-benchmark-harness/bench/headless_invalid.json
```

Exit status: 2. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_COMPARE_ERROR res://development/autonomy/evidence/00-benchmark-harness/bench/headless_invalid.json is not a valid rendering measurement (headless display server: nothing is rendered): it is not compared
```

The tool refuses to print deltas against a run that rendered nothing.

### 16. Index tool

16.1 A third warm run of the acceptance configuration, so that the folder holds one configuration with the
three warm runs that a reported configuration needs. Command:

```
tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --run-kind=warm --label=smoke-repeat-2 --out=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative_repeat_2.json
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BENCH_RESULT valid=true label=smoke-repeat-2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14369 mean_ms=1.392 median_ms=1.364 p95_ms=1.666 p99_ms=1.955 max_ms=3.815 low1_fps=432.07 hitch33=0 hitch50=0 cpu_ms=0.4753 gpu_ms=0.8099 draw_calls=308.0 primitives=58867.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative_repeat_2.json
```

16.2 The index of the folder `bench/`. Command:

```
tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/00-benchmark-harness/bench
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_INDEX_OK files=10 valid=9 invalid=1 unreadable=0 warm_configurations=5 out=res://development/autonomy/evidence/00-benchmark-harness/bench/INDEX.md
```

`bench/INDEX.md` was read by the worker after this run. It lists each of the ten `*.json` files of the folder
in its table "Runs" (`args_heavy_cold`, `args_raw_samples`, `headless_invalid`, `smoke_representative`,
`smoke_representative_repeat`, `smoke_representative_repeat_2`, `smoke_track_only`,
`start_compatibility_opengl`, `start_forward_plus_vulkan`, `start_mobile_d3d12`) with file, label, start time,
machine, renderer and driver, viewport, preset, layers, density, quality, render scale, run kind, validity and
the thirteen headline numbers. The row of `headless_invalid.json` reads
`**INVALID**: headless display server: nothing is rendered` and shows `–` in every number column. Its machine
entry is a second one (E2) because a headless run reports no graphics adapter.

The table "Warm runs per configuration" has five rows. The acceptance configuration (Forward+ on D3D12,
representative, all layers, high, 5 s warm-up, 20 s measured) has 3 warm runs and reads, as
`median (min–max)`: mean 1.3927 (1.392–1.4101) ms, p99 1.955 (1.88–1.993) ms, 1% low 436.27 (432.07–477.72)
FPS, draw calls 308 (307–308), primitives 58867 (58866–58873). The four other configurations have one warm run
each and are marked `1 (needs 3)`. The cold run and the two runs without `--run-kind` are in no aggregate.
Every number of this index describes a smoke run of the instrument, not a baseline.

16.3 The captures. The worker opened all five PNG files of `bench/` in this session:

- `smoke_representative.png`: as described in section 8 (checked again: nothing to correct).
- `start_mobile_d3d12.png` and `start_forward_plus_vulkan.png`: the same view as the smoke capture (same
  camera position, racers, ramp, obstacle, stand, trees, train, gantry and skyline); only the particle squares
  lie differently.
- `start_compatibility_opengl.png`: the same view with visibly lighter, less saturated colours; the facades at
  the right and the barrier are almost white, the train is still to be seen at the right. The different look of
  this renderer was already noted in `docs/plans/PHASE_00.md` section 2.4.
- `args_heavy_cold.png` (heavy preset, density 1.5, seed 7, medium quality, render scale 2.0): a much denser
  corridor: a row of gantries with pink, cyan and yellow banners over the track, more trees and banner poles,
  more facade fronts, a larger crowd on the stand at the left; the four racers and their effects as before.

In every capture the camera, the racers, the train and the scenery are at the same place for the same seed,
because the scenario is frozen at scenario time 6.0 s. The particles are not: they are simulated on the GPU with
the frame times of the run (`docs/BENCHMARKING.md` section 11).

## Session 6 (2026-12-22)

Session 6 changed no file under `scripts/`, `scenes/`, `resources/` or `tests/`. It wrote
`docs/BENCHMARKING.md`, appended `TD-025` to `docs/TECHNICAL_PLAN.md`, added the row of this task to
`docs/DEVELOPMENT_STATUS.md`, added section 8 to `api_checks.md`, wrote `run_tests.log` and made the runs below.
At its start `tools/dev/import` exited with status 0 and `tools/dev/run_tests` with status 0
(`TESTS_SUMMARY suites=13 tests=138 failed=0`, `run_msec=2225`). The worker opened
`bench/smoke_representative.png` once more in this session: the description of section 8 holds.

### 17. Checks of the result files and texts (`evidence_check.gd`)

`evidence_check.gd` (in this folder) is a typed `SceneTree` script that reads files of the repository only. It
checks: that the nine evidence files of the task exist; the size of every PNG of `bench/`, measured with
`Image.load_from_file`, and that it is no blank picture; every value that the acceptance criteria name in
`bench/smoke_representative.json`; the composition hash and every entry of the composition record of the two
repeats against the smoke run; draw calls and primitives of the track-only run; the headless result; the
completeness of every result file (`BenchResult.problems_of`, histogram sum, conditions); the statistics of
`bench/args_raw_samples.json`, recomputed from its raw samples with the formulas of `docs/plans/PHASE_00.md`
section 7.4 written out without `BenchStats`; `bench/INDEX.md`; and that no text of this task (this folder,
`bench/`, the five source folders, `docs/BENCHMARKING.md`, the handover) holds a path with a drive letter, a
user or home folder, an e-mail address or an environment variable.

Its first run, in session 5, came before the documents existed: 117 checks, 5 failures (`api_checks.md`,
`run_tests.log` and `docs/BENCHMARKING.md` were missing, and the script found its own constant `TEST_PATHS`,
which was then written in two parts). That output was not kept. The run below is the first one after that
change and after the documents were written. Command:

```
tools/dev/godot --headless -s res://development/autonomy/evidence/00-benchmark-harness/evidence_check.gd
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

== The evidence files that the task lists
CHECK ok     COMMANDS.md exists and is not empty: 56047 bytes
CHECK ok     api_checks.md exists and is not empty: 17785 bytes
CHECK ok     run_tests.log exists and is not empty: 1870 bytes
CHECK ok     gpu_profile_excerpt.log exists and is not empty: 3183 bytes
CHECK ok     bench/smoke_representative.json exists and is not empty: 9447 bytes
CHECK ok     bench/smoke_representative.png exists and is not empty: 1602022 bytes
CHECK ok     bench/smoke_representative_repeat.json exists and is not empty: 9181 bytes
CHECK ok     bench/smoke_track_only.json exists and is not empty: 8610 bytes
CHECK ok     bench/INDEX.md exists and is not empty: 7425 bytes
== Captures of bench/
CHECK ok     args_heavy_cold.png is 1920x1080: size 1920x1080, 610 different colours at 1296 sample points
CHECK ok     args_heavy_cold.png is not a blank picture
CHECK ok     smoke_representative.png is 1920x1080: size 1920x1080, 678 different colours at 1296 sample points
CHECK ok     smoke_representative.png is not a blank picture
CHECK ok     start_compatibility_opengl.png is 1920x1080: size 1920x1080, 419 different colours at 1296 sample points
CHECK ok     start_compatibility_opengl.png is not a blank picture
CHECK ok     start_forward_plus_vulkan.png is 1920x1080: size 1920x1080, 681 different colours at 1296 sample points
CHECK ok     start_forward_plus_vulkan.png is not a blank picture
CHECK ok     start_mobile_d3d12.png is 1920x1080: size 1920x1080, 629 different colours at 1296 sample points
CHECK ok     start_mobile_d3d12.png is not a blank picture
== smoke_representative.json: the values that the acceptance criteria name
CHECK ok     123 required values are present and not null
CHECK ok     valid_render_measurement: true
CHECK ok     context.root_viewport_size: [1920.0,1080.0]
CHECK ok     context.vsync_mode: "disabled"
CHECK ok     context.max_fps: 0.0
CHECK ok     frame_time_ms.mean: 1.4101
CHECK ok     frame_time_ms.median: 1.377
CHECK ok     frame_time_ms.p95: 1.702
CHECK ok     frame_time_ms.p99: 1.993
CHECK ok     frame_time_ms.max: 3.232
CHECK ok     frame_time_ms.one_percent_low_fps: 436.27
CHECK ok     frame_time_ms.hitches_over_33_ms: 0.0
CHECK ok     frame_time_ms.hitches_over_50_ms: 0.0
CHECK ok     render_cpu_ms.mean: 0.4819
CHECK ok     render_gpu_ms.mean: 0.8089
CHECK ok     physics.time_ms.max: 0.503
CHECK ok     render_counts.draw_calls.mean: 308.0
CHECK ok     render_counts.primitives.mean: 58873.0
CHECK ok     nodes.count.max: 1225.0
CHECK ok     colliders.collision_shapes: 159.0
CHECK ok     colliders.physics_bodies: 13.0
CHECK ok     colliders.active_objects_max: 0.0
CHECK ok     colliders.collision_pairs_max: 0.0
CHECK ok     memory.static_bytes.max: 137133168.0
CHECK ok     memory.video_bytes.max: 377622528.0
CHECK ok     memory.texture_bytes.max: 330371072.0
CHECK ok     memory.buffer_bytes.max: 28031960.0
CHECK ok     pipeline_compilations.during_warmup.total: 37.0
CHECK ok     pipeline_compilations.during_measurement.total: 0.0
CHECK ok     pipeline_compilations.total_at_end.total: 37.0
CHECK ok     network.status: "not applicable in Phase 00"
CHECK ok     record startup: 7 keys: time_to_scene_ready_ms, composition_build_ms, first_frame_at_ms, first_frame_ms, warmup_frames, worst_warmup_frame_ms, pipeline_compilations_during_warmup
CHECK ok     record composition: 22 keys: hash, seed, density, layers, preset, instances_per_layer, layer_hashes, tiers, corridor, nodes, mesh_instances, multimeshes, multimesh_instances, mesh_surfaces, distinct_meshes, distinct_materials, lights, shadow_casting_lights, particle_emitters, particle_count, collision_shapes, physics_bodies
CHECK ok     record context: 36 keys: cpu_name, cpu_logical_cores, ram_bytes, os_name, os_version, gpu_name, gpu_vendor, gpu_api_version, gpu_driver_name, gpu_driver_version, engine_version, engine_build_type, is_debug_build, is_editor_build, rendering_method, rendering_driver, display_server, window_size, window_mode, root_viewport_size, screen_size, screen_refresh_hz, vsync_mode, max_fps, physics_ticks_per_second, render_3d_size, window_focus, quality, render_scale, preset, layers, density, seed, run_kind, label, user_args
CHECK ok     record network: 3 keys: status, send_rate_bytes_per_second, receive_rate_bytes_per_second
CHECK ok     root viewport is 1920x1080
CHECK ok     VSync is off
CHECK ok     max_fps is 0
CHECK ok     valid_render_measurement is true
CHECK ok     network rates are present as not applicable: {"receive_rate_bytes_per_second":null,"send_rate_bytes_per_second":null,"status":"not applicable in Phase 00"}
CHECK ok     the capture was saved at 1920x1080
== Repeats with the same seed and preset
CHECK ok     smoke_representative_repeat.json: same composition hash: d95c160cd165c54f73864dbda27a6d35a2c5bb39c0f171790f851d2d638285ad
CHECK ok     smoke_representative_repeat.json: all 22 entries of the composition record are identical: hash="d95c160cd165c54f73864dbda27a6d35a2c5bb39c0f171790f851d2d638285ad", seed=20261222.0, density=1.0, layers, preset, instances_per_layer, layer_hashes, tiers, corridor, nodes=1223.0, mesh_instances=947.0, multimeshes=48.0, multimesh_instances=456.0, mesh_surfaces=1004.0, distinct_meshes=7.0, distinct_materials=38.0, lights=1.0, shadow_casting_lights=1.0, particle_emitters=9.0, particle_count=352.0, collision_shapes=159.0, physics_bodies=13.0
CHECK ok     smoke_representative_repeat_2.json: same composition hash: d95c160cd165c54f73864dbda27a6d35a2c5bb39c0f171790f851d2d638285ad
CHECK ok     smoke_representative_repeat_2.json: all 22 entries of the composition record are identical: hash="d95c160cd165c54f73864dbda27a6d35a2c5bb39c0f171790f851d2d638285ad", seed=20261222.0, density=1.0, layers, preset, instances_per_layer, layer_hashes, tiers, corridor, nodes=1223.0, mesh_instances=947.0, multimeshes=48.0, multimesh_instances=456.0, mesh_surfaces=1004.0, distinct_meshes=7.0, distinct_materials=38.0, lights=1.0, shadow_casting_lights=1.0, particle_emitters=9.0, particle_count=352.0, collision_shapes=159.0, physics_bodies=13.0
== smoke_track_only.json against smoke_representative.json
CHECK ok     the track-only run is a valid measurement of the layer track alone: track
CHECK ok     fewer render_counts.draw_calls.mean: 61 against 308
CHECK ok     fewer render_counts.draw_calls.max: 66 against 324
CHECK ok     fewer render_counts.primitives.mean: 2432 against 58873
CHECK ok     fewer render_counts.primitives.max: 2664 against 64856
== headless_invalid.json
CHECK ok     valid_render_measurement is false
CHECK ok     a reason is given: headless display server: nothing is rendered
CHECK ok     display server is headless
CHECK ok     its headline shows no number
== Every result file of bench/
CHECK ok     args_heavy_cold.json is a complete result: 9529 bytes, valid=true, forward_plus/d3d12, frames=2326, histogram=2326, problems=0
CHECK ok     args_raw_samples.json is a complete result: 51110 bytes, valid=true, forward_plus/d3d12, frames=1525, histogram=1525, problems=0
CHECK ok     headless_invalid.json is a complete result: 8896 bytes, valid=false, forward_plus/d3d12, frames=145, histogram=145, problems=0
CHECK ok     smoke_representative.json is a complete result: 9447 bytes, valid=true, forward_plus/d3d12, frames=14184, histogram=14184, problems=0
CHECK ok     smoke_representative_repeat.json is a complete result: 9181 bytes, valid=true, forward_plus/d3d12, frames=14362, histogram=14362, problems=0
CHECK ok     smoke_representative_repeat_2.json is a complete result: 9193 bytes, valid=true, forward_plus/d3d12, frames=14369, histogram=14369, problems=0
CHECK ok     smoke_track_only.json is a complete result: 8610 bytes, valid=true, forward_plus/d3d12, frames=22322, histogram=22322, problems=0
CHECK ok     start_compatibility_opengl.json is a complete result: 9541 bytes, valid=true, gl_compatibility/opengl3, frames=2576, histogram=2576, problems=0
CHECK ok     start_forward_plus_vulkan.json is a complete result: 9534 bytes, valid=true, forward_plus/vulkan, frames=4682, histogram=4682, problems=0
CHECK ok     start_mobile_d3d12.json is a complete result: 9497 bytes, valid=true, mobile/d3d12, frames=3859, histogram=3859, problems=0
== args_raw_samples.json: statistics recomputed from the raw samples
CHECK ok     one raw sample per measured frame: 1525 samples
CHECK ok     frame_time_ms.mean: stored 0.656, recomputed 0.655984
CHECK ok     frame_time_ms.median: stored 0.625, recomputed 0.625
CHECK ok     frame_time_ms.p95: stored 0.842, recomputed 0.842
CHECK ok     frame_time_ms.p99: stored 0.971, recomputed 0.971
CHECK ok     frame_time_ms.max: stored 1.344, recomputed 1.344
CHECK ok     frame_time_ms.one_percent_low_fps: stored 934.58, recomputed 934.579439
CHECK ok     frame_time_ms.hitches_over_33_ms: stored 0, recomputed 0
CHECK ok     frame_time_ms.hitches_over_50_ms: stored 0, recomputed 0
== bench/INDEX.md
CHECK ok     lists args_heavy_cold.json
CHECK ok     lists args_raw_samples.json
CHECK ok     lists headless_invalid.json
CHECK ok     labels headless_invalid.json as invalid and shows no number of it: **INVALID**: headless display server: nothing is rendered
CHECK ok     lists smoke_representative.json
CHECK ok     lists smoke_representative_repeat.json
CHECK ok     lists smoke_representative_repeat_2.json
CHECK ok     lists smoke_track_only.json
CHECK ok     lists start_compatibility_opengl.json
CHECK ok     lists start_forward_plus_vulkan.json
CHECK ok     lists start_mobile_d3d12.json
CHECK ok     has a table of the warm runs per configuration
== No personal data and no path outside res://
CHECK ok     args_heavy_cold.json holds no user:// path and no backslash: 5 res:// paths
CHECK ok     args_raw_samples.json holds no user:// path and no backslash: 1 res:// paths
CHECK ok     headless_invalid.json holds no user:// path and no backslash: 3 res:// paths
CHECK ok     smoke_representative.json holds no user:// path and no backslash: 5 res:// paths
CHECK ok     smoke_representative_repeat.json holds no user:// path and no backslash: 3 res:// paths
CHECK ok     smoke_representative_repeat_2.json holds no user:// path and no backslash: 3 res:// paths
CHECK ok     smoke_track_only.json holds no user:// path and no backslash: 3 res:// paths
CHECK ok     start_compatibility_opengl.json holds no user:// path and no backslash: 5 res:// paths
CHECK ok     start_forward_plus_vulkan.json holds no user:// path and no backslash: 5 res:// paths
CHECK ok     start_mobile_d3d12.json holds no user:// path and no backslash: 5 res:// paths
CHECK ok     50 of 50 scanned texts hold no drive path, user folder, e-mail address or environment variable: 9 invented paths of the unit tests were left out (see TEST_PATHS)
EVIDENCE_CHECK_OK checks=115 failures=0
```

What this shows against the acceptance criteria:

- `bench/smoke_representative.json` records a root viewport of 1920x1080, VSync `disabled`, `max_fps` 0 and
  `valid_render_measurement` true, and holds a value that is not null for each of its 123 required paths, among
  them the frame-time statistics, the render CPU and GPU times, physics time, draw calls, primitives, node
  count, collider counts, the four memory values and the pipeline compilations; the start-up, composition,
  context and network records are present, the network rates as not applicable. (The numbers print as `1920.0`
  or `0.0` because a JSON number is read back as a float.)
- All five captures are 1920x1080 and no blank pictures.
- Both repeats have the composition hash of the smoke run, and all 22 entries of their composition records are
  identical to it.
- The track-only run has fewer draw calls and fewer primitives than the full run, as mean and as maximum.
- The headless result is marked as no rendering measurement with its reason, and the index labels it invalid
  and shows none of its numbers.
- The stored statistics of a real run equal the statistics recomputed from its raw samples.
- The index lists all ten result files.
- No result file holds a `user://` path or an escaped backslash, and none of the 50 scanned texts holds a path
  with a drive letter, a user or home folder, an e-mail address or an environment variable. The nine left-out
  hits are invented paths in two unit tests (a drive letter D with the folder `private` or `results`), which
  show that a result never stores a folder outside `res://`. The scan covers this file and the handover in the
  state they had at that moment; the end of section 18 names the repeat after both were finished.
  `docs/TECHNICAL_PLAN.md` and `docs/DEVELOPMENT_STATUS.md` are not scanned by the script; the worker read the
  parts that this task added to them and found none of the four.

The limits of this check: it reads what the files say. That the capture *shows* every layer is the worker's
reading of the picture (section 8), not a measurement.

### 18. `project.godot` is unchanged; the closing import and tests; the working tree

18.1 Command:

```
git diff HEAD -- project.godot
```

Exit status: 0. The command printed nothing: `project.godot` is identical to the committed file. (HEAD is
`7438bb0`; the task has made no commit, the supervisor commits.)

18.2 Command:

```
git diff HEAD --stat -- project.godot docs/TECHNICAL_PLAN.md docs/DEVELOPMENT_STATUS.md tests/run_all.gd tests/harness
```

Exit status: 0. Complete output:

```
 docs/DEVELOPMENT_STATUS.md |  8 ++++---
 docs/TECHNICAL_PLAN.md     | 54 ++++++++++++++++++++++++++++++++++++++++++++++
 2 files changed, 59 insertions(+), 3 deletions(-)
```

`docs/TECHNICAL_PLAN.md` has insertions only (`TD-025`, appended after `TD-024`). In
`docs/DEVELOPMENT_STATUS.md` the row of this task and one line under "Where to look" are new, and three lines
changed (the "last updated" line and two rows of the summary, which now name this task). `project.godot`,
`tests/run_all.gd` and `tests/harness/` do not appear: they are unchanged.

18.3 Command:

```
git status --short
```

Exit status: 0. Complete output:

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_STATUS.md
 M docs/TECHNICAL_PLAN.md
?? development/autonomy/evidence/00-benchmark-harness/
?? development/autonomy/handovers/00-benchmark-harness.md
?? docs/BENCHMARKING.md
?? resources/
?? scenes/benchmark/
?? scripts/benchmark/
?? tests/benchmark/
```

The first three files are the supervisor's own ledgers. Everything else lies in the write scope of this task.
`git status --short --untracked-files=all`, run a little earlier in this session, listed 78 untracked files:
26 in this evidence folder (three of them the `scratch_*` files), the handover, `docs/BENCHMARKING.md`, 6 in
`resources/benchmark/`, 1 in `scenes/benchmark/`, 31 in `scripts/benchmark/` (14 scripts with their `.uid`
files, the two tool scripts and their `.gdignore`) and 12 in `tests/benchmark/`; no `*.import` file and nothing
outside these folders.

18.4 Closing import, after the last change to `docs/TECHNICAL_PLAN.md` (which a test reads). Command:

```
tools/dev/import
```

Exit status: 0. The output held the engine banner and the progress lines of two steps
(`first_scan_filesystem`, `loading_editor_layout`), each ending with `[ DONE ]`, and no `ERROR`,
`SCRIPT ERROR:` or `Parse Error:` line.

18.5 Closing tests, directly after 18.4. Command:

```
tools/dev/run_tests
```

Exit status: 0. The complete output is stored in `run_tests.log` (in this folder). Its last three lines:

```
TESTS_DURATION run_msec=2148 since_engine_start_msec=2332
TESTS_INFO passed=138 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=13 tests=138 failed=0
```

13 suites and 138 tests, no failure, 2.1 s (the limit of the acceptance criterion is 120 s), no line with
`SCRIPT ERROR:` or `Parse Error:`.

18.6 The suites of this task alone, as `docs/BENCHMARKING.md` section 8 gives the command. (In time this run
came before 18.1 to 18.5: after `docs/BENCHMARKING.md` was written and before `TD-025` was appended. No file
under `scripts/`, `scenes/`, `resources/` or `tests/` changed in this session.)

```
tools/dev/run_tests -- --filter=tests/benchmark
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=12 failed=0 skipped=0
TESTS_DURATION run_msec=1770 since_engine_start_msec=1949
TESTS_INFO passed=68 skipped=0 engine_warnings=0 filter=tests/benchmark
TESTS_SUMMARY suites=5 tests=68 failed=0
```

18.7 Import and tests once more, after every document of this task was written (sections 17 and 18 of this
file, the handover and the row in `docs/DEVELOPMENT_STATUS.md` are later than 18.4 and 18.5). Command:

```
tools/dev/import
```

Exit status: 0. The same two steps as in 18.4, each ending with `[ DONE ]`; no `ERROR`, `SCRIPT ERROR:` or
`Parse Error:` line. Command:

```
tools/dev/run_tests
```

Exit status: 0. The thirteen `TEST_SUITE` lines are the same as in `run_tests.log` (every suite with
`failed=0 skipped=0`). Its last three lines:

```
TESTS_DURATION run_msec=2152 since_engine_start_msec=2333
TESTS_INFO passed=138 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=13 tests=138 failed=0
```

18.8 The check of section 17 once more, after sections 17 to 18.7 of this file and the handover were written
(both are among the texts that it scans). Command:

```
tools/dev/godot --headless -s res://development/autonomy/evidence/00-benchmark-harness/evidence_check.gd
```

Exit status: 0. The output was the one of section 17 line for line, with one difference: the first check line
now gives the size of this file as 75983 bytes (56047 bytes in section 17). Its last two lines:

```
CHECK ok     50 of 50 scanned texts hold no drive path, user folder, e-mail address or environment variable: 9 invented paths of the unit tests were left out (see TEST_PATHS)
EVIDENCE_CHECK_OK checks=115 failures=0
```

Only three things were written after that run: this section 18.8, a few closing lines of the handover, and one
correction of two words in `docs/BENCHMARKING.md` section 7 (the list of primitive meshes now also names the
plane). They hold plain sentences and the two lines above, and no path beside the `res://` path of the command.
This is the end of the log.
