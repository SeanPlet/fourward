# Commands of task 00-benchmark-harness

Every command was run from the repository root. Each section gives the exact command, its real output (or the
excerpt that is named as one) and the exit status that the tool reported. Nothing was tidied: where an output
is shortened, the section says what was left out.

Short names in the commands of this file, used only where a line would otherwise be unreadable: none. Every
command is written out in full.

Overview of the sections:

| Section | What |
|---|---|
| 1 to 3 | Session 2: first import, first headless shake-out, tests (old corridor, before the suites existed) |
| 4 | Session 4: state at the start (import, tests) |
| 5 | First round of rendered runs and the three defects that it showed |
| 6 | Probe: which quality settings a rendering method refuses |
| 7 | Import and tests after the three fixes |
| 8 to 11 | The acceptance runs: smoke with capture, repeat, track only, headless |
| 12 | The run with `--gpu-profile` |
| 13 | Short starts of the three other renderer candidates |
| 14 | Runs that exercise the remaining arguments; a refused argument |
| 15 | Comparison tool |
| 16 | Index tool |
| 17 | Checks of the result files (`evidence_check.gd`) |
| 18 | `project.godot` is unchanged; closing import and tests |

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

**Not run yet (next session):** a refused argument (`-- --bogus`), and sections 15 to 18.

<!-- LOG-CONTINUES -->
